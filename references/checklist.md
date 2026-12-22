# Checklist per change request

Read at stage 4, and use section 4 at stage 6. PROJECT.md adds the commands and
rules for this repository; they win. A line that names something the project does not have (a
database, translations, CI) does not apply.

## 1. Before you start

- [ ] If there is a remote: fetch again. If the branch is behind, rebase before the review, never
      after it: that changes the reviewed sha (gates.md, gate 8).
- [ ] Check which remote you push to (`git remote -v`). A misnamed remote can be production.

## 2. Build, with proof

- [ ] The build and the checks from PROJECT.md pass.
- [ ] Bug fix (a change the BRIEF calls a fix): the first line of the test's failing output from
      before the fix, or one line why there is none, for example no test harness.
- [ ] Compiler or analyzer errors about arguments, types or unresolved names are real errors.
- [ ] If CI does not run for this branch, build locally.
- [ ] If the project has a database: a schema change has a migration with a rollback, checked
      against the real schema.

## 3. Read the diff

- [ ] No secrets, tokens or passwords.
- [ ] No broken characters (encoding damage like `Ã` or `Â`), no mixed line endings in
      configuration files.
- [ ] Comments explain why, not history. No names, no dates, except the `valid:` period of an
      outside fact.
- [ ] With a confirmed `domain.md`: every invariant that the diff touches has a test, or a line
      that says why it cannot have one.
- [ ] Every outside fact in the diff is a CONFIRMED value from the fact table, with `source:` and
      `valid:` next to it (research.md).
- [ ] Unused code, keys and translations are removed, not commented out.
- [ ] Every new user-facing text exists in every supported language.

## 4. Change request (stage 6)

- [ ] Only the topic branch is pushed, with an explicit refspec, to an explicit target branch.
- [ ] Under Tested, the findings of stage 5 in a table with the columns ID | Severity | Answer |
      Reviewer verdict | Summary (pipeline.md, "Answers" and "Loop rules"). Reviewer verdict is the
      last verdict with its reviewer and round, for example `FIXED (SR, round 2)`; `marker` for a
      Low fix that no reviewer re-read; `-` when no verdict applies (DECLINE, ESCALATE, NOT RUN, or
      no follow-up round). A row of severity Medium or higher
      without FIXED or CONTEST ACCEPTED is gate 4. Summary is one line: what the finding is, plus
      the evidence for CONTEST or the reason for DECLINE; for a security finding that is not fixed,
      only `security, ask the author for details`. No findings: one line "No findings". A
      reviewer that did not run: a row `<prefix> | - | NOT RUN | - | <reason>`.
- [ ] Below the table, the `Set aside:` lines of the fresh reviewer from every round, copied without
      rewording and without duplicates, at most 5 in total, then "more in the review"; only when
      there are any (also in the quick lane).
