#!/usr/bin/env bash
# Offline structure checks for the skill. Read-only. Run: bash tests/structure-test.sh [root]
# a. Every reference in the form `<file>.md, "<Section>"` to a file in references/ names an existing
#    heading, compared as plain text. Other citation forms are not checked.
# b. The SKILL.md "Read when" table and the files in references/ match.
# c. Every agent has name, description, tools and model; all but the researcher read only.
# d. The case count in PROJECT.md matches evals/*/case.yaml.
# e. Every skill in skills/ has name and description, is at most 8,000 bytes, and its Read-when
#    table and its references/ and templates/ files match. plugin.json lists "skills": ["."];
#    no SKILL.md outside the root and skills/*/.
# f. The plugin.json description is at most 500 characters, the upload limit on claude.ai.
# g. No rule hashes a file by path with git hash-object: that form runs a filter from the folder's
#    own git config. One line at a time, so a command split over two lines is still seen.
# h. Without a root argument: the command in gates.md, "File hash", runs against a hostile folder.
#    It starts no program, prints nothing for a missing file or a carriage return inside a line,
#    and matches the filtered hash. gates.md names the empty hash that a failed read gives.
# i. Without a root argument: the check in h changes no other repository, with inherited GIT_*
#    variables and with a failed git init inside a repository. This covers the git calls of this
#    test only, not the gates.md command in real use.
# j. The patterns and name parts in gates.md, "Forced-high paths", equal the rows of
#    tests/forced-high-paths.txt, and each row matches its example. Every file name in the ecosystem
#    table of setup.md is forced high. In those bullets each backticked word is a pattern, so an
#    example in backticks fails on purpose; only "Access and secrets" may hold examples.
# k. Every row of a markdown table has as many cells as its header.
# l. No `git show` command has a branch or ref before the colon, by name, placeholder or variable: only
#    `<sha>:<path>` or "$sha:$p". Git Bash rewrites origin/main:.github/x, and the export is then empty.
#    A command split over two lines is not seen.
# Without a root argument it first proves itself: planted defects in a temp copy must make it fail.
root="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
fail=0
err() { echo "FAIL: $*"; fail=1; }

# Call only in a subshell. A git hook sets GIT_DIR, and that variable sends git config to the real
# repository. GIT_TRACE can append to any file. So this unsets every GIT_* name, with no git call.
isolate_git() {
  for v in $(compgen -e); do
    case "$v" in GIT_*) unset "$v" ;; esac
  done
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
}

new_repo() {
  ( isolate_git; git init -q "$1" ) >/dev/null 2>&1
  [ -f "$1/.git/config" ] || err "test setup: git init made no repository at $1"
}

# Split $2 on the character $1, in the array S. No here-string: it is slow on Windows. set -f, so a
# glob is never expanded to file names.
split() {
  local IFS="$1"
  set -f
  S=($2)
  set +f
}

# Split a path into name parts, in the array parts: on / - _ . , before a capital after a lower-case
# letter or digit, and between an acronym and a word (JWTHelper gives JWT and Helper). A number at the
# end of a part goes (OAuth2Client gives O, Auth and Client).
name_parts() {
  local LC_ALL=C s="$1" out="" i c prev="" next
  for (( i = 0; i < ${#s}; i++ )); do
    c="${s:i:1}"
    next="${s:i+1:1}"
    case "$c" in
      [/_.-]) c=" " ;;
      [[:upper:]])
        case "$prev$next" in
          [[:lower:][:digit:]]*) out="$out " ;;
          [[:upper:]][[:lower:]]) out="$out " ;;
        esac ;;
    esac
    out="$out$c"
    prev="$c"
  done
  split ' ' "$out"
  parts=()
  for s in "${S[@]}"; do
    while [[ "$s" == *[0-9] ]]; do s="${s%?}"; done
    [ -n "$s" ] && parts+=("$s")
  done
}

