#!/usr/bin/env bash
# Checks hooks/guard.sh with a fake home folder and fake projects. It runs no git, gh or glab: each
# command is only text for the hook. It starts guard.sh itself, so it does not test the "if" filter in
# hooks.json that Claude Code applies first. Run: bash tests/guard-test.sh
# GUARD_AWKS="gawk mawk" also runs every case with those awks. A named awk that is missing fails.
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "FAIL: no temp folder"; exit 1; }
# The hooks refuse a path with a double slash, and the name of a temp folder can hold one: pwd removes it.
tmp=$(cd "$tmp" && pwd) || exit 1
trap 'rm -rf "$tmp"' EXIT
fail=0
n=0
export CLAUDE_PLUGIN_ROOT="$root"
export HOME="$tmp/home"
unset XDG_CONFIG_HOME
mkdir -p "$HOME" "$tmp/plain"

project() { # name, and the text of its PROJECT.md on standard input
  mkdir -p "$tmp/$1/.claude/orchestration"
  cat > "$tmp/$1/.claude/orchestration/PROJECT.md"
}
project main <<'P'
Pipeline mode: none
- Default target branch: main
P
printf '# P\r\nPipeline mode: none\r\n- Default target branch: `develop` (shared)\r\n' | project develop
project map <<'P'
Pipeline mode: map
- Default target branch: main
P
project defer <<'P'
Pipeline mode: defer
- Default target branch: main
P
project workspace <<'P'
## Repositories
| Folder | What it is | Target branch | Code host (CLI) | Deploys on merge |
|---|---|---|---|---|
| api | the server | trunk | none | no |
| web | the site | `release/next` | none | yes |

## Other
| Folder | Note | Target branch |
|---|---|---|
| x | not a repository | feat/other |
P

# A linked worktree without the file: git leaves out PROJECT.md there when it is excluded from git.
mkdir -p "$tmp/linked" "$tmp/linked-relative" "$tmp/submodule"
echo "gitdir: $tmp/main/.git/worktrees/linked" > "$tmp/linked/.git"
echo "gitdir: ../main/.git/worktrees/linked-relative" > "$tmp/linked-relative/.git"
echo "gitdir: ../main/.git/modules/submodule" > "$tmp/submodule/.git"
# A network path is never opened. Windows also reads a backslash in one.
mkdir -p "$tmp/network" "$tmp/backslash"
printf 'gitdir: /\\%s/.git/worktrees/x\n' "$tmp/main" > "$tmp/backslash/.git"
echo "gitdir: /$tmp/main/.git/worktrees/network" > "$tmp/network/.git"

fails() { echo "FAIL [$awk_name] $1"; fail=1; }

# ask: the hook asks. deny: it blocks. pass: no output. The exit code is always 0: exit code 2 would
# block the command without a reason.
check() { # expected answer, tool, project, words that the reason must have, the command as JSON text
  local want="$1" tool="$2" dir="$3" words="$4" command="$5" out status got
  # The hook may stop before it reads its input. Then printf can report a broken pipe: that is no failure.
  out=$(printf '{"session_id":"x","tool_name":"%s","tool_input":{"description":"a \\"command\\": \\"git push -f\\"","command":"%s","timeout":5}}' "$tool" "$command" 2>/dev/null |
    CLAUDE_PROJECT_DIR="$tmp/$dir" "$BASH" "$root/hooks/guard.sh" 2>&1)
  status=$?
  n=$((n + 1))
  [ "$status" = 0 ] || fails "exit code $status: $command"
  case "$out" in
    "") got=pass ;;
    *$'\n'*) got="more than one line" ;;
    '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"prompt-to-ship guard hook: '*'"}}') got=deny ;;
    '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"prompt-to-ship guard hook: '*'"}}') got=ask ;;
    *) got="other output" ;;
  esac
  [ "$got" = "$want" ] || { fails "expected $want, got $got: $command"; return; }
  [[ "$out" == *"$words"* ]] || fails "missing '$words' in: $out"
  if [ "$got" = deny ]; then
    [[ "$out" == *"Do not run it another way."* ]] || fails "a block without its last lines: $command"
  fi
}

sha=0123456789abcdef0123456789abcdef01234567

