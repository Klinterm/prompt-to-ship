# The rules of the guard hook. guard.sh starts it with PROJECT.md and then the hook input. It prints
# one JSON answer, deny or ask, or nothing. It never answers "allow", and it never runs or opens
# what it reads: the command and PROJECT.md are only compared as text.
# Works in every awk (gawk, mawk, the awk of macOS): no gensub, no {n} in a pattern.

# PROJECT.md: the pipeline mode and the shared branches. In a workspace the branches are in the
# column "Target branch" of the table under "Repositories".
FILENAME == ARGV[1] {
  sub(/\r$/, "")
  if ($0 ~ /^Pipeline mode: defer[ \t]*$/) defer = 1
  if (match($0, /^[-* \t]*Default target branch:/)) share(substr($0, RSTART + RLENGTH))
  if ($0 ~ /^#/) { repos = ($0 ~ /^## Repositories[ \t]*$/); column = 0 }
  if (repos && $0 ~ /^[ \t]*\|/) {
    cells = split($0, cell, "|")
    if (column) { if ($0 !~ /^[-:| \t]*$/) share(cell[column]) }
    else for (i = 2; i < cells; i++) if (cell[i] ~ /^[ \t]*Target branch[ \t]*$/) column = i
  }
  next
}
{ input = input (input == "" ? "" : "\n") $0 }

END {
  shared["main"] = 1; shared["master"] = 1
  powershell = (input ~ /"tool_name"[ \t]*:[ \t]*"PowerShell"/)
  s = json_command(input)
  L = length(s)
  # Longer than any real command line: stay silent, so the hook stays fast.
  if (L == 0 || L > 60000) exit 0
  p = 1
  while (p <= L) parse("")
  if (answer != "")
    printf "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"%s\",\"permissionDecisionReason\":\"%s\"}}\n", answer, reason
  exit 0
}

# Add the first word of a PROJECT.md value to the shared branches.
function share(b) {
  gsub(/[`<>"*]/, "", b); sub(/^[ \t]+/, "", b); sub(/[ \t,;(].*$/, "", b); sub(/\.$/, "", b)
  sub(/^refs\/heads\//, "", b)
  if (b != "") shared[b] = 1
}

# The text of tool_input.command, with the JSON escapes undone. A key inside another text cannot
# match: its quotes are escaped there.
function json_command(j,    r, out, c) {
  if (!match(j, /"tool_input"[ \t]*:/)) return ""
  r = substr(j, RSTART + RLENGTH)
  if (!match(r, /"command"[ \t]*:[ \t]*"/)) return ""
  r = substr(r, RSTART + RLENGTH)
  out = ""
  while (match(r, /["\\]/)) {
    out = out substr(r, 1, RSTART - 1)
    c = substr(r, RSTART, 1)
    if (c == "\"") return out
    c = substr(r, RSTART + 1, 1)
    r = substr(r, RSTART + 2)
    if (c == "n") out = out "\n"
    else if (c == "t") out = out "\t"
    else if (c == "r" || c == "b" || c == "f") out = out " "
    else if (c == "u") { out = out unicode(substr(r, 1, 4)); r = substr(r, 5) }
    else out = out c
  }
  return ""
}

# A \u escape: some JSON writers use it for & < > and '. Any other one is no part of a git word.
function unicode(h) {
  h = tolower(h)
  if (h == "0026") return "&"
  if (h == "003c") return "<"
  if (h == "003e") return ">"
  if (h == "0027") return "'"
  return "?"
}

# The character at position i. It reads from a small copy, because substr on a long text is slow in
# some awks.
function at(i) {
  if (i < from || i >= from + 512 || !from) { from = i; part = substr(s, i, 512) }
  return substr(part, i - from + 1, 1)
}

# Read commands from position p up to the closing sign end (")", a backtick, or "" for the end of
# the text), and check each one. A part that the shell fills in, such as a variable, becomes a "$".
function parse(end,    w, n, cur, has, drop, c, d) {
  n = 0; cur = ""; has = 0; drop = 0
  while (p <= L) {
    c = at(p); d = at(p + 1)
    if (end != "" && c == end) { p++; break }
    if (c == "#" && !has) { while (p <= L && at(p) != "\n") p++; continue }
    if (c !~ /[ \t\n;|&()<>]/ && !(powershell && c ~ /[{}]/)) {
      # A part of a word.
      has = 1
      if (c == (powershell ? "`" : "\\")) { if (d != "\n") cur = cur d; else if (cur == "") has = 0; p += 2 }
      else if (c == "'") { p++; cur = cur single() }
      else if (c == "\"") { p++; cur = cur double() }
      else if (powershell && c == "@" && (d == "'" || d == "\"")) { herestring(d); cur = cur "$" }
      else if (c == "$" && d == "(") { inner(); cur = cur "$" }
      else if (c == "$" && d == "{") { while (p <= L && at(p) != "}") p++; p++; cur = cur "$" }
      else if (c == "$" && d == "'" && !powershell) { p += 2; cur = cur ansi() }
      else if (c == "`") { p++; parse("`"); cur = cur "$" }
      else { cur = cur c; p++ }
      continue
    }
    # The word ends here. The target of a redirect, and the number before one, are no words.
    if ((c == ">" || c == "<") && cur ~ /^[0-9]+$/) { cur = ""; has = 0 }
    if (has) { if (drop) drop = 0; else w[++n] = cur; cur = ""; has = 0 }
    if (c == " " || c == "\t") { p++; continue }
    if (c == "<" && d == "<" && !powershell) {
      p += 2
      if (at(p) == "<") { p++; drop = 1 } else heredoc_word()
      continue
    }
    if ((c == ">" || c == "<") && d == "(") { p += 2; parse(")"); continue }
    if (c == ">" || c == "<" || (c == "&" && d == ">")) {
      p++
      while (p <= L && at(p) ~ /[>&|]/) p++
      drop = 1
      continue
    }
    p++
    if (c == "\n") heredocs()
    check(w, n); n = 0; drop = 0
    if (c == "(") parse(")")
  }
  if (has && !drop) w[++n] = cur
  check(w, n)
}

# At "$(": arithmetic is skipped, a command inside is checked.
function inner(    e) {
  e = at(p + 2) == "(" ? index(substr(s, p), "))") : 0
  if (e) p += e + 1
  else { p += 2; parse(")") }
}

function single(    a, c) {
  a = ""
  while (p <= L) {
    c = at(p++)
    if (c == "'") {
      if (!powershell || at(p) != "'") return a
      p++
    }
    a = a c
  }
  return a
}

# The $'...' form of bash. An escape in it becomes a "$": not plain text.
function ansi(    a, c) {
  a = ""
  while (p <= L) {
    c = at(p++)
    if (c == "'") return a
    if (c == "\\") { c = "$"; p++ }
    a = a c
  }
  return a
}

function double(    a, c, d) {
  a = ""
  while (p <= L) {
    c = at(p); d = at(p + 1)
    if (c == "\"") {
      p++
      if (!powershell || d != "\"") return a
      p++; a = a c
    }
    else if (c == (powershell ? "`" : "\\")) { if (d != "\n") a = a d; p += 2 }
    else if (c == "$" && d == "(") { inner(); a = a "$" }
    else if (c == "`") { p++; parse("`"); a = a "$" }
    else { a = a c; p++ }
  }
  return a
}

# The word after <<. The text it announces starts after the next line break.
function heredoc_word(    c, a, dash) {
  dash = 0; a = ""
  if (at(p) == "-") { dash = 1; p++ }
  while (p <= L && at(p) ~ /[ \t]/) p++
  while (p <= L) {
    c = at(p)
    if (c ~ /[ \t\n;&|<>()]/) break
    if (c !~ /['"\\]/) a = a c
    p++
  }
  heredoc[++heredoc_count] = a; heredoc_dash[heredoc_count] = dash
}

# Skip the texts of the open heredocs: they are data for a command.
function heredocs(    k, e, line) {
  for (k = 1; k <= heredoc_count; k++)
    while (p <= L) {
      e = index(substr(s, p), "\n")
      if (e) { line = substr(s, p, e - 1); p += e } else { line = substr(s, p); p = L + 1 }
      if (heredoc_dash[k]) sub(/^\t+/, "", line)
      if (line == heredoc[k]) break
    }
  heredoc_count = 0
}

function herestring(q,    e) {
  e = index(substr(s, p + 2), "\n" q "@")
  p = e ? p + e + 4 : L + 1
}

# One simple command: the words w[1..n]. Skip what may stand before the program.
function check(w, n,    i, name) {
  i = 1
  while (i <= n) {
    if (w[i] ~ /^[A-Za-z_][A-Za-z0-9_]*=/) i++
    else if (w[i] ~ /^(if|then|else|elif|do|while|until|!|\{|time|command|builtin|exec|nohup|env|sudo|nice|xargs|timeout)$/) {
      i++
      while (i <= n && w[i] ~ /^(-.*|[0-9.]+[smhd]?)$/) i++
    }
    else break
  }
  if (i > n) return
  name = tolower(w[i]); sub(/^.*[\/\\]/, "", name); sub(/\.exe$/, "", name)
  if (name == "git") check_git(w, i + 1, n)
  else if (name == "gh" || name == "glab") check_merge(name, w, i + 1, n)
}

function check_git(w, i, n) {
  while (i <= n && w[i] ~ /^-/) i += (w[i] ~ /^(-C|-c|--git-dir|--work-tree|--namespace|--config-env|--attr-source)$/) ? 2 : 1
  if (i <= n && w[i] == "push") check_push(w, i + 1, n)
}

# Is a the option full, or the start of it? Git accepts a start of at least min characters.
function option(a, full, min) { return length(a) >= min && index(full, a) == 1 }

function check_push(w, i, n,    a, k, c, pos, np, force, lease, del, all, tags, ended, r, plus, colon, dst) {
  np = 0; force = 0; lease = 0; del = 0; all = 0; tags = 0; ended = 0
  for (; i <= n; i++) {
    a = w[i]
    if (ended || a !~ /^-./) pos[++np] = a
    else if (a == "--") ended = 1
    else if (option(a, "--dry-run", 4)) return
    else if (a == "--force") force = 1
    else if (a ~ /^--force-w/) lease = 1
    else if (option(a, "--delete", 4)) del = 1
    else if (option(a, "--all", 4) || option(a, "--branches", 3) || option(a, "--mirror", 3)) all = 1
    else if (option(a, "--tags", 4)) tags = 1
    else if (a ~ /^--(push-option|repo|receive-pack|exec|recurse-submodules)$/) i++
    else if (a !~ /^--/)
      for (k = 2; k <= length(a); k++) {
        c = substr(a, k, 1)
        if (c == "n") return
        if (c == "f") force = 1
        if (c == "d") del = 1
        if (c == "o") { if (k == length(a)) i++; break }
      }
  }
  if (all) { every_branch(); return }
  if (np < 2) {
    if (force) plain_force()
    else if (!tags) not_named()
    return
  }
  for (k = 2; k <= np; k++) {
    r = pos[k]
    if (r == "tag" && k < np) { k++; if (force) plain_force(); continue }
    plus = sub(/^\+/, "", r)
    colon = index(r, ":")
    dst = colon ? substr(r, colon + 1) : r
    if (dst ~ /^(refs\/)?tags\//) { if (force || plus) plain_force() }
    else if (r == ":" || dst ~ /\*/) every_branch()
    else if (dst == "" || dst == "HEAD" || dst ~ /^@|[$?{}[]/) not_named()
    else {
      sub(/^(refs\/)?heads\//, "", dst)
      if (dst in shared) {
        if (force || plus || lease) shared_force(dst)
        else if (del || colon == 1) say("ask", "if you allow this, the shared branch " safe(dst) " is deleted on the server, for everyone. If you refuse, the command does not run. Allow only if you asked to delete it.")
        else say("ask", "if you allow this, your commits go straight to " safe(dst) ", a shared branch, without a change request. Others get them, and the change may go live. If you refuse, the command does not run. Allow only if you want this now.")
      }
      else if (force || plus) plain_force()
    }
  }
}

# A merge through the host: gh pr merge, glab mr merge.
function check_merge(tool, w, i, n,    a, pos, np, admin, sha) {
  np = 0; admin = 0; sha = ""
  for (; i <= n; i++) {
    a = w[i]
    if (a == "--help" || a == "-h" || a == "--disable-auto") return
    if (a == "--match-head-commit" || a == "--sha") { if (++i <= n) sha = w[i] }
    else if (a ~ /^--(match-head-commit|sha)=/) { sha = a; sub(/^[^=]*=/, "", sha) }
    else if (a ~ /^--admin/ && a != "--admin=false") admin = 1
    else if (a ~ /^(-R|--repo|-b|--body|-F|--body-file|-t|--subject|-A|--author-email|--message|--squash-message)$/ || (tool == "glab" && a == "-m")) i++
    else if (a !~ /^-/) pos[++np] = a
  }
  if (np < 2) return
  if (tool == "gh" ? pos[1] != "pr" || pos[2] != "merge" : pos[1] != "mr" || pos[2] !~ /^(merge|accept)$/) return
  if (admin) say("deny", "--admin skips the branch protection. Merge without --admin, with --match-head-commit <full sha of the reviewed commit>.")
  else if (!defer && !full_sha(sha)) say("deny", "tie the merge to the reviewed commit: add " (tool == "gh" ? "--match-head-commit" : "--sha") " with its full sha, written out, not a variable. Do not take the sha from the host's current head.")
}

function full_sha(x) { return (length(x) == 40 || length(x) == 64) && x !~ /[^0-9a-fA-F]/ }
function safe(x) { gsub(/[^A-Za-z0-9._\/-]/, "?", x); return x }

function every_branch() { say("deny", "this push can send every branch, and --mirror can also delete branches on the server. Push one branch: git push <remote> <branch>:refs/heads/<branch>.") }
function not_named() { say("deny", "name the remote and the branch in plain text (not HEAD, @ or a variable), so this check can see where the push goes: git push <remote> <branch>:refs/heads/<branch>.") }
function plain_force() { say("deny", "a plain force push can delete the work of others. Remove --force, -f and the leading +. On a topic branch use --force-with-lease.") }
function shared_force(b) { say("deny", "never force push to " safe(b) ", a shared branch. Put your commits on a topic branch and open a change request.") }

# A block wins over a question, and the first one of a kind is kept.
function say(kind, text) {
  if (answer == "deny" || answer == kind) return
  answer = kind
  reason = kind == "ask" ? "prompt-to-ship: " text : "prompt-to-ship guard: " text " Do not run it another way. If you cannot follow this, stop and tell the user why. Running it in their own terminal is their own decision."
}