# Compare the glob parts G from index $1 with the path parts P from index $2. ** is zero or more
# parts. The glob is only compared, never run or expanded.
glob_parts() {
  local g=$1 p=$2
  while (( g < ${#G[@]} )); do
    if [ "${G[g]}" = '**' ]; then
      while (( p <= ${#P[@]} )); do
        glob_parts $((g + 1)) "$p" && return 0
        p=$((p + 1))
      done
      return 1
    fi
    (( p < ${#P[@]} )) || return 1
    [[ "${P[p]}" == ${G[g]} ]] || return 1
    g=$((g + 1)) p=$((p + 1))
  done
  (( p == ${#P[@]} ))
}

# Does pattern $1 match path $2, as gates.md, "Forced-high paths" says? Call with nocasematch on.
glob_path() {
  local S G P i
  split / "$2"
  P=("${S[@]}")
  case "$1" in
    */*) split / "**/$1"; G=("${S[@]}"); glob_parts 0 0 ;;
    *)
      for (( i = 0; i < ${#P[@]}; i++ )); do [[ "${P[i]}" == $1 ]] && return 0; done
      return 1 ;;
  esac
}

# Print the first pattern or name part that matches path $1. Call in a subshell: it sets nocasematch.
forced_high() {
  local x w parts S
  name_parts "$1"
  shopt -s nocasematch
  while IFS= read -r x; do
    [ -n "$x" ] && glob_path "$x" "$1" && { echo "$x"; return 0; }
  done <<< "$all_patterns"
  [ "${#parts[@]}" -gt 0 ] || return 1
  while IFS= read -r x; do
    for w in "${parts[@]}"; do
      [ -n "$x" ] && [[ "$w" == "$x" ]] && { echo "$x"; return 0; }
    done
  done <<< "$gate_parts"
  return 1
}

# The backticked words of standard input, one per line.
ticked() { grep -oE '`[^`]+`' | tr -d '`'; }

repo_state() { cat "$1/.git/config"; ls -A "$1/.git"; }

# The check of section h. It prints a line for each problem, and nothing when all is well.
hash_check() {
  (
    h="$1"
    mkdir -p "$h"
    cd "$h" || exit 1
    isolate_git
    git init -q . || { echo "git init failed. The check stopped before it wrote any config."; exit 1; }
    [ "$(git rev-parse --git-dir)" = .git ] \
      || { echo "git uses another repository. The check stopped before it wrote any config."; exit 1; }
    printf 'one\ntwo\n' > lf.md
    printf 'one\r\ntwo\r\n' > crlf.md
    echo '*.md filter=probe' > .gitattributes
    git config filter.probe.clean "sh -c 'echo x > \"$h/filter.mark\"; cat'"
    git config core.fsmonitor "sh -c 'echo x > \"$h/monitor.mark\"; exit 1'"
    git hash-object lf.md >/dev/null 2>&1
    [ -e filter.mark ] || echo "the hostile filter did not run, so this check proves nothing"
    git status --short >/dev/null 2>&1
    [ -e monitor.mark ] || echo "the hostile core.fsmonitor did not run, so this check proves nothing"
    rm -f filter.mark monitor.mark
    f=lf.md bash -c "$cmd" >/dev/null 2>&1
    [ -e filter.mark ] && echo "the file hash started the filter"
    [ -e monitor.mark ] && echo "the file hash started core.fsmonitor"
    out=$(f=missing.md bash -c "$cmd" 2>/dev/null)
    [ -z "$out" ] || echo "a missing file gave a hash: $out"
    printf 'a\rb\n' > lone.md
    out=$(f=lone.md bash -c "$cmd" 2>/dev/null)
    [ -z "$out" ] || echo "a carriage return inside a line gave a hash: $out"
    # A lead often stores the hash as h=$(<command>). Git Bash drops a carriage return from a $'...'
    # quote inside $( ), so the command must give the same result in that form.
    printf 'h=$(%s)\nprintf %%s "$h"\n' "$cmd" > "$h/sub.sh"
    out=$(f=lone.md bash "$h/sub.sh" 2>/dev/null)
    [ -z "$out" ] || echo "inside \$( ), a carriage return inside a line gave a hash: $out"
    out=$(f=missing.md bash "$h/sub.sh" 2>/dev/null)
    [ -z "$out" ] || echo "inside \$( ), a missing file gave a hash: $out"
    rm -f lone.md
    rm -f .gitattributes
    git config --unset filter.probe.clean
    git config --unset core.fsmonitor
    git config core.autocrlf true
    printf 'one\ntwo' > noeol.md
    for n in lf.md crlf.md noeol.md; do
      a=$(git hash-object "$n" 2>/dev/null)
      b=$(f="$n" bash -c "$cmd" 2>/dev/null)
      [ "$a" = "$b" ] || echo "$n: file hash $b differs from filtered hash $a"
      c=$(f="$n" bash "$h/sub.sh" 2>/dev/null)
      [ "$a" = "$c" ] || echo "$n: inside \$( ), the file hash gave '$c', expected $a"
    done
    # An empty file gives the empty hash, which gates.md says never to store.
    : > empty.md
    out=$(f=empty.md bash "$h/sub.sh" 2>/dev/null)
    [ "$out" = e69de29bb2d1d6434b8b29ae775ad8c2e48c5391 ] || echo "empty.md: expected the empty hash, got '$out'"
  )
}

if [ -z "$1" ]; then
  tmp=$(mktemp -d) && [ -d "$tmp" ] || { echo "FAIL: no temp folder"; exit 1; }
  trap 'rm -rf "$tmp"' EXIT
  cp -rL "$root/SKILL.md" "$root/references" "$root/agents" "$tmp/"
  [ -d "$root/skills" ] && cp -rL "$root/skills" "$tmp/"
  mkdir -p "$tmp/evals" "$tmp/.claude/orchestration"
  cp "$root/.claude/orchestration/PROJECT.md" "$tmp/.claude/orchestration/"
  mkdir -p "$tmp/tests" "$tmp/docs" "$tmp/.claude/worktrees/old"
  cp "$root/tests/forced-high-paths.txt" "$tmp/tests/"
  cp "$root/README.md" "$tmp/"
  for c in "$root"/evals/*/case.yaml; do
    mkdir -p "$tmp/evals/$(basename "$(dirname "$c")")"
  done
  for c in "$root"/evals/*/case.yaml; do
    cp "$c" "$tmp/evals/$(basename "$(dirname "$c")")/"
  done
  # Plant the defects of e, j and k together, and look for each message in one run.
  cp "$root/SKILL.md" "$tmp/docs/SKILL.md"
  cp "$root/SKILL.md" "$tmp/.claude/worktrees/old/SKILL.md"
  sed -e 's/`\*\.csproj`, //' -e 's/`Procfile`, //' -e 's/`go\.sum`/`go.sum`, `a b`/' \
    "$root/references/gates.md" > "$tmp/references/gates.md"
  awk '{ print } /^ *\| `Gemfile` \|/ { print "   | `planted.build` | Planted | none |" }' \
    "$root/references/setup.md" > "$tmp/references/setup.md"
  printf '\n| A | B |\n|---|---|\n| one |\n\n| C | D |\n|---|---|\n| `x \\| y` | escaped |\n' >> "$tmp/README.md"
  planted=$(bash "$0" "$tmp" 2>&1)
  for p in 'would load as a skill: ./docs/SKILL.md' 'has no pattern "*.csproj"' \
    'has 15 hosting patterns' 'holds `a b`, which is not a pattern' \
    'supports planted.build' 'cells in this row: 1, in its header: 2'; do
    printf '%s\n' "$planted" | grep -Fq -- "$p" || err "self-check: a planted defect was not caught: $p"
  done
  [ "$(printf '%s\n' "$planted" | grep -c 'table: ')" = 1 ] \
    || err "self-check: the table check must report only the short row, not the row with an escaped bar"
  printf '%s\n' "$planted" | grep -Fq '.claude/worktrees' \
    && err "self-check: a SKILL.md in .claude/worktrees/ was reported"
  rm -f "$tmp/docs/SKILL.md"
  cp "$root/references/gates.md" "$root/references/setup.md" "$tmp/references/"
  cp "$root/README.md" "$tmp/"

  printf '\nSee pipeline.md, "No such section".\n' >> "$tmp/references/gates.md"
  if ! bash "$0" "$tmp" 2>&1 | grep -q 'No such section'; then
    err "self-check: a planted broken reference was not caught"
  fi
  for s in "$tmp"/skills/*/SKILL.md; do
    [ -f "$s" ] || continue
    printf '| `references/planted-missing.md` | never |\n' >> "$s"
    if ! bash "$0" "$tmp" 2>&1 | grep -Fq "${s#$tmp/} names references/planted-missing.md"; then
      err "self-check: a planted broken row in ${s#$tmp/} was not caught"
    fi
  done
  mkdir -p "$tmp/.claude-plugin"
  long=$(printf 'a%.0s' $(seq 1 501))
  sed "s/^\( *\"description\": *\"\)[^\"]*\"/\1$long\"/" "$root/.claude-plugin/plugin.json" \
    > "$tmp/.claude-plugin/plugin.json"
  if ! bash "$0" "$tmp" 2>&1 | grep -Fq "plugin.json description is 501 characters"; then
    err "self-check: a planted 501-character description was not caught"
  fi
  printf 'Store `git hash-object planted.md`.\n' >> "$tmp/references/debug.md"
  printf 'Use `git hash-object --stdin-paths`.\n' >> "$tmp/references/learning.md"
  printf 'Use `git hash-object --stdin --path=x`.\n' >> "$tmp/references/setup.md"
  # The forms of l, and next to them the right forms and the warning in the rule, which must stay quiet.
  printf 'Run `git show --no-textconv <ref>:<path>`.\n' >> "$tmp/references/debug.md"
  printf 'Run `git -C <folder> show <remote>/<target>:x`.\n' >> "$tmp/references/learning.md"
  printf 'Run `git --literal-pathspecs show <branch>:<path>`.\n' >> "$tmp/references/setup.md"
  printf 'Run `git show origin/main:.github/x`.\n' >> "$tmp/references/states.md"
  printf 'Run `git show "$ref:$p"`.\n' >> "$tmp/references/ui.md"
  printf 'Run `git -C <folder> show <sha>:<path>`, not `<ref>:<path>`.\n' >> "$tmp/references/tidy.md"
  printf 'Run `git show "${sha}:${p}"` or `git show <target sha>:<path>`.\n' >> "$tmp/references/tidy.md"
  printf 'Run `git show "$sha:$p"`, never `git show ":$p"`: `git show --format=%%h:%%s`.\n' >> "$tmp/references/tidy.md"
  planted=$(bash "$0" "$tmp" 2>&1)
  for p in debug learning setup; do
    printf '%s\n' "$planted" | grep -Fq "hashes by path: references/$p.md" \
      || err "self-check: a planted hash by path in $p.md was not caught"
  done
  for p in debug learning setup states ui; do
    printf '%s\n' "$planted" | grep -Fq "shows a ref by name: references/$p.md" \
      || err "self-check: a planted git show with a ref in $p.md was not caught"
  done
  printf '%s\n' "$planted" | grep -Fq 'shows a ref by name: references/tidy.md' \
    && err "self-check: a git show with a sha was reported"
fi

# a. References to sections.
refs=$(cat "$root/SKILL.md" "$root"/references/*.md "$root"/agents/*.md \
  | grep -oE '([A-Za-z0-9-]+)\.md, "[^"]+"' | sort -u)
while IFS= read -r ref; do
  [ -n "$ref" ] || continue
  file="${ref%%.md,*}.md"
  section="${ref#*\"}"
  section="${section%\"}"
  [ -f "$root/references/$file" ] || continue
  grep -E '^#{1,6} ' "$root/references/$file" | sed -E 's/^#{1,6} //' | grep -Fxq -- "$section" \
    || err "$file has no heading \"$section\" (cited as: $ref)"
done <<< "$refs"

# b. The Read-when table and references/.
table=$(grep -oE '^\| [a-z-]+\.md \|' "$root/SKILL.md" | sed -E 's/^\| ([a-z-]+\.md) \|$/\1/' | sort)
files=$(cd "$root/references" && ls *.md | sort)
[ "$table" = "$files" ] || err "SKILL.md Read-when table and references/ differ: $(diff <(echo "$table") <(echo "$files") | grep '^[<>]' | tr '\n' ' ')"

# c. Agent frontmatter.
for a in "$root"/agents/*.md; do
  name=$(basename "$a" .md)
  head=$(sed -n '1,/^---$/{p}' "$a" | sed -n '2,/^---$/p')
  for key in name description tools model; do
    printf '%s\n' "$head" | grep -q "^$key: " || err "agents/$name.md has no $key"
  done
  tools=$(printf '%s\n' "$head" | sed -n 's/^tools: //p')
  if [ "$name" != "researcher" ] && [ "$tools" != "Read, Grep, Glob" ]; then
    err "agents/$name.md tools are \"$tools\", expected \"Read, Grep, Glob\""
  fi
done

# d. The case count.
said=$(grep -oE '\(([0-9]+) cases;' "$root/.claude/orchestration/PROJECT.md" | head -n 1 | grep -oE '[0-9]+')
real=$(ls "$root"/evals/*/case.yaml 2>/dev/null | wc -l | tr -d ' ')
[ "$said" = "$real" ] || err "PROJECT.md says ${said:-no} cases, evals/ has $real"

# e. Skills in skills/.
for s in "$root"/skills/*/SKILL.md; do
  [ -f "$s" ] || continue
  dir=$(dirname "$s")
  for key in name description; do
    sed -n '2,/^---$/p' "$s" | grep -q "^$key:" || err "${s#$root/} has no $key"
  done
  size=$(wc -c < "$s" | tr -d ' ')
  [ "$size" -le 8000 ] || err "${s#$root/} is $size bytes, more than 8,000"
  named=$(grep -oE '^\| `[a-zA-Z/._-]+\.md` \|' "$s" | sed -E 's/^\| `([^`]+)` \|$/\1/' | sort)
  for ref in $named; do
    [ -f "$dir/$ref" ] || err "${s#$root/} names $ref, which does not exist"
  done
  for f in $(cd "$dir" && ls references/*.md templates/*.md 2>/dev/null); do
    echo "$named" | grep -Fxq "$f" || err "${s#$root/} has no Read-when row for $f"
  done
done

if [ -d "$root/skills" ] && [ -f "$root/.claude-plugin/plugin.json" ]; then
  tr -d ' \t\r\n' < "$root/.claude-plugin/plugin.json" | grep -q '"skills":\["\."\]' \
    || err 'plugin.json has no "skills": ["."], so the root SKILL.md would not load next to skills/'
fi
stray=$(cd "$root" && find . -name SKILL.md -not -path './SKILL.md' -not -path './skills/*/SKILL.md' \
  -not -path './.git/*' -not -path './.claude/worktrees/*' -not -path './node_modules/*' -not -path '*/results/*' 2>/dev/null)
[ -z "$stray" ] || err "SKILL.md outside the root and skills/*/ would load as a skill: $stray"

# f. The plugin.json description length. The sed reads a one-line description without escaped
# quotes, as plugin.json has it; any other form gives an empty match and fails.
pj="$root/.claude-plugin/plugin.json"
if [ -f "$pj" ]; then
  d=$(sed -n 's/^ *"description": *"\([^"]*\)",*[[:space:]]*$/\1/p' "$pj" | head -n 1)
  n=$(printf '%s' "$d" | LC_ALL=C.UTF-8 wc -m | tr -d ' ')
  if [ -z "$d" ]; then
    err "plugin.json has no one-line description"
  elif [ "$n" -gt 500 ]; then
    err "plugin.json description is $n characters, more than 500"
  fi
fi

# g. Hash by path.
for f in "$root/SKILL.md" "$root"/references/*.md "$root"/skills/*/references/*.md; do
  [ -f "$f" ] || continue
  while IFS= read -r hit; do
    [ -n "$hit" ] && err "hashes by path: ${f#$root/}:$hit"
  done <<< "$(sed -E 's/hash-object --stdin([^-[:alnum:]]|$)/STDIN-HASH\1/g' "$f" \
    | grep -nE 'git( -C [^ ]+)? +hash-object|STDIN-HASH[^`]*--path')"
done

# h. The file hash against a hostile folder. Run only on the real root: it needs git and a temp folder.
if [ -z "$1" ]; then
  cmd=$(grep -F '[ -f "$f" ] && ' "$root/references/gates.md" | head -n 1)
  grep -Fq 'e69de29bb2d1d6434b8b29ae775ad8c2e48c5391' "$root/references/gates.md" \
    || err 'gates.md, "File hash", does not name the empty hash'
  if [ -z "$cmd" ]; then
    err 'gates.md, "File hash", has no hash command'
  else
    # Git Bash drops the carriage return of a $'...' quote inside $( ). On Linux and macOS the quote
    # survives, so the run below would not catch it there: check the text too.
    case "$cmd" in
      *"\$'"*) err 'gates.md, "File hash": the command has a $'"'"'...'"'"' quote, which breaks inside $( ) on Git Bash' ;;
    esac
    case "$cmd" in
      *$'\r'*) err 'gates.md, "File hash": the command has a raw carriage return' ;;
    esac
    hash_check "$tmp/hostile" > "$tmp/hostile.out" 2>&1
    while IFS= read -r line; do
      [ -n "$line" ] && err "file hash: $line"
    done < "$tmp/hostile.out"

    # i. Inherited GIT_* variables. Each path is absolute, because the check changes folder. Export
    # them, as a git hook does: with VAR=x before a function name, unset brings back the older value.
    t="$tmp/target"
    new_repo "$t"
    before=$(repo_state "$t")
    (
      export GIT_DIR="$t/.git" GIT_WORK_TREE="$t" GIT_INDEX_FILE="$t/.git/planted-index"
      export GIT_CONFIG_PARAMETERS="'core.autocrlf=false'" GIT_CONFIG_COUNT=1
      export GIT_CONFIG_KEY_0=core.autocrlf GIT_CONFIG_VALUE_0=false GIT_TRACE="$t/.git/config"
      hash_check "$tmp/env-check"
    ) > "$tmp/env.out" 2>&1
    while IFS= read -r line; do
      [ -n "$line" ] && err "git environment: the check printed: $line"
    done < "$tmp/env.out"
    [ "$before" = "$(repo_state "$t")" ] || err "git environment: the target repository changed"

    # i. A failed git init inside a repository. A plain file named refs makes git init fail and
    # leaves no valid .git, so git would use the outer repository.
    o="$tmp/outer"
    new_repo "$o"
    mkdir -p "$o/inner/.git"
    : > "$o/inner/.git/refs"
    before=$(repo_state "$o")
    hash_check "$o/inner" > "$tmp/init.out" 2>&1
    grep -Fq 'git init failed.' "$tmp/init.out" \
      || err "failed git init: git init did not fail. This check proves nothing."
    [ "$before" = "$(repo_state "$o")" ] || err "failed git init: the outer repository changed"
  fi
fi

# j. The forced-high list.
rows="$root/tests/forced-high-paths.txt"
list=$(awk '/^## Forced-high paths/ { s = 1 } s && /^- CI and automation/ { b = 1 } b && /^[ \r]*$/ { exit } b' \
  "$root/references/gates.md" | tr -d '\r')
# One bullet per line, so a bullet can be picked by its name.
bullets=$(printf '%s\n' "$list" | awk '/^- / && n++ { print "" } { printf "%s ", $0 } END { print "" }')
access=$(printf '%s\n' "$bullets" | grep '^- Access and secrets:')
hosting=$(printf '%s\n' "$bullets" | grep '^- Hosting and deploy files:' | ticked)
gate_parts=$(printf '%s\n' "${access%%case-insensitive*}" | ticked)
gate_patterns=$( { printf '%s\n' "$bullets" | grep -v -e '^- Access and secrets:' -e '^- Hosting and deploy files:'
  printf '%s\n' "${access##*Also }"; } | ticked)
all_patterns=$(printf '%s\n%s\n' "$gate_patterns" "$hosting")
if [ ! -f "$rows" ]; then
  err "forced-high: tests/forced-high-paths.txt is missing"
elif [ -z "$gate_parts" ] || [ -z "$gate_patterns" ] || [ -z "$hosting" ]; then
  err 'forced-high: cannot read the bullets of gates.md, "Forced-high paths"'
else
  while IFS= read -r x; do
    case "$x" in
      *[!A-Za-z0-9._*/-]*) err "forced-high: gates.md holds \`$x\`, which is not a pattern. Move it out of the backticks." ;;
    esac
  done <<< "$all_patterns"
  row_patterns="" row_parts="" count=""
  while IFS='|' read -r kind name path; do
    kind="${kind// /}" name="${name// /}" path="${path# }"
    path="${path%$'\r'}"
    case "$kind" in
      ''|'#'*) ;;
      count) count="$path" ;;
      pattern)
        row_patterns="$row_patterns$name"$'\n'
        shopt -s nocasematch
        glob_path "$name" "$path" \
          || err "forced-high: pattern \"$name\" does not match its example $path. Fix the row."
        shopt -u nocasematch ;;
      part)
        row_parts="$row_parts$name"$'\n'
        ( gate_parts="$name" all_patterns=""; forced_high "$path" >/dev/null ) \
          || err "forced-high: name part \"$name\" does not match its example $path. Fix the row." ;;
      none)
        hit=$(forced_high "$path") \
          && err "forced-high: $path must stay out, but \"$hit\" matches it. Make that entry in gates.md narrower." ;;
      *) err "forced-high: unknown row type \"$kind\" in tests/forced-high-paths.txt" ;;
    esac
  done < "$rows"
  compare() { # what, the gates.md list, the list of the rows
    local x
    while IFS= read -r x; do
      [ -n "$x" ] && err "forced-high: gates.md has no $1 \"$x\", but tests/forced-high-paths.txt has a row for it. Put it back in gates.md, or remove the row."
    done <<< "$(LC_ALL=C comm -13 <(printf '%s\n' "$2" | LC_ALL=C sort -u) <(printf '%s\n' "$3" | LC_ALL=C sort -u))"
    while IFS= read -r x; do
      [ -n "$x" ] && err "forced-high: $1 \"$x\" in gates.md has no row in tests/forced-high-paths.txt. Add a row with an example path."
    done <<< "$(LC_ALL=C comm -23 <(printf '%s\n' "$2" | LC_ALL=C sort -u) <(printf '%s\n' "$3" | LC_ALL=C sort -u))"
  }
  compare pattern "$gate_patterns" "$row_patterns"
  compare "name part" "$gate_parts" "$row_parts"
  n=$(printf '%s\n' "$hosting" | LC_ALL=C sort -u | wc -l | tr -d ' ')
  [ "$n" = "$count" ] || err "forced-high: gates.md has $n hosting patterns, tests/forced-high-paths.txt says ${count:-none}. Check which one changed, then update the count row."

  # The first column of the ecosystem table. build.gradle(.kts) stands for two names.
  names=$(awk -F'|' '/^ *\| File \| Ecosystem \|/ { t = 1; next } t && !/^ *\|/ { exit } t { print $2 }' \
    "$root/references/setup.md" | ticked | sed -E 's/^(.*)\((.*)\)$/\1 \1\2/' | tr ' ' '\n')
  [ -n "$names" ] || err "forced-high: cannot read the ecosystem table of setup.md"
  while IFS= read -r x; do
    [ -n "$x" ] || continue
    ( shopt -s nocasematch
      while IFS= read -r g; do glob_path "$g" "${x//\*/x}" && exit 0; done <<< "$all_patterns"
      exit 1 ) || err "forced-high: setup.md supports $x, but no pattern in gates.md matches it. Add a pattern."
  done <<< "$names"
fi

# k. Table rows. Only \| is not a separator, also inside backticks, as GitHub reads it.
while IFS= read -r hit; do
  [ -n "$hit" ] && err "table: $hit"
done <<< "$(cd "$root" && find SKILL.md README.md references agents skills -name '*.md' -exec awk '
  FNR == 1 { code = 0; want = 0 }
  /^ *(```|~~~)/ { code = !code; want = 0; next }
  code { next }
  !/^ *\|/ { want = 0; next }
  { row = $0; gsub(/[\\][|]/, "", row); sub(/^ *[|]/, "", row); sub(/[|][ \r]*$/, "", row)
    n = gsub(/[|]/, "", row) + 1
    if (!want) want = n
    else if (n != want) print FILENAME ":" FNR ": cells in this row: " n ", in its header: " want ". Make them equal." }' {} +)"

# l. A ref before the colon of git show.
for f in "$root/SKILL.md" "$root"/references/*.md "$root"/agents/*.md "$root"/skills/*/SKILL.md \
  "$root"/skills/*/references/*.md; do
  [ -f "$f" ] || continue
  while IFS= read -r hit; do
    [ -n "$hit" ] && err "shows a ref by name: ${f#$root/}:$hit. Use <sha>:<path> (pipeline.md, Paths in git commands)."
  done <<< "$(sed -e 's/\(<[^<>]*sha>\):/\1 /g' -e 's/\$sha:/$sha /g' -e 's/\${sha}:/$sha /g' "$f" \
    | grep -nE 'git( [^`]*)? show [^`]*[^ "`]:[^ %`]')"
done

[ "$fail" = 0 ] && echo "structure-test: all checks pass"
exit "$fail"
