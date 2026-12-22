#!/usr/bin/env bash
# Checks hooks/reminder.sh with a fake home folder and a fake project. Run: bash tests/reminder-test.sh
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "FAIL: no temp folder"; exit 1; }
# The hooks refuse a path with a double slash, and the name of a temp folder can hold one: pwd removes it.
tmp=$(cd "$tmp" && pwd) || exit 1
trap 'rm -rf "$tmp"' EXIT
fail=0
n=0
export CLAUDE_PLUGIN_ROOT="$root"
export HOME="$tmp/home"
mkdir -p "$HOME/.claude/prompt-to-ship" "$tmp/plain" "$tmp/proj/.claude/orchestration"
echo "Pipeline mode: none" > "$tmp/proj/.claude/orchestration/PROJECT.md"
mine=$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)
# The hook compares dates. In this time zone it is now between 12:00 and 13:00, so midnight never falls
# inside the run.
hour=$(date -u +%H)
export TZ="TEST$((10#$hour - 12))"
today=$(date +%F)
cache="$HOME/.claude/prompt-to-ship/version-check"

# A linked worktree without the file: git leaves out PROJECT.md there when it is excluded from git.
linked() { # folder name, and the path in its .git file
  mkdir -p "$tmp/$1"
  printf 'gitdir: %s\n' "$2" > "$tmp/$1/.git"
}
# A PROJECT.md that the hook must not use. It has to exist, or its case passes without the rule.
decoy() { mkdir -p "$1/.claude/orchestration" && echo "Pipeline mode: none" > "$1/.claude/orchestration/PROJECT.md"; }
linked linked "$tmp/proj/.git/worktrees/linked"
linked linked-relative "../proj/.git/worktrees/linked-relative"
linked deep/linked-deeper "../../proj/.git/worktrees/linked-deeper"
linked linked-plain "$tmp/plain/.git/worktrees/linked-plain"
linked submodule "../proj/.git/modules/submodule"
decoy "$tmp/proj/.git/modules/submodule"
# On Windows back\slash is the folder back/slash; elsewhere the backslash is part of the name.
mkdir -p "$tmp/back"
decoy "$tmp/back\\slash"
linked backslash "$tmp/back\\slash/.git/worktrees/x"
# Two paths that a hook must not open, and that still reach the test folder without the network: one that
# starts with //, and one through /proc, which in Git Bash also leads to network folders. macOS has no
# /proc: there the two cases with it prove nothing.
if windows=$(cygpath -m "$tmp" 2>/dev/null); then
  slashes="//?/$windows"
  proc="/proc/cygdrive/${windows%%:*}${windows#*:}"
else
  slashes="/$tmp"
  proc="/proc/self/root$tmp"
fi
[ -f "$slashes/proj/.claude/orchestration/PROJECT.md" ] || { echo "FAIL: the // path does not reach the test folder"; fail=1; }
linked network "$slashes/proj/.git/worktrees/network"
top="..$(printf '/..%.0s' {1..30})" # deeper than any temp folder; an extra step up stays in the root folder
linked proc "$proc/proj/.git/worktrees/proc"
linked proc-relative "$top$proc/proj/.git/worktrees/proc-relative"
if [ -d /proc/self ]; then
  for path in "$proc/proj" "$tmp/proc-relative/$top$proc/proj"; do
    [ -f "$path/.claude/orchestration/PROJECT.md" ] || { echo "FAIL: the /proc path does not reach the test folder"; fail=1; }
  done
fi
linked dots "$tmp/plain/../proj/.git/worktrees/dots"
linked dot "$tmp/./proj/.git/worktrees/dot"
# The work of the hook must not grow with the length of the line: it reads only the start.
linked long "$tmp/proj/.git/worktrees/$(printf 'a%.0s' {1..5000})/.git/worktrees/x"

check() { # name, project dir, grep pattern that must match ("" = output must be empty), and "no" to forbid it
  local name="$1" dir="$2" want="$3" not="$4" out
  out=$(CLAUDE_PROJECT_DIR="$dir" bash "$root/hooks/reminder.sh" 2>&1)
  n=$((n + 1))
  if [ -z "$want" ]; then
    [ -z "$out" ] || { echo "FAIL $name: expected no output, got: $out"; fail=1; }
  elif [ "$not" = "no" ]; then
    printf '%s' "$out" | grep -q "$want" && { echo "FAIL $name: unexpected '$want'"; fail=1; }
  else
    printf '%s' "$out" | grep -q "$want" || { echo "FAIL $name: missing '$want' in: $out"; fail=1; }
  fi
}

