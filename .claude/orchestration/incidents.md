Written by stage 8. Edit by hand if you like.

### INC-005 (2026-12-22, miss)
- Symptom: the guard test failed in CI on Linux with "printf: write error: Broken pipe", while the hook
  gave the right answer.
- Missed at stage: 4 (prove: the test of 2.44.0)
- Caught at stage: after the merge (CI of the change for 2.44.2)
- Root cause: in a folder without a project file the hook stops without reading its input. When it
  stopped before the test had written that input, printf gave an error, and the test counted that
  message as a failure.
- What did not work: nothing tried.
- Fix: version 2.44.2, `check` in tests/guard-test.sh drops the error text of its own printf.
- Lesson: none (failed the lesson test: one-off)

### INC-004 (2026-12-22, miss)
- Symptom: on Windows in Git Bash, reviewers got empty files for paths that start with a dot, such as
  `.github/`, and nobody was told. A history search for a word such as `/api/users` came back empty in
  the same way.
- Missed at stage: 4 (prove: no test case exported a path that starts with a dot from `origin/main` in
  Git Bash)
- Caught at stage: after the merge (the lead saw empty files during another change)
- Root cause: Git Bash rewrites an argument `<ref>:<path>` when the ref has a `/` and the path starts
  with a dot. Git then fails, and the redirect leaves an empty file that looks like an export.
- What did not work: `rev-parse` for the sha (a tag with the name of the branch wins), and a rule that
  cuts the start of a search word (it missed paths such as `@/x`).
- Fix: version 2.44.2, references/pipeline.md "Paths in git commands": the commit sha first, an export
  counts only when git exits with 0, and `MSYS_NO_PATHCONV=1` before `git show`, `log` and `blame`.
- Lesson: test tests/structure-test.sh (check l: a `git show` rule names a commit sha, not a branch).
  The exit code rule has no automated test, only TESTING.md case 292. A command split over two lines is
  not seen.

### INC-003 (2026-12-22, miss)
- Symptom: a prepared `.git` file could make the guard hook of 2.44.0 contact another computer through
  `/proc` or `/net`, or work so long that it hit its time limit.
- Missed at stage: 2 (plan of the guard hook)
- Caught at stage: after the merge (the security review of the next change)
- Root cause: the hook refused the two network forms that were known (`//` and a backslash), and it read
  a line from someone else's file without a limit.
- What did not work: nothing tried.
- Fix: version 2.44.1, both hooks refuse `/proc`, `/net`, a `//` anywhere, `/./` and a later `/../`, and
  read at most 4,096 characters of the line.
- Lesson: test tests/reminder-test.sh (a path through `/proc`, a long `.git` line, and both hooks find
  the project file with the same lines). `/net` has no test: it needs a folder in the root of the system.

### INC-002 (2026-10-27, miss)
- Symptom: in a test repository whose main branch deploys on every push, autonomy level `merge`
  would let a merge reach production without the user.
- Missed at stage: 2 (plan of the autonomy levels)
- Caught at stage: after the merge (first real test run)
- Root cause: the autonomy design treated merge and release as separate steps.
- What did not work: nothing tried.
- Fix: version 2.3.0, references/autonomy.md "Deploys on merge".
- Lesson: references/autonomy.md "Deploys on merge" (skill repository only)

### INC-001 (2026-10-27, miss)
- Symptom: version 2.1.0 shipped with "version 2.0.0" in the README status line.
- Missed at stage: 4 (prove: the release checks)
- Caught at stage: after the merge (the maintainer saw it)
- Root cause: the README named the version, and no check compared it with plugin.json.
- What did not work: nothing tried.
- Fix: the README names no version and points to CHANGELOG.md.
- Lesson: check command in CI (TESTING.md static check 3, run before each release)
