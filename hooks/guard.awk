# The rules of the guard hook. guard.sh starts it, with the hook input on standard input and the path
# of PROJECT.md in GUARD_PROJECT. It prints one JSON answer, deny or ask, or nothing. It never answers
# "allow". It opens only PROJECT.md, and it runs nothing: the command is only compared as text.
# Works in every awk (gawk, mawk, the awk of macOS): no gensub, no {n} in a pattern.

# The path is not an argument of awk: awk reads an argument like a=b as a setting, not as a file. A
# file or a line far longer than a real one is cut off, so it cannot hold up the user's commands.
BEGIN {
  file = ENVIRON["GUARD_PROJECT"]
  while (++lines <= 5000 && (getline line < file) > 0) if (length(line) <= 2000) project(line)
  shared["main"] = 1; shared["master"] = 1
}
{ input = input (input == "" ? "" : "\n") $0 }

END {
  answer = ""; reason = ""
  if (length(input) > 400000) exit 0
  powershell = (input ~ /"tool_name"[ \t]*:[ \t]*"PowerShell"/)
  s = json_command(input)
  L = length(s)
  # Longer than any real command line: stay silent, so the hook stays fast.
  if (L == 0 || L > 60000) exit 0
  p = 1
  while (p <= L) parse("")
  if (answer == "ask") reason = question()
  if (answer == "deny" || answer == "ask")
    printf "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"%s\",\"permissionDecisionReason\":\"prompt-to-ship guard hook: %s\"}}\n", answer, reason
  exit 0
}