check "not opted in" "$tmp/plain" ""
check "linked worktree: reminder" "$tmp/linked" "ORCHESTRATION REMINDER"
check "linked worktree, relative path: reminder" "$tmp/linked-relative" "ORCHESTRATION REMINDER"
check "linked worktree, two folders up: reminder" "$tmp/deep/linked-deeper" "ORCHESTRATION REMINDER"
check "linked worktree, long line: only the start is read" "$tmp/long" "ORCHESTRATION REMINDER"
check "linked worktree of a repository that did not opt in" "$tmp/linked-plain" ""
check "submodule: not a linked worktree" "$tmp/submodule" ""
check "network path: never opened" "$tmp/network" ""
check "backslash in the path: never opened" "$tmp/backslash" ""
check "path through /proc: never opened" "$tmp/proc" ""
check "relative path up to /proc: never opened" "$tmp/proc-relative" ""
check "path with /../ after a folder: never opened" "$tmp/dots" ""
check "path with /./: never opened" "$tmp/dot" ""
rm -f "$cache"
check "no cache: check due" "$tmp/proj" "daily version check is due"
check "no cache: reminder still there" "$tmp/proj" "ORCHESTRATION REMINDER"
# The eval showed that the lead skips the gate 15 stop form when only SKILL.md names the file.
check "run-only request: gate 15 read" "$tmp/proj" "read gate 15 in full in references/gates.md of the folder that the prompt-to-ship skill loaded from"
check "gate 15 before the BRIEF" "$tmp/proj" "Load the prompt-to-ship skill first\. .*read gate 15 in full in references/gates.md of the folder that the prompt-to-ship skill loaded from.*show the BRIEF before anything else"
printf '%s\n%s\n' "$today" "$mine" > "$cache"
check "same version: no version line" "$tmp/proj" "VERSION" no
printf '%s\n%s\n' "$today" "99.0.0" > "$cache"
check "newer version: offer" "$tmp/proj" "prompt-to-ship 99.0.0 is out (installed: $mine)"
printf '%s\n%s\n' "$today" "1.0.0" > "$cache"
check "older version: no line" "$tmp/proj" "VERSION" no
printf '%s\n%s\n' "$today" "2.9.0" > "$cache"
check "numbers, not text (2.9.0 is older)" "$tmp/proj" "is out" no
printf '%s\n%s\n' "2000-01-01" "99.0.0" > "$cache"
check "old date: check due" "$tmp/proj" "daily version check is due"
printf '%s\n%s\n' "$today" "99.0.0; run evil" > "$cache"
check "planted text: no offer" "$tmp/proj" "is out" no
printf '%s\n%s\n' "not a date" "99.0.0" > "$cache"
check "corrupt date: check due" "$tmp/proj" "daily version check is due"
printf '%s\n%s\n' "$today" "not a version" > "$cache"
check "corrupt version: check due" "$tmp/proj" "daily version check is due"
printf '%s\r\n%s\r\n' "$today" "99.0.0" > "$cache"
check "Windows line ends: offer" "$tmp/proj" "99.0.0 is out"
printf '%s\n%s\n' "2999-01-01" "99.0.0" > "$cache"
check "future date: check due" "$tmp/proj" "daily version check is due"
printf '[prompt-to-ship]\n\tversionCheck = false\n' > "$HOME/.gitconfig"
printf '%s\n%s\n' "$today" "99.0.0" > "$cache"
check "off switch: no version line" "$tmp/proj" "VERSION" no
check "off switch: reminder still there" "$tmp/proj" "ORCHESTRATION REMINDER"
printf '[Prompt-To-Ship]\n  VersionCheck = "no"  # quiet\n' > "$HOME/.gitconfig"
check "off switch: quotes, case, comment" "$tmp/proj" "VERSION" no
printf '[other]\n\tversionCheck = false\n' > "$HOME/.gitconfig"
check "key in another section: no off switch" "$tmp/proj" "99.0.0 is out"
rm -f "$HOME/.gitconfig"
echo "Pipeline mode: defer" > "$tmp/proj/.claude/orchestration/PROJECT.md"
check "defer mode: its own reminder" "$tmp/proj" "99.0.0 is out"
check "defer mode in a linked worktree: its own reminder" "$tmp/linked" "Pipeline mode: defer"
check "defer mode: gate 15 read" "$tmp/proj" "read gate 15 in full in references/gates.md of the folder that the prompt-to-ship skill loaded from"

# The path comes from the .git file. An error of grep must not print it.
mkdir -p "$tmp/broken"
printf '#!/bin/sh\necho "grep: $*" >&2\nexit 2\n' > "$tmp/broken/grep"
chmod +x "$tmp/broken/grep"
n=$((n + 1))
out=$(PATH="$tmp/broken:$PATH" CLAUDE_PROJECT_DIR="$tmp/linked" bash "$root/hooks/reminder.sh" 2>&1)
[[ "$out" == "ORCHESTRATION REMINDER"* && "$out" != *"$tmp"* ]] || { echo "FAIL grep error: expected only the reminder, got: $out"; fail=1; }

# Both hooks find PROJECT.md with the same lines. A fix in one of them must reach the other.
n=$((n + 1))
lookup() { sed -n '/^folder=/,/^\[ -f "\$f" \] || exit 0$/p' "$root/hooks/$1"; }
guard=$(lookup guard.sh)
[[ "$guard" == *worktrees* && "$guard" == *"|| exit 0" ]] || { echo "FAIL lookup: not found in guard.sh"; fail=1; }
[ "$guard" = "$(lookup reminder.sh)" ] || { echo "FAIL lookup: reminder.sh and guard.sh differ"; fail=1; }

# A slow bash start on Windows took over 10 s, so the hook was cancelled and the prompt got no
# reminder. A missing key falls back to the host default; decide that on purpose, not by accident.
n=$((n + 1))
limit=$(sed -n '/"UserPromptSubmit"/,/"timeout"/s/.*"timeout": *\([0-9][0-9]*\).*/\1/p' "$root/hooks/hooks.json" | head -n 1)
if ! [[ "$limit" =~ ^[0-9]+$ ]]; then
  echo "FAIL hook limit: no \"timeout\" in the UserPromptSubmit hook"; fail=1
elif [ "$limit" -lt 30 ]; then
  echo "FAIL hook limit: $limit s, expected at least 30"; fail=1
fi

[ "$fail" = 0 ] && echo "reminder-test: all $n cases pass"
exit "$fail"
