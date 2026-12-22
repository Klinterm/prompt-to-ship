#!/usr/bin/env bash
# The guard before a git, gh or glab command, only in a repository that opted in (references/gates.md,
# "The guard hook"). Read-only and offline: it reads the command as text and runs none of it. It
# prints a block or a question, or nothing. Besides one awk it starts no program.
folder="${CLAUDE_PROJECT_DIR:-.}"
f="$folder/.claude/orchestration/PROJECT.md"
# A linked worktree has no PROJECT.md when git excludes that file: use the one of the main worktree.
# Its path is in the .git file, which can come from anyone: read only the start of that line.
if [ ! -f "$f" ] && [ -f "$folder/.git" ]; then
  IFS= read -r -n 4096 line < "$folder/.git"
  line="${line%$'\r'}"
  case "$line" in
    "gitdir: "*/.git/worktrees/*)
      line="${line#gitdir: }"
      # The hook stays offline. In the root folder, //, /net and /proc (in Git Bash) can lead to another
      # computer. macOS ignores the case of /net. Git writes ../ only at the start, and no backslash.
      rest="$line"
      while [ "$rest" != "${rest#../}" ]; do rest="${rest#../}"; done
      [ "$rest" = "$line" ] || rest="/$rest"
      case "$rest" in
        /proc/* | /[Nn][Ee][Tt]/* | *//* | */./* | */../* | *\\*) exit 0 ;;
      esac
      case "$line" in
        /* | ?:*) ;;
        *) line="$folder/$line" ;;
      esac
      f="${line%/.git/worktrees/*}/.claude/orchestration/PROJECT.md" ;;
  esac
fi
[ -f "$f" ] || exit 0

# Off switch, for the user only: prompt-to-ship.guard = false in the user's global git config.
# Works in bash 3.2 (macOS): no ${x,,}.
shopt -s nocasematch
for config in "$HOME/.gitconfig" "${XDG_CONFIG_HOME:-$HOME/.config}/git/config"; do
  [ -f "$config" ] || continue
  section=""
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%%[#;]*}"
    line="${line//[[:space:]]/}"
    line="${line//\"/}"
    case "$line" in
      \[*) section="$line" ;;
      guard=false|guard=no|guard=off|guard=0)
        [[ "$section" == "[prompt-to-ship]" ]] && exit 0 ;;
    esac
  done < "$config"
done

# Always exit 0. Exit code 2 of a hook blocks the command, and a broken awk exits 2: then every git
# command would stop. The answer is only in the output.
GUARD_PROJECT="$f" LC_ALL=C awk -f "${CLAUDE_PLUGIN_ROOT}/hooks/guard.awk" 2>/dev/null
exit 0