# One line of PROJECT.md: the pipeline mode and the shared branches. In a workspace the branches are
# in the column "Target branch" of the table under "Repositories".
function project(text,    cells, cell, i) {
  sub(/\r$/, "", text)
  if (text ~ /^Pipeline mode: defer[ \t]*$/) defer = 1
  if (match(text, /^[-* \t]*Default target branch:/)) share(substr(text, RSTART + RLENGTH))
  if (text ~ /^#/) { repos = (text ~ /^## Repositories[ \t]*$/); column = 0 }
  else if (repos && text ~ /^[ \t]*\|/) {
    if (repos == 2 && !column) return
    cells = split(text, cell, "|")
    if (repos == 2) { if (text !~ /^[-:| \t]*$/) share(cell[column]) }
    else for (i = 2; i < cells; i++) if (cell[i] ~ /^[ \t]*Target branch[ \t]*$/) column = i
    repos = 2
  }
}

# Add the first word of a PROJECT.md value to the shared branches.
function share(b) {
  gsub(/[`<>"*]/, "", b); sub(/^[ \t]+/, "", b); sub(/[ \t,;(].*$/, "", b); sub(/\.$/, "", b)
  sub(/^refs\/heads\//, "", b)
  if (b != "") shared[b] = 1
}

# The text of tool_input.command, with the JSON escapes undone. A key inside another text cannot
# match: its quotes are escaped there. The text is cut at each backslash and read once, because
# copying the rest at each escape takes a minute on a long text.
function json_command(j,    r, cut, n, k, out, part, c, e) {
  if (!match(j, /"tool_input"[ \t]*:/)) return ""
  r = substr(j, RSTART + RLENGTH)
  if (!match(r, /"command"[ \t]*:[ \t]*"/)) return ""
  n = split(substr(r, RSTART + RLENGTH), cut, /\\/)
  out = ""; part = ""
  for (k = 1; k <= n; k++) {
    r = cut[k]
    if (k > 1 && r == "") { part = part "\\"; r = cut[++k] }
    else if (k > 1) {
      c = substr(r, 1, 1); r = substr(r, 2)
      if (c == "n") c = "\n"
      else if (c == "t") c = "\t"
      else if (c == "r" || c == "b" || c == "f") c = " "
      else if (c == "u") { c = unicode(substr(r, 1, 4)); r = substr(r, 5) }
      part = part c
    }
    e = index(r, "\"")
    if (e) return out part substr(r, 1, e - 1)
    part = part r
    if (length(part) > 2000) { out = out part; part = "" }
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
  if (i < from || i >= from + 512 || !from) { from = i; near = substr(s, i, 512) }
  return substr(near, i - from + 1, 1)
}

# Read commands from position p up to the closing sign end (")", a backtick, or "" for the end of
# the text), and check each one. A part that the shell fills in, such as a variable, becomes a "$".
# Below 100 levels it does not go deeper, and the caller reads on.
function parse(end,    w, n, cur, has, drop, c, d) {
  if (depth >= 100) return
  depth++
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
    # The word ends here. The target of a redirect is no word, nor the number before one, nor the *
    # of PowerShell (*>&1).
    if ((c == ">" || c == "<") && (cur ~ /^[0-9]+$/ || (powershell && cur == "*"))) { cur = ""; has = 0 }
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
    if (c == "(" && !(at(p) == "(" && arithmetic())) parse(")")
  }
  if (has && !drop) w[++n] = cur
  check(w, n)
  depth--
}

# At "$(": check the command inside.
function inner() {
  p += 2
  if (at(p) != "(" || !arithmetic()) parse(")")
}

# At the second "(" of "((": skip arithmetic, where << is no heredoc. Two subshells look the same, so
# never skip a text with a word that check looks for.
function arithmetic(    e) {
  if (depth >= 100) return 0
  e = index(substr(s, p), "))")
  if (!e || tolower(substr(s, p, e)) ~ /push|merge|accept|guard/) return 0
  p += e + 1
  return 1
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
    else if (powershell && w[i] ~ /^\$/ && w[i + 1] ~ /^[+]?=$/) i += 2
    else if (powershell && w[i] ~ /^\$[A-Za-z0-9_:]*[+]?=./) sub(/^[^=]*=/, "", w[i])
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
  if (i > n) return
  if (w[i] == "push") check_push(w, i + 1, n)
  # The off switch. Reading or removing it is fine; the name with a value after it sets it.
  else if (w[i] == "config")
    for (i++; i < n; i++) if (tolower(w[i]) == "prompt-to-ship.guard") deny("only the user changes the setting of the guard hook.")
}

# Is a the option full, or the start of it? Git accepts a start of at least min characters.
function option(a, full, min) { return length(a) >= min && index(full, a) == 1 }

function check_push(w, i, n,    a, k, c, pos, np, force, lease, del, all, tags, ended, r, plus, colon, dst) {
  np = 0; force = 0; lease = 0; del = 0; all = 0; tags = 0; ended = 0
  for (; i <= n; i++) {
    a = w[i]
    if (ended || a !~ /^-./) pos[++np] = a
    else if (a == "--") ended = 1
    else if (option(a, "--dry-run", 4) || a == "--help" || a == "-h") return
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
        else ask(del || colon == 1 ? "delete" : "push", dst)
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
  if (admin) deny("--admin skips the branch protection. Merge without --admin, with --match-head-commit <full sha of the reviewed commit>.")
  else if (!defer && !full_sha(sha)) deny("tie the merge to the reviewed commit: add " (tool == "gh" ? "--match-head-commit" : "--sha") " with its full sha, written out, not a variable. Do not take the sha from the host's current head.")
}

function full_sha(x) { return (length(x) == 40 || length(x) == 64) && x !~ /[^0-9a-fA-F]/ }
# Letters, digits and . _ / - only, so a branch name cannot break the answer or add text to it.
function safe(x) { gsub(/[^A-Za-z0-9._\/-]/, "?", x); return x }

function every_branch() { deny("this push can send every branch, and --mirror can also delete branches on the server. Push one branch: git push <remote> <branch>:refs/heads/<branch>.") }
function not_named() { deny("name the remote and the branch in plain text (not HEAD, @ or a variable), so the guard hook can see where the push goes: git push <remote> <branch>:refs/heads/<branch>.") }
function plain_force() { deny("a plain force push can delete the work of others. Remove --force, -f and the leading +. On a topic branch use --force-with-lease. To move a tag, stop and ask the user.") }
function shared_force(b) { deny("never force push to " safe(b) ", a shared branch. Put your commits on a topic branch and open a change request.") }

# The first block is kept. A block wins over a question.
function deny(text) {
  if (answer == "deny") return
  answer = "deny"
  reason = text " Do not run it another way. If you cannot follow this, stop and tell the user why. Running it in their own terminal is their own decision."
}

# Remember each shared branch that the command pushes to or deletes: the user answers once, for the
# whole command, so the question must name them all.
function ask(what, b) {
  if (answer == "") answer = "ask"
  if ((what, b) in asked) return
  asked[what, b] = 1
  names[what] = names[what] (names[what] == "" ? "" : " and ") safe(b)
  if (++count[what] == 2) many[what] = "es"
}

function question(    q) {
  q = "if you allow this, "
  if (count["push"]) q = q "your commits go straight to the shared branch" many["push"] " " names["push"] ", without a change request. Others get them, and the change may go live. "
  if (count["delete"]) q = q (count["push"] ? "Also, " : "") "the shared branch" many["delete"] " " names["delete"] (count["delete"] > 1 ? " are" : " is") " deleted on the server, for everyone. "
  return q "If you refuse, nothing in this command runs. Allow only if you want " (count["push"] + count["delete"] > 1 ? "all of this now." : "this now.")
}