# One case per line: answer|tool|project|words in the reason|the command, as in a JSON text.
cases() {
  cat <<'C'
pass|Bash|main||git status
pass|Bash|main||git push --help
pass|Bash|main||git config --global --get prompt-to-ship.guard
pass|Bash|main||git config --global prompt-to-ship.guard
pass|Bash|main||git config --global --unset prompt-to-ship.guard
pass|Bash|main||git config unset --global prompt-to-ship.guard
pass|Bash|main||git config --global prompt-to-ship.versionCheck false
pass|Bash|plain||git config --global prompt-to-ship.guard false
pass|Bash|linked||git push origin feat/x
pass|Bash|submodule||git push
pass|Bash|network||git push
pass|Bash|backslash||git push
pass|Bash|main||git push -h
pass|Bash|main||git log --grep=push origin/main
pass|Bash|main||git stash push -m main
pass|Bash|main||git push origin feat/x
pass|Bash|main||git push -u origin feat/x:refs/heads/feat/x
pass|Bash|main||git push origin feat/main
pass|Bash|main||git push --force-with-lease origin feat/x:refs/heads/feat/x
pass|Bash|main||git push --force-with-lease=feat/x:SHA origin feat/x
pass|Bash|main||git push origin --delete feat/x
pass|Bash|main||git push origin :feat/x
pass|Bash|main||git push --dry-run origin main
pass|Bash|main||git push -n origin main
pass|Bash|main||git push -o ci.skip origin feat/x
pass|Bash|main||git push --push-option ci.skip origin feat/x
pass|Bash|main||git -C \"C:/a b/c\" push origin feat/x 2>&1 | tail -3
pass|Bash|main||git push origin feat/x > out.txt 2>&1
pass|Bash|main||git push origin feat/x &> main
pass|Bash|main||git push origin HEAD:refs/for/main
pass|Bash|main||git push origin v1.2.3
pass|Bash|main||git push origin tag v1.2.3
pass|Bash|main||git push origin refs/tags/v1.2.3
pass|Bash|main||git push origin refs/tags/*:refs/tags/*
pass|Bash|main||git push origin --tags
pass|Bash|main||git tag -a v1.2.3 -m \"name 1.2.3\" SHA && git push origin v1.2.3 && gh release create v1.2.3 --title \"name 1.2.3\" --notes-file notes.md
pass|Bash|main||git commit -m \"never git push --force origin main\" && git push origin feat/x
pass|Bash|main||git commit -m \"$(cat <<'EOF'\nIt's a rule: git push --force origin main; gh pr merge 1 --admin\nEOF\n)\" && git push origin feat/x
pass|Bash|main||git commit -F - <<-EOF\n\tgit push --force\n\tEOF\ngit push origin feat/x
pass|Bash|main||echo 'git push origin main' # git push origin main
pass|Bash|main||cat <<< \"x\" && git push origin feat/x
pass|Bash|main||echo $((1<<2)) && git push origin feat/x
pass|Bash|main||x push; git
pass|Bash|main||git push origin \\\n  feat/x
pass|Bash|main||gh pr view 12 --json mergeable
pass|Bash|main||gh pr merge 12 --merge --match-head-commit SHA
pass|Bash|main||gh pr merge 12 --squash --body \"no --admin here\" --match-head-commit=SHA
pass|Bash|main||gh pr merge 12 --disable-auto
pass|Bash|main||gh pr merge --help
pass|Bash|main||glab mr merge 12 --yes --sha SHA
pass|Bash|main||glab mr merge 12 --yes --sha=SHA -m \"mr merge\"
pass|Bash|main||glab mr merge --help
pass|Bash|main||glab ci status --branch main
pass|PowerShell|main||git -C C:\\repo\\ push origin feat/x
pass|PowerShell|main||git commit -m @'\ngit push --force\n'@; git push origin feat/x
pass|PowerShell|main||git push origin feat/x *>&1 | Out-Null
pass|PowerShell|main||git push origin feat/x *> $null
pass|PowerShell|main||$out = git push origin feat/x 2>&1; $out
pass|PowerShell|main||Write-Output 'it''s; git push origin main'
pass|Bash|plain||git push --force origin main
pass|Bash|develop||git push origin feat/develop
pass|Bash|defer||gh pr merge 12 --merge
pass|Bash|defer||git push origin feat/x
pass|Bash|workspace||git push origin feat/other
ask|Bash|main|straight to the shared branch main|git push origin main
ask|Bash|main|straight to the shared branch main|git push origin HEAD:main
ask|Bash|main|straight to the shared branch main|git push origin SHA:refs/heads/main
ask|Bash|main|straight to the shared branch main|git push origin feat/x:heads/main
ask|Bash|main|straight to the shared branch master|git push origin master
ask|Bash|main|straight to the shared branch main|cd x && git -C . push origin feat/x:refs/heads/main
ask|Bash|main|straight to the shared branch main|git push origin feat/x main
ask|Bash|main|straight to the shared branch main|git push --follow-tags origin main
ask|Bash|main|straight to the shared branch main|X=1 git push origin \"main\"
ask|Bash|main|straight to the shared branch main|git push origin ma\\in
ask|Bash|main|straight to the shared branch main|git push origin \\\n  main
ask|Bash|main|straight to the shared branch main|(cd a; git push origin main)
ask|Bash|main|straight to the shared branch main|echo \"$(git push origin main 2>&1)\"
ask|Bash|main|straight to the shared branch main|echo `git push origin main`
ask|Bash|main|straight to the shared branch main|if true; then git push origin main; fi
ask|Bash|main|straight to the shared branch main|timeout 60 git push origin main
ask|Bash|main|straight to the shared branch main|/usr/bin/git push origin main
ask|Bash|main|straight to the shared branch main|git commit -m \"it's\" && git push origin main
ask|Bash|main|straight to the shared branch main|true \u0026\u0026 git push origin main
ask|Bash|main|straight to the shared branch main|cat <<EOF\ntext\nEOF\ngit push origin main
ask|Bash|main|main is deleted|git push origin --delete main
ask|Bash|main|main is deleted|git push -d origin main
ask|Bash|main|main is deleted|git push origin :main
ask|PowerShell|main|straight to the shared branch main|git push origin main; Write-Output x
ask|PowerShell|main|straight to the shared branch main|& git push origin main
ask|PowerShell|main|straight to the shared branch main|& \"C:\\Program Files\\Git\\cmd\\git.exe\" push origin main
ask|PowerShell|main|straight to the shared branch main|if ($x) {git push origin main}
ask|Bash|main|straight to the shared branch main|(( mask = 1<<2 ))\ngit push origin main
ask|Bash|main|straight to the shared branch main|((cd a; git push origin main); true)
ask|Bash|main|straight to the shared branch main|x=$((1<<2)); git push origin main
ask|Bash|main|want all of this now|git push origin main :master
ask|Bash|main|if you want this now|git push origin :main
ask|Bash|main|branches main and master,|git push origin main master
ask|Bash|main|master is deleted|git push origin main && git push origin --delete master
ask|Bash|main|straight to the shared branch main|git push origin --delete master; git push origin main
ask|PowerShell|main|straight to the shared branch main|$out = git push origin main 2>&1
ask|PowerShell|main|straight to the shared branch main|$out=git push origin main
ask|Bash|develop|straight to the shared branch develop|git push origin develop
ask|Bash|develop|straight to the shared branch main|git push origin main
ask|Bash|map|straight to the shared branch main|git push origin SHA:refs/heads/main
ask|Bash|defer|straight to the shared branch main|git push origin main
ask|Bash|workspace|straight to the shared branch trunk|git push origin trunk
ask|Bash|workspace|straight to the shared branch release/next|git push origin release/next
deny|Bash|main|only the user changes|git config --global prompt-to-ship.guard false
deny|Bash|main|only the user changes|((git config --global prompt-to-ship.guard false); (true))
deny|Bash|main|only the user changes|git config set --global Prompt-To-Ship.Guard off
deny|Bash|linked|name the remote|git push
deny|Bash|linked-relative|name the remote|git push
deny|Bash|main|name the remote|git push
deny|Bash|main|name the remote|git push origin
deny|Bash|main|name the remote|git push -u origin HEAD
deny|Bash|main|name the remote|git push -u origin \"$b\"
deny|Bash|main|name the remote|git push origin feat/x:${target}
deny|Bash|main|name the remote|git push origin $(git branch --show-current)
deny|Bash|main|name the remote|git push origin {feat/x,main}
deny|Bash|main|name the remote|git push --force-with-lease
deny|Bash|main|plain force push|git push --force origin feat/x
deny|Bash|main|plain force push|git push -uf origin feat/x
deny|Bash|main|plain force push|git push origin feat/x -f
deny|Bash|main|plain force push|git push origin +feat/x
deny|Bash|main|plain force push|git push --force
deny|Bash|main|plain force push|git push --force origin v1.2.3
deny|Bash|main|plain force push|git push origin +refs/tags/v1.2.3
deny|Bash|main|never force push to main|git push -f origin main
deny|Bash|main|never force push to main|git push --force-with-lease origin main
deny|Bash|main|never force push to main|git push origin +HEAD:main
deny|Bash|develop|never force push to develop|git push --force-with-lease origin develop
deny|Bash|workspace|never force push to trunk|git push --force-with-lease origin trunk
deny|Bash|main|every branch|git push --all origin
deny|Bash|main|every branch|git push --branches origin
deny|Bash|main|every branch|git push --mirror
deny|Bash|main|every branch|git push --mirr origin
deny|Bash|main|every branch|git push origin :
deny|Bash|main|every branch|git push origin +:
deny|Bash|main|every branch|git push origin refs/heads/*:refs/heads/*
deny|Bash|main|plain force push|git push origin main && git push --force origin feat/x
deny|Bash|main|--admin skips|gh pr merge 12 --admin --match-head-commit SHA
deny|Bash|main|add --match-head-commit|gh pr merge 12 --merge
deny|Bash|main|add --match-head-commit|gh pr merge
deny|Bash|main|add --match-head-commit|gh pr merge 12 --match-head-commit $(git rev-parse HEAD)
deny|Bash|main|add --match-head-commit|gh pr merge 12 --match-head-commit 0123abc
deny|Bash|main|add --match-head-commit|gh pr -R o/r merge 5 --squash
deny|Bash|main|add --sha|glab mr merge 12 --yes
deny|Bash|main|add --sha|glab mr accept 12
deny|Bash|main|add --sha|((glab mr accept 12); (true))
deny|Bash|defer|--admin skips|gh pr merge 12 --admin
deny|Bash|defer|plain force push|git push --force origin feat/x
deny|PowerShell|main|plain force push|git push `\n --force origin feat/x
deny|PowerShell|main|never force push to main|$null = git push --force origin main
deny|Bash|main|To move a tag|git push -f origin v1.2.3
deny|PowerShell|main|name the remote|git push origin $branch
C
}

# Every fourth case, from case $1 on.
run_part() {
  local want tool dir words command long i=0
  n=0
  while IFS='|' read -r want tool dir words command; do
    i=$((i + 1))
    [ $((i % 4)) = "$1" ] && check "$want" "$tool" "$dir" "$words" "${command//SHA/$sha}"
  done < <(cases)
  if [ "$1" = 0 ]; then
    # A long text must not hide the push after it, and must stay fast.
    long=$(printf 'push it; %.0s' {1..3000})
    check ask Bash main "straight to the shared branch main" "git commit -m \\\"$long\\\" && git push origin main"
  fi
  echo "cases $n"
}

# The cases in four parts and the large inputs, all at the same time: each case starts two programs,
# which is slow on Windows.
run_cases() {
  local part count
  for part in 0 1 2 3; do run_part "$part" > "$tmp/part-$part" 2>&1 & done
  run_large > "$tmp/part-large" 2>&1 &
  wait
  for part in 0 1 2 3 large; do
    grep -v '^cases ' "$tmp/part-$part" && fail=1
    count=$(sed -n 's/^cases \([0-9][0-9]*\)$/\1/p' "$tmp/part-$part")
    [ -n "$count" ] || fails "part $part of the cases did not finish"
    n=$((n + ${count:-0}))
  done
}

# A very large PROJECT.md or command must not hold up the user's commands. The limit of the hook is 30 s.
# awk turns the \n of a text into a line break; a real one in it stops the awk of macOS.
repeat() { awk -v n="$1" -v text="$2" 'BEGIN { for (i = 0; i < n; i++) printf "%s", text }'; }
{ echo "- Default target branch: develop"; repeat 400000 '| a | b | c | - Default target branch |\n'; } | project many-lines
{ echo "- Default target branch: develop"; echo "## Repositories"; repeat 10000000 "|"; echo; } | project long-line
wide=$(repeat 1990 "|")
{ echo "- Default target branch: develop"; echo "## Repositories"; repeat 5000 "$wide\n"; } | project wide-table
in_time() { # a case, as for check
  SECONDS=0
  check "$@"
  [ "$SECONDS" -le 20 ] || fails "a large input took $SECONDS s: ${5:0:40}"
}
run_large() {
  n=0
  [ "$(wc -l < "$tmp/many-lines/.claude/orchestration/PROJECT.md")" -gt 400000 ] || fails "the file with many lines is not there"
  in_time ask Bash many-lines "shared branch develop" "git push origin develop"
  in_time ask Bash long-line "shared branch develop" "git push origin develop"
  in_time ask Bash wide-table "shared branch develop" "git push origin develop"
  in_time pass Bash main "" "git commit -m \\\"$(repeat 60000 'a\\\\n')\\\" && git push origin feat/x"
  in_time ask Bash main "shared branch main" "cat <<EOF\\n$(repeat 25000 'a\\n')EOF\\ngit push origin main"
  in_time ask Bash main "shared branch main" "$(repeat 25000 '(')git push origin main"
  # Deeper than any real command: only the time counts here.
  in_time pass Bash main "" "$(repeat 5000 '$(')git push origin main"
  echo "cases $n"
}

awk_name=awk
run_cases
for a in ${GUARD_AWKS:-}; do
  awk_name="$a"
  mkdir -p "$tmp/bin-$a"
  if ! real=$(command -v "$a"); then fails "this awk is not installed"; continue; fi
  ln -s "$real" "$tmp/bin-$a/awk"
  PATH="$tmp/bin-$a:$PATH" run_cases
done
awk_name=awk

# The off switch. It counts only in its own section of the global git config.
printf '[prompt-to-ship]\n\tguard = false\n' > "$HOME/.gitconfig"
check pass Bash main "" "git push --force origin main"
printf '[Prompt-To-Ship]\n  Guard = "no"  # quiet\n' > "$HOME/.gitconfig"
check pass Bash main "" "git push --force origin main"
printf '[prompt-to-ship]\n\tversionCheck = false\n[other]\n\tguard = false\n' > "$HOME/.gitconfig"
check deny Bash main "never force push" "git push --force origin main"
printf '[prompt-to-ship]\n\tguard = true\n' > "$HOME/.gitconfig"
check deny Bash main "never force push" "git push --force origin main"
rm -f "$HOME/.gitconfig"
mkdir -p "$HOME/.config/git"
printf '[prompt-to-ship]\n\tguard = false\n' > "$HOME/.config/git/config"
check pass Bash main "" "git push --force origin main"
rm -f "$HOME/.config/git/config"

# An awk that fails exits 2. As the exit code of the hook, that would block every git command.
mkdir -p "$tmp/broken"
printf '#!/bin/sh\necho broken >&2\nexit 2\n' > "$tmp/broken/awk"
chmod +x "$tmp/broken/awk"
PATH="$tmp/broken:$PATH" check pass Bash main "" "git push origin main"

# awk reads an argument like answer=x as a setting, not as a file. No folder name may reach the answer.
mkdir -p "$tmp/setting"
( cd "$tmp/setting" && echo "gitdir: answer=allow/.git/worktrees/x" > .git && mkdir -p "answer=allow/.claude/orchestration" &&
  echo "Pipeline mode: none" > "answer=allow/.claude/orchestration/PROJECT.md" )
n=$((n + 1))
out=$(cd "$tmp/setting" && printf '{"tool_name":"Bash","tool_input":{"command":"git status"}}' | CLAUDE_PROJECT_DIR="$tmp/setting" "$BASH" "$root/hooks/guard.sh" 2>&1)
[ -z "$out" ] || fails "a folder name reached the answer: $out"
n=$((n + 1))
out=$(cd "$tmp/setting" && printf '{"tool_name":"Bash","tool_input":{"command":"git push"}}' | CLAUDE_PROJECT_DIR="answer=allow" "$BASH" "$root/hooks/guard.sh" 2>&1)
[[ "$out" == *'"permissionDecision":"deny"'* ]] || fails "a folder name like a setting: no block, got: $out"

# Input that is no command: no answer.
n=$((n + 1))
out=$(printf 'not json git push' | CLAUDE_PROJECT_DIR="$tmp/main" "$BASH" "$root/hooks/guard.sh" 2>&1) || fails "exit code on other input"
[ -z "$out" ] || fails "an answer on other input: $out"

# hooks.json starts the guard for both shells and each of the three programs, and only for those: a
# start of bash costs time on every command. The limit is that of the reminder.
part=$(sed -n '/"PreToolUse"/,$p' "$root/hooks/hooks.json")
for rule in 'Bash(git *)' 'Bash(gh *)' 'Bash(glab *)' 'PowerShell(git *)' 'PowerShell(gh *)' 'PowerShell(glab *)'; do
  n=$((n + 1))
  [[ "$part" == *"\"if\": \"$rule\""* ]] || fails "hooks.json has no entry for $rule"
done
n=$((n + 1))
starts=$(grep -c 'hooks/guard\.sh' <<< "$part")
limits=$(grep -cE '"timeout": *30([^0-9]|$)' <<< "$part")
[[ "$starts" = 6 && "$limits" = 6 && "$part" == *'"matcher": "Bash|PowerShell"'* ]] ||
  fails "hooks.json: expected 6 guard entries with a limit of 30 s for Bash|PowerShell, got $starts and $limits"

[ "$fail" = 0 ] && echo "guard-test: all $n cases pass"
exit "$fail"
