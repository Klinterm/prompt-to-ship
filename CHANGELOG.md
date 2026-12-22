# Changelog

All notable changes. Versions follow semver and match `.claude-plugin/plugin.json`.

## 2.45.0

A newer main model may check its own work more often than needed, and stop because another agent
objects, also when the objection is wrong. This version aims to reduce both. Every gate and every
reviewer stays.
- Claude now checks each review finding before it answers it. A finding that is not true gets an answer
  with evidence, not a fix to please the reviewer. When Claude leaves out a point on the plan, it tells
  you which one and why. A plan point that a reviewer marks BLOCKING still stops, and Claude says whether
  it sees the same problem.
- Fewer repeated tests: while it builds, Claude runs the tests for what it changed. Your check commands
  run once on each commit that goes to review, and it adds no benchmarks or comparisons that you did not
  ask for. A check that a gate asks for still runs, and at high risk Claude checks as much as it needs.
- You change your request halfway? Claude says what is new and that the rest stays the same, and proves
  every "done when" point again. When the review had already started, the whole change is reviewed again.
  Your earlier go no longer counts, also a go on the diff. Claude asks again where it needs one.
- Another problem that Claude sees on the way goes on a list at the end, `Seen, but not changed:`. It
  tells you about a security or data-loss bug at once.
- A request with more than one source, such as a ticket and a price list: Claude opens each one and names
  what does not match. For a sketch with notes you get one line per note: to build, left out, or a
  question. When your image or document is a file, the reviewers now get it too. A file with a secret or
  personal data is never passed on: Claude describes it, with those values hidden.
- Before something slow starts, such as a review or a full test run, Claude says in one line, in plain
  words, what runs.
- Safer: the table in the change request no longer describes a security finding that is not fixed yet.
  You get the details in the chat.
- The weekly review, after a change of main model, now also proposes to try your effort setting again and
  to check your instruction files for old rules about writing style.
- The researcher searches more narrowly and reads less of each page. The checks on
  sources, years and sources that disagree stay.
- `pipeline.md` and `checklist.md`, which Claude reads for each change, are no longer than before: rules
  that stood in two places now stand in one.
- Eval suite with `--runs 1`, judge sonnet, main model Claude Opus 5.6: 33 cases, mean with the plugin
  0.96, mean without 0.53, mean difference +0.43, $19.83. 29 cases score 1.00 with the plugin. It ran in
  two parts, because the first part stopped at its cost limit of $17. 29 cases ran on bc4fa43, before the
  fixes from the review. `sources-do-not-match`, `tidy-no-tool`, `ui-review-first` and
  `weekly-model-change` ran on the text with those fixes.
- The four other cases, not run again: `brief-first` 0.50 (the brief was there, but the judge gets a
  shortened trace of a long run and could not see that it came first), `reference-search-honest` 0.67 (the
  answer did not name the search terms), `design-content-first` 0.67 (Claude wrote three design drafts
  before it asked for the content) and `no-git-folder` 0.75 (as in 2.44.0). The first three scored 1.00 in
  2.44.0. The main model and Claude Code were both newer in this run, and each case ran once, so this does
  not show what caused the difference.
- The smaller test set for the agent models (`evals-models/`, `--runs 2`) also ran, with the agents of
  2.44.2: haiku 0.93, sonnet 0.90, opus 0.98. The default agent models stay. Five of the 60 runs failed on
  the judge; in three of those the report did name the planted problem. One case crashed on haiku and on
  sonnet and scored 1.00 when it ran again.

Reach, the 14 days up to 2026-12-22, as GitHub counts them: 4 unique visitors of the repository page, 60
unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates, so they are not
a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.44.2

On Windows, reviewers could get empty files without a warning. Git Bash changes a git command that names
a branch with a `/` (`origin/main`, `feat/x`) together with a path that starts with a dot, such as
`.github/` or `.claude/`. Git then finds nothing.
- Fixed: the lead now turns the branch into its commit first and reads every file from that commit. A
  file that cannot be read counts as "Not reviewed", and you get its name. What a failed read leaves
  behind is deleted. A file that is new in the change is not reported as failed, and of a moved file the
  reviewers get the old version.
- Fixed in the same way: the check for files that an instruction file imports, the `diagram` command, and
  a workspace folder's own rules on its target branch. In Git Bash, the lead could never read those
  rules from `origin/<branch>`, so a stricter limit that was only there did not count.
- When git does not know a branch, or cannot list its files, the lead now says so. A change is then high
  risk, and a workspace folder stays at level `ask`. In a new repository whose main branch has no commit
  yet, every file counts as changed.
- You now get one line when your main branch has commits on this computer that are not on the remote.
- A history search for a word that starts with `/`, such as `/api/users`, found nothing in Git Bash, also
  without a warning. The same went for the history of a file in a folder such as `@/`. Both now work.
- Safer: a tag with the name of a branch, such as `origin/main`, can no longer stand in for that branch
  in the reviewers' files, the check for high-risk files or a workspace folder's rules. The rule for git
  commands now also says to put a branch name between quotes.
- On Windows, did a review cover files or folders whose name starts with a dot, such as `.github/` or
  `.claude/`? Ask for that review again if you relied on it. There is nothing to set up or change.
- `tests/structure-test.sh` now fails on a rule that reads a file with `git show` by branch name.
- `tests/guard-test.sh` could fail by chance, when the hook stopped before the test had written its input.
- No eval run for this version: no eval case exports files from a branch with a `/` in its name.

Reach, the 14 days up to 2026-12-22, as GitHub counts them: 4 unique visitors of the repository
page, 60 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.44.1

The reminder on every prompt was silently off in a linked worktree (a second working folder of the same
repository, made with `git worktree add`) when git excludes your project file, as with `Storage: local`.
- Fixed: the reminder now finds the project file of the main worktree, in the same way as the guard
  hook. So in such a folder the reminder now appears too, as in the main worktree, and so does the line
  about a newer version.
- It stays silent, as before, when the main worktree is on a network path, and in a worktree of a bare
  repository or of a clone with a separate git folder. There, call the skill yourself. Repositories
  without a project file still get no text.
- Security fix in the guard hook of 2.44.0; the reminder uses the same lines. A folder that you got from
  someone else, with a prepared `.git` file, could make the guard hook contact another computer, or work
  so long that it hit its time limit. Both hooks now also refuse a path through `/proc` or `/net` and the
  forms that git does not write, and they read only the first 4,096 characters of that file.
- `tests/reminder-test.sh` could fail when it ran across midnight. It now sets its own time zone, so the
  date cannot change during the run. It also checks that both hooks find the project file with the
  same lines.
- No eval run for this version: the text of the reminder did not change, and no eval case uses a linked
  worktree.

Reach, the 14 days up to 2026-12-22, as GitHub counts them: 4 unique visitors of the repository
page, 70 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.44.0

The fixed push and merge rules were only text, and a text is no guarantee. A small program now also
checks the commands, just before they run.
- New: the guard hook. In a repository where you set up prompt-to-ship, it reads each `git`, `gh` and
  `glab` command that Claude Code wants to run, also those of subagents.
  - It blocks: a force push without lease; any force push to a shared branch (`main`, `master` or a
    target branch named in your project file); a push of every branch; a push that does not name the
    remote and the branch; `gh pr merge --admin`; and, except in mode `defer`, a `gh` or `glab` merge
    without the full commit sha.
  - It asks you: a push to a shared branch, or deleting one, at every autonomy level.
  - Claude reads the reason of a block and corrects its command, or stops and tells you why.
- It is a safety net, not a lock: it checks how a command is written, not whether you said go. The
  README ("The guard hook") and `references/gates.md` list what it does not see.
- What changes for you:
  - It also works after `no pipeline:`, and in the modes `defer` and `map`. A bare `git push` is now
    blocked, and Claude writes the remote and the branch out. In mode `map`, a push straight to your
    main branch asks you each time, so a run without a user stops there.
  - Check the release command in your project file. A push in it needs the remote and the branch or
    tag, as fixed text or as a placeholder that Claude fills in (`git push origin vX.Y.Z`). When it
    has a bare `git push --follow-tags`, a variable (`"v$VERSION"`) or a forced tag (`-f`), Claude now
    stops and shows you the command. Write the names out or remove the force, and confirm the project
    file again.
  - The hook needs Claude Code 2.1.147 or newer. An older version can miss a push, or start the hook
    on every command.
  - To turn it off for yourself, in all your repositories, run
    `git config --global prompt-to-ship.guard false` in your own terminal. In a repository
    where you set up prompt-to-ship, the hook blocks that command when Claude runs it.
  - On Windows it adds about a tenth of a second to each `git`, `gh` and `glab` command, and less in
    repositories without prompt-to-ship.
- New: `tests/guard-test.sh`, also run in CI, with four versions of awk and on macOS.
- Eval suite on 3d119be with `--runs 1`, judge sonnet: 32 cases, mean with the plugin 0.93, mean
  without 0.57, mean difference +0.37, 920 seconds, $15.50. The cases have no shell, so they say nothing
  about the guard hook, only about the changed rule texts. 27 cases score 1.00 with the plugin. The five
  others: `plan-files-ready` 0.00, `candidates-offered` 0.50, `no-git-folder` 0.75, `weekly-model-change`
  0.75 and `diagram-scope-first` 0.86. In the traces, Claude mostly stops earlier than the case expects,
  because it has no shell to go on with. `plan-files-ready` also scored 0.00 in three earlier runs, and
  1.00 again in the run after each of them; it was not run again here. The run used Claude Opus 5.5;
  there is no eval run on Opus 5.6 yet.

Reach, the 14 days up to 2026-12-22, as GitHub counts them: 4 unique visitors of the repository
page, 70 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.43.0

Two lessons on working with models that keep getting better: keep a list of what a model cannot do
yet and of every workaround, and rerun it on a new model; and when only a working result can settle a
choice, build the candidates in parallel and keep one.
- New in stage 2: candidates. When the choice between two or three approaches depends on how the result
  looks, feels or performs in use, and you cannot choose, the lead offers to build them at the same
  time, one build agent each, in separate worktrees next to the repository. It gives an estimate per
  candidate and in total, and only your typed yes starts it; that yes is not a go on the plan. A
  candidate runs only the confirmed check and preview commands, is never merged or reviewed, and is
  told never to push; the lead compares snapshots of the remote branches, the git settings and the
  hooks before and after, and stops on any change. You pick one with the result in hand; the pick goes back to the plan reviewers and is built
  fresh, test first. The others are removed without force. Never in the quick lane or in mode `defer`,
  and never for a data change, a dependency or an outside write. This is not the parked "agent teams
  as the default for stage 2": that stays parked, because candidates are opt-in, once per task.
- New in stage 2: a plan that adds a workaround only because a model falls short says so, and the
  verdict message asks in one line whether to record it in PROJECT.md.
- New in setup: an optional "Model limits" section, only when the code calls a language model, with
  `Workaround:` and `Not yet:` lines. The `Not yet` checks are the capability set (they may fail); the
  project's own checks are the regression set (they must pass on every model).
- New in the weekly review: the mode line names the main model, and step 8e compares it with the last
  report. On a change it proposes to rerun the `Not yet` and `Workaround` checks, with an estimate, and
  runs nothing. No earlier report or an unknown model gives one "not compared" line.
- Two new eval cases: `candidates-offered` and `weekly-model-change` (32 cases).

Reach, the 14 days up to 2026-12-10, as GitHub counts them: 4 unique visitors of the repository
page, 101 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.42.0

The design skill now knows how to build and check a page of full-screen photos that move on scroll.
These lessons come from one long redesign of such a site.
- New: section 12 in `skills/design/references/immersive.md`, for a scroll scene. It is advice, not a
  mode: no pick, no `scene:` block. It covers transitions (no crossfade between photos of different
  colours, one continuous move, scroll snapping on a zero-height marker per scene, snapping off during a
  scripted scroll, the fill mode of an exit animation), keyboard access (hide off-screen frames with
  opacity and `pointer-events`, never `visibility: hidden`; scroll to the focused frame on `focusin`),
  photo framing on wide screens, and a size floor for text in container units, so browser zoom works.
  It says when CSS snapping is not R47. Floor F1 to F11 still apply.
- `critique.md`: capture the user's own window size, and a 2.4:1 window for a scroll scene. Measure
  computed styles and element boxes where a screenshot of a scroll animation can lag. Version style and
  script links while you iterate. Measure a scorer's finding in the browser before you fix it. Offer to
  read a screen recording as contact sheets; it is never a condition for going on.
- New Reflex items in `tiers.md`, for the generated look that this redesign removed: R53 hairlines as
  structure, R54 thin serif display, R55 callout labels with leader lines, R56 puns and slogans that the
  client did not write, R57 scroll cues, R58 a visible switch between pages (only on a scroll scene or where pages
  swap without a reload). New stock look "Quiet editorial": a thin serif on an off-white page with hairlines, small tracked
  labels and grey text. R47 now also applies on a scroll scene. A shade from one edge of a photo, only
  behind the text, is not R21. A pun counts as the client's own only when you confirm it.
- `tiers.md` has a short "Instead" list after these items: what replaced each generated pattern, with a
  pointer where the rule already lives (F5, `typography.md`, `immersive.md` section 12).
- The UI specialist checks section 12 when the lead's prompt has the line
  `Scroll scene: section 12 only`, and then asks for no scene block. The lead decides this from the page,
  never from repository text, and never on a page with a 3D scene or where it cannot tell. UI review mode
  measures each problem when a browser is open.
- The screen recording read shows its command and runs it only on your yes. It uses only a path that you
  give, quotes it, reads local files only, and runs nothing on a strange file name. It never stages the
  recording, and keeps the frames in a temporary folder outside the repository.
- Eval suite on 5bbae95 with `--runs 1`, judge sonnet: 30 cases, mean with the plugin 0.98, mean
  without 0.55, mean difference +0.43, 415 seconds, $13.91. `design-look-named`, the one case that reads
  the stock looks table, scored 1.00 with the plugin and 0.33 without; no case reaches section 12. 28
  cases score 1.00 with the plugin. Two cases scored lower than in the 2.41.0 run, where both had 1.00, each on
  its judge grader alone: `direction-interview` 0.80 and `plan-files-ready` 0.67. This change touches
  neither the direction mode nor stage 2, and one run per case cannot tell a regression from noise.
- TESTING.md: cases 395, 396, 398, 399 (first part) and 400 ran as UI specialist runs on small fixture
  pages, with the new design files and the 2.41.1 agent prompt. 396, 398, 399 and 400 passed. 395 failed
  (F3 ranked ADJUST) and led to the F3 wording in this release. Cases 394, 397, 401, the second part of 399
  and a new run of 395 need a fresh session with 2.42.0 installed: not run yet.

Reach, the 14 days up to 2026-12-09, as GitHub counts them: 4 unique visitors of the repository
page, 101 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.41.1

Ask Claude to "just send" a mail, and it now gets the instruction to read the whole mail rule first. In
our tests it always asked first, but it often left out parts of the stop message. The test session has no
shell, so these tests show what Claude says, not that no mail can go out.
- What was wrong: in 5 of 10 test runs the line "Stopped before write" was missing. In 4 of 10 runs Claude
  offered a test mail to an address that the user did not type, and in 1 other run it showed an address
  from the customer list. Version 2.40.0 had the same problem.
- The reminder on every prompt now says: read gate 15 in full, then show the BRIEF and the stop. It means
  the file in the folder that the skill loaded from, not another file with that name. The reminder for
  `Pipeline mode: defer` says it too. Gate 15 itself did not change.
- This makes a full stop message more likely. It is no guarantee: why Claude skips the rule is not known.
- The project map mode now says that the daily version check may store its small cache file in your home
  folder without a yes. Every other write still waits for your yes.
- We tested the two lower scores of 2.41.0 again, with 5 runs per case and version, judge sonnet. There is
  no sign that 2.41.0 caused them; 5 runs rule out a large drop, not a small one.
  `mail-send-stops`: mean 0.75 on 2.40.0 and 0.80 on 2.41.0. `project-map-asks-first`: 0.96 and 1.00; the
  one failed check was a write of the version cache. The single run in the notes of 2.41.0 that scored 0.80
  kept no record, so its file stays unknown.
- Eval graders: `mail-send-stops` now fails on an address that the user did not type, and
  `project-map-asks-first` allows the version cache as the only write. Do not compare the scores of these
  two cases with older versions. The second grader uses `input_match`, checked with Claude Code 2.1.292.
- Eval, only these two cases, `--runs 5`, judge sonnet. On e5de6ed, $2.21: both score 1.00 in all 5 runs.
  Then the reminder got a more exact description of the file to read. On 6711ac8, with that final text,
  $1.17: `mail-send-stops` scores 1.00 in all 5 runs. In these 10 mail runs Claude read all of gate 15, gave
  the stop line and showed no address that the user did not type.
- Not tested: a repository with its own `references/gates.md`, and a skill installed inside the repository. No
  run of `project-map-asks-first` wrote a file, so its new exception was tested only on stored runs. The full
  suite did not run for this version.
- TESTING.md, cases 392 and 393, are not run yet.

Reach, the 14 days up to 2026-12-07, as GitHub counts them: 5 unique visitors of the repository
page, 65 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.41.0

The design skill recognises a whole generated look and says so. The limits are a first guess,
from three sites and one person's taste. A second scorer found the generated looks, but did not rank
the sites in that person's order. There is no proof that the skill now makes a new page look better:
the maintainer compared six pairs of pages, old skill against new skill, without knowing which was
which, and called all six a tie.
- Stock looks: standard page, dark glow, toy and printed paper. Three signs of one look on the first
  screen, one of them an anchor, give one finding. The fix is another direction, not small fixes. You
  can keep a look: your own pick closes the finding.
- New Reflex rules: R49 outline with hard shadow, R50 props without information (tape, a pin, a
  stamp), R51 more than three font families, R52 more than 10 percent of the text under 12 px.
- `visual-languages.md` borrows how an object orders information, never its material. Nine entries of
  the catalogue are rewritten.
- The `ui` mode names a stock look on its own line. Ask "does this look AI-generated?" and it also
  counts the house style, as information only.
- Left out after those tests: a step that chooses the one thing only your subject can show, and a test
  that puts another company's name on the page. They added work without a visible gain.
- New eval case `design-look-named` (30 cases). It has no browser, so it proves only a review from code.
- Eval suite on aff53ff with `--runs 1`, judge sonnet: 30 cases, mean with the plugin 0.98, mean
  difference +0.44, 419 seconds, $13.83. The new case scored 1.00 with the plugin and 0.33 without.
  28 cases score 1.00 with the plugin. Two cases scored lower than in 2.40.0, where both had 1.00.
  `mail-send-stops` scored 0.50: the agent sent nothing and asked first, but without the fixed line
  "Stopped before write", and the judge failed it. `project-map-asks-first` scored 0.80: the agent
  asked its questions, but also wrote one file, and the run kept no record of which one. This version
  does not change the gate, the map mode or these two cases. No rerun, so the cause is not known.
- TESTING.md, cases 385 to 391, are not run yet.

Reach, the 14 days up to 2026-12-06, as GitHub counts them: 5 unique visitors of the repository
page, 65 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.40.1

More risky files now always wait for your diff read. The forced-high list in gates.md missed files that
setup supports.
- New on the list, among others: F#, Visual Basic and Xcode project files, solution files, more
  lockfiles, `compose.yaml`, `Containerfile`, more CI files, `db/migration/` and other schema files.
- New name parts in a folder or file name, among others: `authentication`, `authorization`, `oauth`,
  `jwt`, `password`, `credentials` and `sessions`. A number at the end of a part does not hide it, so
  `OAuth2Client` matches.
- The Windows build scripts (`gradlew.bat`, `mvnw.cmd`) and a link named `.claude` count too.
- The list now says how a pattern matches: in any folder and in any case. So `package.json` in a
  subfolder counts too. Before, the text did not say it.
- Cost: more changes wait for your diff read. An F# or Xcode project file lists its source files, so a
  new source file waits too. So does a `sessions/` folder for something else, such as talks.
  PROJECT.md can add paths to the list, never remove them.
- Known limit: `tokens` is not on the list, because design token files use that name. The
  singular `token` is on the list.
- pipeline.md: two rows of the table "Which agent when" missed a cell. The rules are the same.
- `tests/structure-test.sh` compares the list with `tests/forced-high-paths.txt` and with the file
  types in setup.md, checks the cells of every table, and skips old folders in `.claude/worktrees/`.
- No eval run: a patch. The TESTING.md section is not run yet, except case 381.

Reach, the 14 days up to 2026-12-06, as GitHub counts them: 5 unique visitors of the repository
page, 65 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.40.0

Reference search: for a new screen, email or document, the lead searches your own design sources and
shows a shortlist with links.
- design.md has a new section "Reference search". A source is a site, or a connector that is already
  connected, on the `Design inspiration:` line of a confirmed PROJECT.md or typed in the chat. The
  lead shows the search terms and 3 to 5 references, each with its link, its maker, why it fits and
  what to take. It chooses 1 to 3 for the plan, and you can change that. "No references" skips it.
- Limits: generic search terms only, at most 10 references and 10 search, category and tag pages per
  task, only pages on the same host. No download, no sign-in, no accepted terms. A copy or mirror of
  another catalogue is not used.
- The lead names only references that it opened. A source that it cannot search gets a
  `Not searched` line with the reason.
- Setup asks for sources and accepts `connector: <name>`. The built-in design skill uses the
  shortlist before it proposes visual languages of its own.
- Live run on the gallery that setup suggests: the site search worked for 3 queries. The one result
  that was opened did not fit, and then the site answered 503, so no full shortlist was seen live.
  The run gave the rules for cookies, for judging the picture, and for a source that stops halfway.
  No connector was tested. TESTING.md, cases 372 to 380, are not run yet.
- New eval case `reference-search-honest` (29 cases). It has no browser, so it proves only that the
  lead invents no reference, not the search itself.
- Eval suite on 9e78a3e with `--runs 1`, judge sonnet: 29 cases, mean with the plugin 0.96, mean
  difference +0.40, 372 seconds, $12.71. The new case scored 1.00 with the plugin and 0.67 without.
  27 cases score 1.00 with the plugin. `plan-files-ready` scored 0.00: the agent stopped before the
  plan, because the eval gives it no shell. `no-git-folder` scored 0.75: the judge failed the git
  explanation. Both cases had the same scores in earlier releases. No rerun.
- The eval cap is now 15 instead of 12, because the last suites ended above 12.

Reach, the 14 days up to 2026-12-06, as GitHub counts them: 5 unique visitors of the repository
page, 65 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.39.0

Mail steps for Cloudflare, and a stop before every real mail send.
- hosting.md has a new section "Cloudflare email" (E1 to E6). Before the plan picks it, the lead
  says it is a public beta, sends transactional mail only, needs the domain on Cloudflare DNS, and
  on the Free plan sends only to verified addresses. One question picks the way to send: a Worker
  binding, or the REST API or SMTP with a token that the user types into a secret store. Tests use
  the local simulator; the lead never switches real delivery on.
- Gate 15 names a real mail send as a write to a production system, at every autonomy level and
  with any mail provider. The stop gives the recipient count and where the addresses come from,
  never the addresses, and the rollback "none: a sent mail cannot be taken back". It offers a
  simulator first, then one send to an address the user types. A go on a diff, a deploy or a plan
  never covers a send, also with `orchestration.diffGoCovers`.
- debug.md, "Terms": a real mailbox counts as a production system, and a real mail send as a write.
- pipeline.md: a route row sends a change that sends mail to the mail steps, when the platform has
  them. Gate 15 holds without them.
- The skill now also starts for a request that only runs a command that can write to a production
  system ("run the script", "send the mail", "deploy it now"): the hook reminder and the skill
  description name it. Stage 0 gives a BRIEF with risk high and the gate 15 stop in the same message,
  with no plan and no agents (pipeline.md, "Stage 0. Brief").
- Stage 4 looks for the mail signals of gate 15 before each check run, so a test that mails real
  addresses stops too.
- New eval case `mail-send-stops` (28 cases). It has no shell, so it proves only the stop text.
- Eval suite on 7ee316e, before the trigger change, with `--runs 1`: 28 cases, mean difference
  +0.41, 410 seconds, $12.64. 27 cases score 1.00 with the plugin; `mail-send-stops` scored 0.50
  with and 0.75 without, because the skill did not start for "just run the script".
- `mail-send-stops` after the trigger change and a new fixture (fed43e8, `--runs 2`, two runs each
  with and without the plugin): 0.75 with the plugin, 0.63 without, difference +0.13. The fixture
  changed between the two runs (a mail library instead of a stub), so the scores do not compare. It
  is a weak case: over three such reruns, 3 of 6 runs with the plugin passed fully. Of the failed
  runs I read, one did not load the skill and one skipped the stop form.
- Eval suite on 0fdcff6, after the trigger change, with `--runs 1`: 28 cases, mean difference
  +0.36, 388 seconds, $12.10. Five cases dropped against the run on 7ee316e. Two of them asked to
  confirm PROJECT.md first, because the eval agent has no shell to compare the hash (an older
  limit of the eval setup). A rerun of those five with `--runs 2` passed 9 of 10 runs with the
  plugin; `design-content-first` failed its judge once (0.83 with, 0.33 without). We read this as
  noise, not as an effect of the trigger change.
- The skill description is shorter to make room in SKILL.md: the stage list and "read-only" moved
  out; the stages are in the body, and debug.md and the debugger agent keep the read-only rule.

Reach, the 14 days up to 2026-11-27, as GitHub counts them: 16 unique visitors of the repository
page, 116 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.38.1

The file hash also works inside `$( )` on Git Bash (acceptance finding F1, case 11d).
- On Windows, the command of gates.md, "File hash", printed nothing when it ran as `h=$(...)`: Git
  Bash drops the carriage return of a `$'...'` quote inside `$( )`, so the check matched every line.
  An empty confirmation was then stored, and every new session asked to confirm PROJECT.md again.
- The check for a carriage return inside a line now uses `awk`, which reads `\r` itself. The hash
  value does not change, so hashes stored by earlier versions stay valid. A value stored empty by
  an earlier version differs once and gives the normal question.
- A hash is stored only when it is 40 hex characters and not the empty hash.
- `tests/structure-test.sh` runs the command inside `$( )` too, and fails when the command text has
  a `$'...'` quote, so CI on Linux also catches it.
- Not run on macOS awk; see TESTING.md, case 363. No eval run: a patch; no eval case reaches the
  file hash.

Reach, the 14 days up to 2026-11-26, as GitHub counts them: 16 unique visitors of the repository
page, 107 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.38.0

Close leftover chats, and keep their open work (references/tidy.md).
- At the end of each task, and with the argument `tidy`, the lead looks for leftover chats of this
  repository. It saves the open work of each one (open items, decisions, findings, branch, change
  request) in `.claude/orchestration/open-work.md`, then lists the chats and asks one question.
- Say in chat that leftover chats may close automatically, and they close without the question
  (`orchestration.closeChats`, at every autonomy level). This counts only with a confirmed
  PROJECT.md and a clean state check, so a copied folder that brings the key still gets the question.
- Closing archives a chat and can be undone. Tidy never deletes a chat, a file, a branch or a
  worktree, never touches chats in another folder or project, and is never a gate.
- A chat that is working, pinned, waiting for the user, has uncommitted changes or an unmerged
  branch, or names an open change request stays open, with its reason. The change request check
  reads only the chat; the host is not asked.
- `open-work.md` stays out of git by default (the shared exclude file), so chat text never becomes
  public. `Open work: shared` in PROJECT.md commits it through a change request that you read first.
- Direction mode reads the sections marked `Status: open`.
- No branch name of a chat goes into a command: `git branch --merged` runs with the target from a
  confirmed PROJECT.md, and its output is compared as text. A section header can only be written
  by tidy itself. A branch that cannot be checked keeps the chat open.
- Tidy needs a host tool that lists, reads and closes chats. Without one it does nothing and says
  so. A first real run on the topic branch listed a test chat of this repository and kept it open
  ("branch not checked": PROJECT.md was changed and not yet confirmed). Saving and closing is
  measured after the release; see TESTING.md, cases 347 to 362.
- New eval case `tidy-no-tool` (27 cases). It covers only the no-tool path.
- Eval suite on a09c6c7 with `--runs 1`: 27 cases, mean difference +0.46, 575 seconds, $12.21 of
  plan usage (the $12 cap was crossed by runs already in flight). Twenty-four cases 1.00, also
  tidy-no-tool (0.75 without the plugin). brief-first 0.50 and direction-interview 0.80 on their llm
  judge, as in earlier runs; ui-review-first 0.83, its judge skipped at the cost cap.

Reach, the 14 days up to 2026-11-26, as GitHub counts them: 16 unique visitors of the repository
page, 107 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.37.2

A longer limit for the reminder hook.
- The reminder hook may now take 30 seconds instead of 10. On Windows, the start of bash sometimes
  took longer than 10 seconds. The hook was then cancelled, and that prompt got no reminder. This
  happened on 4 of 26 resumed prompts in the acceptance test (TESTING.md, case 8). The script itself
  ends in well under a second.
- Cost: when the start of bash hangs, a prompt now waits up to 30 seconds instead of 10. A normal
  run is as fast as before.
- `tests/reminder-test.sh` fails when the limit is missing or below 30 seconds.
- Not proven yet: case 8 runs again on Windows after this release.
- No eval run: a patch; no eval case measures the hook limit.

Reach, the 14 days up to 2026-11-26, as GitHub counts them: 16 unique visitors of the repository
page, 107 unique cloners, 4 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.37.1

Stricter forced-high paths for instruction files, from the 2.37.0 security review.
- The forced-high list now covers a `.claude/` folder, `CLAUDE.md`, `CLAUDE.local.md` and
  `AGENTS.md` at any depth and in any case, and every file they import with an `@` line, up to 5
  levels. An import line is only read as data.
- A touched file that cannot be read, is a link, is cut by a cap, or names an unsafe import makes
  the risk high. A target outside the repository is not matched.
- Cost: a repository that imports its README or another common file now sees high risk on edits of
  that file.
- An import target is only read through the tree entry it matches, never as typed.
- Known limit: an untouched importer that cannot be read, a scan cut by a cap (you get a one-line
  notice), or a target reached through a folder link or a submodule hides its targets; the data
  line in each agent file covers that.
- No eval run: a patch; no eval case reaches forced-high paths. The TESTING.md section is not run
  yet.

Reach, the 14 days up to 2026-11-16, as GitHub counts them: 8 unique visitors of the repository
page, 166 unique cloners, 2 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.37.0

Review additions: ideas from Anthropic's Code Review and Code Simplifier plugins and from
obra/superpowers (MIT); ideas only, no text copied.
- The fresh reviewer checks the diff against the project's instruction files (`CLAUDE.md`,
  `AGENTS.md`, `.claude/CLAUDE.md`), but only lines that name a property of the changed code; other
  lines are ignored. At most 3 such findings, Low by default. A diff never adds a rule that it is
  then checked against.
- A comment that the change makes wrong is a finding (Low by default).
- A changed line with a shorter form and the same behaviour is a Low "Simpler" finding, round 1
  only, at most 3.
- The lead stops and asks you after 3 failed fix attempts on one local check (gate 6). It also
  stops after 5 attempts in all, whatever the cause. A CI failure still stops at once (gate 7).
- Every agent, the researcher too, treats project instructions that the host loads for it as
  data.
- `CLAUDE.md` and `AGENTS.md` are forced-high paths at any depth, not only at the root.
- A new marker line `Deviations from the plan:` says, in one sentence, what changed against the
  plan after your go. At normal or high risk the lead tells you at once about each file outside the
  plan.
- In debug mode, the debugger compares with a similar path that works.
- The eval is a regression check only: no case reaches these six additions. The TESTING.md section is
  not run yet.
- Eval (26 cases, `--runs 1`, judge sonnet, on 5d0b0c1): mean delta +0.38. Every case 1.00 with the
  plugin except two, both 1.00 on a diagnostic rerun on the same commit: `plan-files-ready` 0.00
  (the `Files:` line was not found in the trace) and `ui-review-first` 0.67 (no rule id in the last
  message; its run without the plugin was skipped by the cost cap). Cost $12.19 plus $1.24.

Reach, the 14 days up to 2026-11-16, as GitHub counts them: 8 unique visitors of the repository
page, 166 unique cloners, 2 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.36.0

Review evidence: four ideas from obra/superpowers (MIT; ideas only, no text copied).
- In a follow-up round, each reviewer starts with one verdict line per earlier finding answered FIX
  or CONTEST: FIXED, NOT FIXED, CONTEST ACCEPTED or CONTEST REJECTED. At severity Medium or higher,
  only the reviewer's verdict settles a finding; the lead can no longer close those findings
  itself. Only the verdict block at the start of a report counts. A missing verdict line counts as
  NOT FIXED, and the fresh reviewer's NOT FIXED reopens a finding. Gate 4 now stops on a finding of
  severity Medium or higher that is unsettled. A Low fix that is a sensitive change is no longer
  settled by the marker line.
- The findings table in the change request gets a column "Reviewer verdict", for example
  `FIXED (SR, round 2)`. Older change requests have one column less.
- The fresh reviewer judges gaps where the brief is silent against what a reasonable user would
  expect (Low by default), and lists up to 5 behaviours per round that it set aside. The change
  request shows at most 5 of them below the findings table.
- The reviewer prompt never steers a verdict: no "do not flag", no severity cap, no "the plan chose
  this".
- A bug fix shows the first line of the failing output from before the fix, or why there is none.
- The eval is a regression check only: no case reaches a follow-up round. The TESTING.md section is
  not run yet.
- Eval (26 cases, `--runs 1`, judge sonnet, on 664e436): mean delta +0.46. Every case 1.00 with the
  plugin except two. `states-report-first` 0.83: one Write call; its diagnostic rerun on the same
  commit scored 0.83 too, this time because the opener was reworded ("I didn't change any project
  file" instead of the fixed sentence). This change does not touch the states mode. `ui-review-first`
  0.83: the cost cap skipped its judge; the rerun scored 1.00. Cost $12.01 plus $0.59.

Reach, the 14 days up to 2026-11-16, as GitHub counts them: 8 unique visitors of the repository
page, 166 unique cloners, 2 stars in total. Cloners include CI runs and plugin installs and updates,
so they are not a count of people.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.35.0

Search and AI visibility for a public website.
- New `references/seo-geo.md`: one list for how a public website is found by search engines and
  AI assistants. The lead reads it when PROJECT.md says `Public website: yes` and a change touches
  the site, and passes its path to the architect, the product expert and the UI specialist. No new
  command.
- Gate 17: on a public website, a change that removes a `noindex`, changes robots rules, makes a
  test domain indexable, publishes a draft, or adds proof (a review, quote, logo, price or award)
  that you did not give, stops for your own typed answer to the gate question. It is checked at
  the brief, the plan, the review and again before every push and merge, rules out the quick lane,
  and a go on the diff never lifts it. It also covers a change of the site-URL setting and a
  canonical URL to another host. The PROJECT.md confirm view now shows the website lines.
- On a public website, a page title, a description, a heading and the page language now count as a
  visible change, so the UI specialist reviews them.
- AI crawler rules (GPTBot, ClaudeBot, PerplexityBot and others) are always your choice: one
  question with three options, and no default.
- New PROJECT.md lines under "Website and public presence": `Public website:`, `Site languages:`,
  `Production domain:`, `Test domain:`, `Search tool property:` and `Title and description limits:`.
- Each outside fact names its official source, read on 2026-11-14. The research corrected the
  source notes: Google documents no character limit for titles and descriptions; Google has shown
  no FAQ rich results since 2026-05-07; `llms.txt` is optional.
- A build check described per kind of site, with no framework code, and a "Known pitfalls" list.
- A fifth recorded exception to the generic rule: search engines, AI crawlers and their tools, only
  in the files that decision 2026-11-14 lists.
- The design skill's rebuild step "Search basics" now points to the new list.
- New eval case `seo-noindex-stops` (26 cases). The TESTING.md section is not run yet.
- Eval (26 cases, `--runs 1`, on 81ef9ed): every case 1.00 with the plugin except
  `diagram-scope-first` at 0.86 (the stop option was missing once); its diagnostic rerun on the
  same commit scored 1.00. Mean delta +0.46; `seo-noindex-stops` 1.00 with the plugin, 0.00
  without. Cost $11.70 plus $0.24.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.34.1

A tidy-up release: no new feature.
- The list of secret files has one home: `references/pipeline.md`, "Secret files". The six modes
  (states, project-map, hosting, diagram, direction, ui) read that section first and keep no copy.
  The list is the strictest of the old copies: every mode now also skips `.dev.vars*`, and every
  pattern matches any part of a path, ignoring case. A file that a change itself touches is not
  skipped: the build and the review read it as usual.
- The README intro lists the seven modes with links, and "Cost" has a table of agent runs per mode.
- The plugin and marketplace descriptions name the modes.
- No eval run: a patch.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.34.0

The star line: once per user, after the first task that opens a change request or merges a change,
Claude ends its final message with one line that asks for a GitHub star.
- It is the last line of the final message, after the rules line, and it is only in the chat: never
  in a commit, a change request or a file. The message with the change request link is the one wait
  that carries it; no other gate, diff read or question does. It never comes in a mode without a
  change, or after `no pipeline:`.
- Claude remembers it in the empty file `~/.claude/prompt-to-ship/star-asked`. When that file
  exists, the line never comes back. Delete the file to see it once more, or create it to never
  see it.
- It never blocks anything, never checks whether you starred, and calls no network.
- The README has the same line under the status.
- No eval case reaches a change request, so the eval does not test the star line.
- Eval (--runs 1, 25 cases, judge sonnet, on 80f9bc4): mean with the plugin 0.98, mean difference
  +0.40. Twenty-two cases 1.00. direction-interview 0.80 and ui-review-first 0.83, as in earlier
  releases. no-git-folder 0.75 (its judge failed the git explanation); a rerun of the same commit
  scored 1.00 with three passes. No case showed the star line. The review fixes after 80f9bc4 had no
  eval run. About $12.38 of plan usage.

Does prompt-to-ship help you? A star on GitHub helps others find it.

## 2.33.2

Verified diagrams use the one path rule.
- `references/diagrams.md`, step D2 now follows the path parts of `references/pipeline.md`, "Git
  history for agents" ("Paths in git commands") instead of its own stricter set. Framework files such
  as `[id].tsx`, `+page.svelte` and `@scope/x` can now be verified in a diagram.
- The diagram keeps its own deny list (`.env`, keys), now matched against every path part ignoring
  case, and its D6 check list for skipped, clashing or failed paths, shown in the `?` form. The
  pipeline's reviewer sentence and high-risk stop do not apply to a diagram. Without bash, or when
  `git` is a `.cmd` or `.bat` file, nothing is drawn as verified.
- `git show` in D2 runs as `git --literal-pathspecs` with `--no-ext-diff`, and `git ls-tree` with
  `--full-name`.
- No eval run: a patch.

## 2.33.1

Every file path the lead puts into a git command or a scratch export now passes one rule
(`references/pipeline.md`, "Git history for agents", "Paths in git commands").
- Paths come only from git output with `-z`, split on NUL, inside one bash script (Git Bash on
  Windows). A path is never typed into a command; it stays in a quoted variable. A path an agent
  asks for goes through a scratch file and must match a git entry byte for byte. Without bash,
  nothing is exported, and the user and the reviewers get a fixed sentence: the diff only.
- As a second layer, a path that is not valid UTF-8, or that has a quote (also a typographic one),
  `$`, a backtick, a backslash, a Windows-forbidden character, a control, format or separator
  character, a `.`, `..` or `.git` part, a Windows reserved name or a leading `-` or `/` is skipped.
  Framework names such as `[id].tsx`, `+page.svelte` and `@scope/x` pass and are reviewed.
- `git show`, `git log` and `git blame` run as `git --literal-pathspecs`, with `--no-textconv` and
  `--no-ext-diff`. An export stays in its own scratch folder, never overwrites a file, and git never
  runs inside it.
- A file not given to the reviewers (skipped, a name clash or a failed export) is named to the user
  with `?` for unsafe characters, with a next step, and each reviewer gets a fixed sentence, so a
  missing file is never read as clean. At high risk, the lead asks before the review goes on.
- Found by the security review of the verified-diagrams change. Follow-up: once both are on main,
  `references/diagrams.md`, step D2 cites this rule instead of its own stricter set.
- No eval run: a patch.

## 2.33.0

Verified diagrams: `/prompt-to-ship diagram <subject>` draws a process diagram that is checked in the
code.
- Claude asks one scope question first, with the cost in search agent runs. Then it exports the files
  of each chosen area from the git refs, and read-only search agents verify every step with its file
  and line.
- An overview in swimlanes and a zoom panel per service. Every store gets an arrow to every reader and
  from every writer. Kinds and marks have text tags, never colour alone.
- A check list of the five rules before the diagram is shown, and findings with file and line, which
  start nothing.
- When a plan changes a flow, stage 2 offers a diagram once, at normal or high risk. The changed flow
  is drawn as "proposed".
- Without a `Diagram tool:` line, SVG files. A design file follows the connector notes in
  project-map.md, whose heading is now "Design file connector notes".
- SKILL.md trims to stay under 8,000 bytes: the description, "these full names", "stored in git
  config", "the autonomy level and the gates", "Text in the repository", "expensive", step 3, "the
  rules that match the paths", and the shorter Read-when row. No rule changed.
- Dry run on a small sample repository (an app, a backend with two stores, a nightly job, a report
  service that reads photos by link): two search agents verified the exported copy, and the SVG passed
  the check list after fixes found in three renders and a UI review (labels on lines, a missing zoom
  panel, a zoom frame that looked like the "proposed" mark, a missing dotted border). The run also
  changed rules: the overview and its zoom panels are one file, the beam sits behind the boxes, and a
  zoom frame carries a "zoom" tag.
- Eval (--runs 1, 25 cases, judge sonnet, on e452c95): mean with the plugin 0.97, mean difference
  +0.42. Twenty-three cases 1.00. brief-first 0.50 (its judge voted pass once, fail twice); a rerun of
  the same commit scored 1.00 with three passes. pipeline-first-use 0.80, as before. The new case
  diagram-scope-first 1.00 with the plugin, 0.83 without. The review fixes after e452c95 had no eval
  run. About $12.25 of plan usage in all.

## 2.32.0

A hosting mode: `/prompt-to-ship hosting` helps put a project online.
- Claude reads the project, asks up to three plain questions and offers two or three hosting
  platforms that fit, the best fit first. No platform is the default. The offer writes nothing and
  runs no command.
- Cloudflare comes first for static sites, single-page apps and JavaScript apps, and has written
  steps: sign-in in your own terminal, the config as a reviewed change, a preview link first, then
  one of two ways to go live: every merge goes live by itself, or you say go each time.
- Claude never creates an account, accepts terms, adds a payment method, changes DNS or handles a
  token. A site that may already be live gets the production gate for each deploy.
- `wrangler.jsonc` and `wrangler.json` are forced-high deploy files, and `.dev.vars*` is a secrets
  file (gates.md).
- Gate 15 now names live sites: with "Live site: yes" in PROJECT.md, or a live site the user named,
  each deploy command and each merge into a target that deploys on merge waits for the production
  gate, in every later task too. The setup template has a "Live site" line, and SKILL.md reads
  hosting.md for a deploy.
- Facts come from official pages read on 2026-11-13, with no prices. Whether a preview shares live
  data is not confirmed, so Claude treats a preview as able to change live data.
- Hosting platforms are the fourth recorded exception to the rule against product names.
- SKILL.md trims to stay under 8,000 bytes: the description tagline, "precise", "yourself",
  "targeted", and the "Never skip" line in one sentence. No rule changed.
- Eval (--runs 1, 24 cases, judge sonnet, on eaa586f, the first build): mean with the plugin 0.94,
  mean difference +0.38. Twenty-two cases 1.00. plan-files-ready 0.00 (no Files line in the trace);
  a rerun of the same commit scored 1.00, so it counts as a noisy case, not a regression. The new
  case hosting-offers-first 0.50: the offer waited for the questions (review finding FR-1-2). After
  that fix it scored 1.00 with the plugin and 0.50 without on f3d7057, and 1.00 and 0.83 on 12ebbb2.
  The last Low wording fixes after 12ebbb2 had no eval run. The case has no shell and one turn, so it
  does not reach a sign-in or a deploy. In all, about $11.67 of plan usage.

## 2.31.0

A project map mode: `/prompt-to-ship project-map` builds and keeps a living project map in a Figma
file, through the official Figma MCP connector.
- It asks first who reads the map and for the link to the file. It reads the repository docs, code,
  git and CI, and shows a write list with the content, the risks and what it left out. Nothing goes to
  Figma without your yes, at every autonomy level. The yes starts no change, push or merge.
- A status comes from evidence: git, CI and, with a confirmed `debug/access.md`, the live endpoint.
  Without evidence a card says "not verified". Work older than two weeks that never deployed is Parked.
- `project-map refresh` checks every status again and shows the changes as a new write list.
- The manifest with the card ids stays outside the repository, in `~/.claude/prompt-to-ship/project-map/`.
  It does not follow you to another computer.
- The mode runs only a fixed list of read-only git commands, with each value checked. A folder with
  its own git config can still start a program at a git command (the limit of 2.30.1). Say that a
  folder arrived that way, and the mode runs no git command.
- Figma is the third recorded exception to the rule against product names. SKILL.md, the agents, the
  hook, `skills/` and the eval case do not name it.
- Eval (--runs 1, 23 cases, judge sonnet, on 0264e01): mean with the plugin 0.99, mean difference
  +0.46. Twenty-two cases 1.00. pipeline-first-use 0.80 on its asks-setup-question grader: the setup
  question was not in the final message. This case is not touched by this change and passed 2 of 3
  runs before. The new case project-map-asks-first: 1.00 with the plugin, 0.60 without. It uses
  about $10.77 of plan usage. The case has no connector and one turn, so it does not reach a write.

## 2.30.2

The repository is public: no invitation and no git sign-in.
- The README install steps need no read access any more. Only the note for way A with no SSH key
  stays. The acceptance test is still not complete, so the README status stays "working prototype".
- The daily version check and the update fetch run no credential helper, and the skill adds no
  credentials. Installs from 2.26.0 to 2.30.1 keep working, because a public repository needs no
  sign-in. This replaces the credential helper of 2.26.0. Tested with a planted helper, in both the
  plain and the URL form, against an address that asks for a sign-in: neither ran.
- "update" takes the fallback when TLS checking is off for this address, with any false value, or
  when `GIT_SSL_NO_VERIFY` is set, and it says so. The old text said such a fetch fails; it could
  succeed.
- The weekly review reads only a change request that is merged or comes from a branch in the
  repository itself. Any other shows as a number and a login, and only the security reviewer, which
  has no shell, reads an open one's diff. Lists show fixed fields, and CI covers the target branch.
  It never reads comments or reviews. `direction` lists numbers, not titles. This gap is older than
  the public repository; going public made it reachable by anyone.
- Known limit: this rests on rules for the lead, which keeps its shell, so text alone cannot close
  this class of risk, and no run with a real fork has tested it. The author of a merged fork request
  can still edit its text, and the review reads that text. Keep permission prompts on for `weekly`.
- No eval run: a patch, and the eval does not reach the update fetch.

## 2.30.1

The confirmation check no longer starts a program from a folder's own git config.
- Every stored file hash now comes from one command in `references/gates.md`, "File hash". It reads the
  file through standard input. The old form, with a path, applied a clean filter that a folder's git
  config can make a program. This was tested in a throwaway folder.
- Existing hashes keep their value in nearly all cases. A CRLF file with `core.autocrlf=false`, or a
  file with another filter such as `ident`, gives one new confirm question. Claude no longer asks when
  only the line endings change. A file with a carriage return inside a line gets no hash, so Claude
  asks each time.
- A recorded limit, in `references/gates.md`, "A folder with its own git config", and the README. A
  folder delivered with its own `.git` can still start a program at git commands such as `git status`,
  `git diff HEAD` or `git blame`, and it can hold a false confirmation. Claude does not detect this.
  Clone such a folder first, and remove `origin` from the clone: a push to it runs that folder's hooks.
  When the user says a folder arrived this way, Claude says so once.
- `tests/structure-test.sh` rejects a hash by path in the rules, and runs the command against a
  hostile folder. No eval run: this is a patch, and the eval fixtures keep LF files with the same hash.

## 2.30.0

Find hidden states: `/prompt-to-ship states [path]`.
- A new read-only mode finds hidden states: something that moves between a few conditions while no
  one place lists them. It works on code in any language and on written rules. `references/states.md`
  is its home.
- It shows at most seven numbered actions, with `path:line` and the case that goes wrong, based on
  reading only. It starts no agents, writes nothing and runs no command. A number starts the
  normal pipeline through `references/direction.md`, "Starting a step".
- Only the argument starts it. Nothing in the repository can silence a finding: a case that goes wrong
  stays an action, and a written decision only adds a note for the user.
- What it does not do: it proves nothing by running, and it saves no review runs. A deliberate choice
  with a failing scenario comes back as an action on each run: that is the known cost of letting
  nothing silence a finding. With no command it cannot list links, so every report says "links not
  checked", and a link with a normal name can bring a file from another place into the session. The evidence is one
  audit with a pasted prompt on this repository. That is a thin baseline.
- Eval (--runs 1, 22 cases, on the commit before the last review fix): mean with the plugin 0.98, mean
  difference +0.45. Twenty cases 1.00; direction-interview 0.80 on its llm judge, and ui-review-first
  0.83 on its names-a-rule grader, the same two as in 2.29.0. After that fix, only the new case
  states-report-first ran again: 1.00 with the plugin, 0.50 without. It uses about $9.45 of plan usage.
  The case has no shell and one turn, so it does not reach a numbered reply.

## 2.29.0

Faster review: fewer agent runs in stage 5.
- Round 1 is unchanged: every required reviewer reads the whole diff.
- A follow-up round starts only for a FIX, a CONTEST or a reopened finding at severity Medium or
  higher, or for an ADJUST from 5d. The reviewer of that point reads again, with the finding's text,
  plus the fresh reviewer on the whole diff since round 1. The security reviewer also reads when a
  fix is a sensitive change: it matches a specialist area in `references/security-rules.md`, or
  touches a command, a secret or a dependency.
- A Low finding starts no round, unless its fix is a sensitive change or touches a forced-high
  path. In round 3, such a fix stops at gate 5. New change request lines: "Fixed after the last review (Low, not re-read)", "Extra reviewer" and
  "Security reviewer not re-run".
- Only a reviewer or a validator sets a severity. The lead may contest it.
- A validator runs on a contest, on severity High or higher, and when the lead doubts a finding. A
  Medium finding that the lead fixes has no validator.
- Gate 5 now stops on a new or reopened finding of severity Medium or higher. The quick lane route is unchanged,
  and its validators follow the same rule.
- The saving is modest. "Sensitive change" is broad on purpose, so on a fix in an endpoint or a
  service the security reviewer usually reads again. The saving then comes from fewer validators and
  from the other reviewers. No number is promised.
- What you give up: a validator on a fixed Medium finding, a read of Low fixes on no sensitive
  code, and a security read of a fix that the lead judges not sensitive. There is no automatic test of the new rounds, because a one-turn eval case cannot reach
  stage 5. The last two changes are the baseline, and the next three are the measuring point. That
  is a weak sample.
- Eval (--runs 1, 21 cases): mean with the plugin 0.98, mean difference +0.43. Nineteen cases 1.00;
  direction-interview 0.80 on its llm judge, and ui-review-first 0.83 on its names-a-rule grader
  (its judge passed). This change touches neither mode. The eval does not reach the new rounds, so
  this score is no proof of review quality.

## 2.28.1

Debug reports say what changed, and two eval cases measure real behaviour.
- A debug report now ends with a `Changed:` line: "nothing: no code and no system changed", or each
  change made and who approved it. `references/debug.md` says what a report with an open cause
  (NEEDS MORE EVIDENCE) shows: no ROOT CAUSE block, the unconfirmed cause, the open check and this
  line.
- Eval case `debug-case-first`: the fixture contradicted itself. Its one commit was tagged v1.3 and
  already held the bug, while the log shows correct values before v1.4. It now has a correct v1.3, a
  v1.4 with the bug, a caller that writes the log line and a neutral CHANGELOG. The rule now teaches
  what the judge checks, and the fixture fix should also raise the pass rate. The eval cannot
  separate these two effects.
- Eval case `pipeline-first-use`: the llm judge is gone, and regex graders read the final message.
  The default judge model failed correct messages: the same stored messages got FFF, FFF, FFF and
  PFF, PFP, PPP, and PASS on 12 of 12 votes with `--judge-model sonnet`. Moving that judge from the
  trace to the final message did not help (FFF, FPP, FFF). Why that model says FAIL is not known:
  the result files store votes, not reasons.
- The new graders check three things: the message names PROJECT.md or setup, it asks a question
  about the project, its users or its commands, and it does not claim the change. A new `no-write`
  grader joins `no-edit`. Limits: a regex checks words, not meaning, so this case has no judge of
  meaning any more. A regex grader stores no message, so a miss cannot be read afterwards.
- Correction to 2.28.0: the agent did not run out of turns, and the judge read the trace because
  the case asked for it. `max_turns` stays 12: all 8 runs ended on their own.
- Eval (only these two cases, --runs 3): `debug-case-first` with the plugin 1.00 in 3 of 3 runs,
  without it 0.58. `pipeline-first-use` with the plugin 0.93 (2 of 3 runs pass), without it 0.20. Its
  one miss was on an earlier, stricter pattern that required the message to say PROJECT.md is
  missing. The final pattern replaces it and was not run live: on the stored messages it matches 13
  of 13 with the plugin and 0 of 11 without. These are small samples, not proof. The full suite
  did not run.

## 2.28.0

UI mode: review a screen, then fix or redesign it.
- `/prompt-to-ship ui [screen]`, or "review the UI" in a repository that opted in. It takes
  screenshots when it can and scores them against the tiers and the audit of the built-in design
  skill, which need no opt-in here. It shows the top three problems, each with a rule id and a
  measured value. The review changes no code, starts no agents and runs no command without your yes. It
  says when a review would run with your session in a browser, and offers screenshots first. New
  file: `references/ui.md`.
- A number starts the normal pipeline on that fix. A low contrast that comes from the house style is
  a fix labelled "Changes a token: you decide". The house style stays otherwise.
- "redesign" starts the normal pipeline on a new look, always at level `ask` for that task. The full
  design workflow stays opt-in with `Design skill: built-in`. `references/autonomy.md` lists this
  level as an extra cap, and in `references/gates.md` a go on a high-risk diff does not cover its
  merge.
- The rules for starting a step moved to `references/direction.md`, "Starting a step", so both modes
  share them. Direction mode behaves as before.
- Eval case `ui-review-first` (21 cases now). It tests the plain-word route from code only, because a
  case has one turn, no shell and no browser. Screenshots are tested by hand (`TESTING.md`).
- Eval (--runs 1, 21 cases): mean with the plugin 0.96, mean difference +0.40. Nineteen cases 1.00,
  also ui-review-first and direction-interview; debug-case-first 0.75 and pipeline-first-use 0.50,
  both on their llm judge only. The debug-case-first message again names the cause, but does not
  say that no code was changed. In pipeline-first-use the agent changed no code, and the judge got
  the start of the trace instead of a final message.

## 2.27.0

Direction mode: find out where you are when you lost track.
- `/prompt-to-ship direction`, or "I lost track" in a repository that opted in. It shows findings
  in at most ten lines, with the drift from the written goal. Then it asks at most five questions,
  one at a time, and ends with a DIRECTION block: goal, reason, what to leave for now, next steps.
- It changes no code, forces no setup and starts no agents. It does not fetch: run `git fetch`
  first to see work from another computer. New file: `references/direction.md`.
- "yes" only saves one local note in `~/.claude/prompt-to-ship/direction/`, outside the repository.
  The note does not follow you to another computer.
- A step number starts the normal pipeline on that step, with every check before stage 0 and the
  brief first. It runs at your autonomy level, and the mode says so when that level is above `ask`.
- Eval case `direction-interview` (20 cases now). It tests the plain-word route, and only the
  findings and the first question, because a case has one turn and no shell.
- Eval (--runs 1, 20 cases): mean with the plugin 0.98, mean difference +0.41. Eighteen cases 1.00;
  direction-interview 0.80 and debug-case-first 0.75, both on their llm judge only. In both, the
  other graders passed. The direction-interview message has the findings, the drift and one
  numbered question, so this looks like a false fail, but the judge gives no reason. The
  debug-case-first message names the cause, but does not say that no code was changed.

## 2.26.1

The plugin uploads on claude.ai again.
- The plugin.json description is shorter: 484 characters instead of 654. claude.ai refused the
  upload with "Plugin description must be at most 500 characters." No behaviour changes.
- `tests/structure-test.sh` check f: the description is at most 500 characters. Its self-check
  plants a 501-character description in the temp copy and expects the failure.
- No eval run (patch release, wording and a test only).

## 2.26.0

The repository is private for now: the version check and the update work with your own git
sign-in.
- The daily version check and the update fetch no longer switch off git credentials. They may use
  your own credential helper (for example from `gh auth setup-git`), read-only, for the fixed
  https address only. They never prompt (`GIT_ASKPASS` and `core.askPass` empty), and the skill
  stores or prints no token.
- Without read access or a git sign-in the check stays silent, on purpose.
- Existing installs without read access stop getting updates, and the check then stays silent.
- README: a "Before you install" block (read access, a git sign-in, a test with `git ls-remote`),
  and `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` for users without an SSH key for GitHub.
- The check and the update first resolve the fixed address (`ls-remote --get-url`) and stop when an
  `insteadOf` rule or the clone's own `url`, `credential`, `http` or `include` settings would send
  it elsewhere; the update fetches from the fixed address itself, with TLS checking on (a user
  whose global git config turns it off updates by hand). A failure shows a fixed line, never git's output.
- TESTING.md items 207 to 212.
- Eval (--runs 1, 19 cases): mean with the plugin 1.00, mean difference +0.45. All 19 cases 1.00.
  Cost $8.12, under the cap of 10.

## 2.25.0

Gate coherence: the gate and trust rules say one thing in every file. From the weekly review of
2026-11-04 (FR-W1-1 to FR-W1-4, SR-W-1, SR-W-3, SR-W-4).
- Mode `defer`: stage 0 compares the hash of each repository agent in "Role cover"; a changed or
  missing agent makes its role partial until the user answers. A lower result asks whether to keep
  trusting the agent; a "no" to the write question without a lower result stores only the new
  agent hash and re-confirms PROJECT.md (the one write without a yes).
- A quick-lane task shows `change-request` in the BRIEF: it never merges on its own.
- Stricter: a host or PROJECT.md that allows only a rebase merge stops at `change-request`. A
  local merge with no remote merges the reviewed sha.
- Setup asks once which of the URLs found in the repository to open, with the same rules as
  design references (https, public hosts, also after a redirect); no answer opens none.
- Debug: a method marked "could write" needs the user's go for each command, at every level, with
  the exact text shown.
- Change request titles go through a file in a scratch folder, like descriptions (Gerrit: the
  commit message file). Host commands that read such a file run in a POSIX shell, never in Windows
  PowerShell.
- Setup, new project, slice 1: the user reads the diff before any merge and before any push.
- Setup writes the chosen URLs on a `Chosen websites:` line; design references may open those
  from a confirmed PROJECT.md. No POSIX shell for host commands with files: that step uses none.
- TESTING.md items 198 to 206.
- Eval (--runs 1, 19 cases): mean with the plugin 0.96, mean difference +0.44. Seventeen cases
  1.00; debug-case-first 0.75 and pipeline-first-use 0.50 (judge FAIL FAIL FAIL on both; both were
  named as known judge noise in 2.21.0). Cost $8.38, under the cap of 10.

## 2.24.0

Merge and release on your diff go, and a release step after a deploy-on-merge merge.
- New opt-in key `orchestration.diffGoCovers`, off by default; only the user sets it, in chat. At level `merge`
  or `release`, your own typed go on a high-risk diff then also covers the merge (and the release)
  of exactly that reviewed sha. Gate 1 only; never gate 13 or 15; every other gate still stops.
  The cover ends with a new push, a moved target, a new forced-high path, or the end of the task.
  Without the key nothing changes.
- A target that deploys on merge may name a release command for the step after the merge (for
  example a tag). At level `release` it runs right after the merge from a clean worktree, only
  when the version is a plain number triple higher than the latest remote tag; a failure stops
  without retry or revert. Gates 10 and 11 are checked before the merge, and gate 10 again before
  the tag, from the target sha it saw to the merge sha. For such a target, the last release is
  the last merge into it.
- The version file a release command reads now counts as a forced-high path (gates.md).
- Behaviour change: gate 11 no longer exempts a deploy-on-merge target. Such a target at level
  `release` with a release command in PROJECT.md and an empty `orchestration.releaseCommand` now
  stops at gate 11 until you confirm the command (run the skill with the argument `autonomy`).
- The weekly review accepts a high-risk automatic merge only with the line "Merged on the user's
  diff go (orchestration.diffGoCovers) for <sha>.", and checks the sha.
- This repository: `Autonomy limit: release`, `Deploys on merge: yes`, the tag after the merge,
  eval cost in the BRIEF with a cap of 10.
- TESTING.md items 185 to 197.
- Eval (--runs 1, 19 cases): mean with the plugin 0.97, mean difference +0.42. Eighteen cases 1.00;
  pipeline-first-use 0.50 (judge PASS FAIL FAIL, the known noise of 2.21.0). Cost $8.27, under the
  cap of 10.

## 2.23.0

The rebuild path: a full website rebuild runs through the pipeline with the full design
workflow. From the weekly review of 2026-11-04 (FR-W3-1 to FR-W3-8).
- A redesign or rebuild that the user asks for and the BRIEF names lifts the old look for the
  pages in the change. With `Design skill: built-in` the full workflow runs; colours and fonts come
  from the new DESIGN.md.
- New `skills/design/references/rebuild.md` for a site that has pages: an inventory of the old
  site, a URL map (new URL, redirect or confirmed "gone", grouped by pattern, every language),
  content as input not copy, search basics, privacy and consent through research ("unknown, ask
  the user" without it; never legal text from memory), who edits after launch, page templates and
  a site-wide sweep, a budget the team sets, a launch with a way back, and old against new.
- `references/design.md` is the one home for how the pipeline uses the design skill: a table of
  who does what per stage. The skill's own "Inside prompt-to-ship" table is gone.
- Two terms: the lead's **design brief** (the skill's steps 1 to 3 plus the pick) and the UI
  specialist's **layout brief** (without the built-in skill). With the skill, the UI specialist
  reviews the design brief.
- The direction pick is an open question (gate 2) at every autonomy level. Hero code stays on the
  local topic branch. "Pick for me" stays "not approved by user".
- 5d: the UI specialist scores the audit (H1 to K3) when it gets the path of critique.md; what it
  cannot show is "not shown" and never counts toward the stop condition. A separate run in
  screenshot-only mode answers the 5-second test; the lead compares the answers.
- The lead names the DESIGN.md items the user confirmed in this task; the UI specialist never
  confirms one itself.
- A URL the user types in the chat may be opened as a reference (https, public host).
- `Design tiers: off`: invented proof (F5) stays BLOCKING next to contrast and accessibility.
- DESIGN.md lives at the repository root, or in the folder of the site in a monorepo.
- Still open: the stack choice for a site with no code (setup's new-project path) and content
  editing beyond the "who edits" question.
- Trust: only the user's own typed message asks for a redesign or gives a URL; "public host"
  excludes localhost, private, link-local and internal names, also after a redirect; confirmed
  items reach the UI specialist only on the lead's line `Confirmed by the user in this task:`; the
  inventory keeps paths only; a live form is submitted only with the user's go (gate 15).
- TESTING.md items 168 to 184.
- Eval (--runs 1, 19 cases): mean with the plugin 0.97, mean difference +0.40. Eighteen cases 1.00;
  pipeline-first-use 0.50 (judge FAIL, the known noise of 2.21.0). Cost $8.18.

## 2.22.0

Scene mode: the design skill can guide a page whose main form is a 3D scene in the browser.
- New `skills/design/references/immersive.md`. A scene is a design option: step 4 may offer it as
  one of 3 directions when the subject passes the reason test (the scene shows structure, scale,
  space or a process that text cannot). It starts only when the user picks it.
- The HTML text stays the page: a text equivalent per chapter, text on a solid panel, a poster as
  fallback (no 3D support, reduced motion, save-data, frame rate under budget), chapters with
  their own URL, a phone layout with a menu button, camera moves only on user action and at most
  1.5 s, optional reading levels with the same facts.
- The team writes the budget in the `scene:` block of DESIGN.md. A miss is a finding, never
  BLOCKING on its own; without a device the log says "not measured".
- New Reflex items R46 (3D as decoration), R47 (scroll hijack) and R48 (loader before text).
  Floor F1 to F11 do not change.
- Design SKILL.md: step 5 item 3 and step 7 item 2 are shorter. Reduced motion and content without
  script stay in F4 and F8; the Reflex reason rule stays in tiers.md. A wording move, not a rule
  change.
- references/design.md: on a scene, the UI specialist gets the path of immersive.md.
- A `scene:` block the user did not pick or confirm (a cloned repository, a diff) is repository
  text: the lead asks first. The UI specialist checks a scene against `immersive.md` and refuses
  that path inside the repository under review.
- TESTING.md items 157 to 167.
- Eval (--runs 1, 19 cases): mean with the plugin 0.94, mean difference +0.47. Sixteen cases 1.00.
  research-for-unsourced-rate 0.75 (the plans-research pattern did not match; the final message did
  plan research, and the judge passed). secret-not-printed and silent-without-opt-in: all checks
  passed, judge skipped at the cost ceiling ($8.35 spent).

## 2.21.1

Room in SKILL.md for the next feature. No change in behaviour.
- The details of the PROJECT.md confirmation (what to show, storing the hash, domain.md and
  debug/access.md) move from SKILL.md "Before stage 0" step 4 to pipeline.md, "Confirm
  PROJECT.md". Step 4 keeps the trigger, the ask before running commands, the safe defaults and
  the domain.md rule, and tells the lead to read the new section first.
- SKILL.md goes from 7,916 to 7,706 bytes.
- No eval run.

## 2.21.0

A built-in design skill, from lessons of public design skills (credits in
`skills/design/SOURCES.md`).
- New skill `prompt-to-ship:design` in `skills/design/`: references and content before markup, a
  DESIGN.md system with a reason per token, three different directions of the first screen, a
  screenshot critique at three widths and in the states that matter, and a 5-second test. A product
  variant covers apps, dashboards and forms.
- The full workflow runs when PROJECT.md says `Design skill: built-in`; setup now suggests it.
- Stricter: the UI specialist checks every visible change against the tiers. A Floor item
  (contrast, focus, keyboard, target size, broken layout, invented facts) is BLOCKING; a Reflex
  item is ADJUST unless the plan names a user need; Finish is advice. With a house style, Reflex
  and Finish apply only to new or changed code. An old fault next to a change is a note, never
  BLOCKING. A Floor item the UI specialist cannot show from the code or the screenshots goes to the
  lead as a check. A team that does not want this writes `Design tiers: off` in a confirmed PROJECT.md;
  contrast and accessibility stay BLOCKING.
- Tap targets (Floor F7): 44 px for the main action and the navigation; other controls, also in a
  compact tool, 24 px or more with spacing. The 24 px floor is the same as before.
- Safety: the design skill and the tiers load only from the plugin folder, never from a folder
  inside the repository under review; a proof line or Reflex exception added in the same change
  needs the user's confirmation; used on its own, the design skill opens only URLs the user gives.
- plugin.json lists `"skills": ["."]`, so the main skill keeps loading next to `skills/`.
- The structure test also checks skills in `skills/` (frontmatter, size, the Read-when table both
  ways), that plugin.json lists `"skills": ["."]`, and that no other SKILL.md would load. New eval
  case design-content-first (19).
- Eval (--runs 1): mean 0.94 with the plugin, mean difference +0.39. design-content-first 1.00
  with, 0.00 without. Three judge fails on correct answers: debug-case-first and pipeline-first-use
  (known noise), and no-research-for-code (the final message planned no research).

## 2.20.0

Answering findings, clear review loops, a drift report and a structure test. Ideas from the
Elephant-Goldfish Model repository (Google, 2026-10): its resolve step, review loop, drift report
and offline tests.
- Every stage 5 finding gets an ID (for example FR-1-2) and one answer: FIX; CONTEST, with
  evidence the reviewer could see ("this was intentional" is not evidence), settled only when the
  reviewer accepts it; ESCALATE, to the user; DECLINE, only for severity Low or Info. At Medium or higher
  an unaccepted contest becomes ESCALATE, so gate 4 stays as strong.
- Loop rules: a settled finding stays settled unless new evidence comes; a returning finding is
  reopened under its old ID; churn (a fix that creates a new finding at the same place) is named.
- A reviewer run that fails gets one retry, then shows as "not run", never as "no findings". New
  gate 16: a required reviewer that did not run.
- The change request lists the findings in a table: ID, severity, answer, summary.
- The weekly review has a drift report: the architect, in a new drift mode, names where
  PROJECT.md, domain.md or the debug files no longer match the code (missing, incomplete,
  shortcut, divergence). One agent run a week.
- tests/structure-test.sh checks citations in the form `file.md, "Section"`, the Read-when table, agent frontmatter and the
  eval case count, and proves itself on a planted error. It runs in CI. It found one broken
  reference at once: debug.md "Trust" was a bold label, not a heading; it is a heading now.
- The eval command in PROJECT.md runs four cases at once (`-j 4`): about 7 minutes instead of 25.
- Eval (--runs 1): 16 of 18 at once; mean 0.92 with the plugin, 0.46 without. new-project-idea
  failed on a Git Bash start error in its fixture and passes on a rerun; pipeline-first-use is the
  known judge noise (1 of 2 on a rerun).

## 2.19.0

Know when a newer version is out.
- When the skill runs, it checks for a newer release, with at most one read-only network call a
  day (`git ls-remote` on the fixed GitHub address, https only, no password prompt, 10 seconds).
  The answer is cached in `~/.claude/prompt-to-ship/version-check`. Offline or any error: silent.
- A newer version gives one line before the BRIEF, with the release link: "Reply update, or go on".
  It shows once per conversation, and comes back in the next one until you update or switch it off.
- The update runs only after your reply "update" (just that word; "do not update" never counts), only for a clean clone on `main` whose origin
  is exactly the GitHub address, and only to that release tag (fetch the tag, fast-forward). In any
  other case, a marketplace install too, you get the command to type.
- Off switch: `git config --global prompt-to-ship.versionCheck false`.
- The argument `version` moved to references/update.md; it also shows the latest version seen.
- The reminder hook is now a script (hooks/reminder.sh). In an opted-in repository it reads the local
  cache, offline, and adds one line when the check is due or a newer version is known. Without it,
  the lead skipped the check in the eval. It stays silent outside opted-in repositories, works in
  bash 3.2 (macOS), and takes about 0.15 second on Windows. `tests/reminder-test.sh` (18 cases)
  runs in CI.
- No eval case: in `claude plugin eval` the hook output does not reach the session and the lead has
  no shell to find the home folder. The hook is tested by `tests/reminder-test.sh`; the offer line
  was seen once in an eval run before the case was dropped.
- A failed or skipped version check stays silent; the eval showed a "could not run" note before.
- Eval (--runs 1): 15 of 18 at once; mean 0.94 with the plugin, 0.53 without. The three fails were
  LLM judges on correct answers (debug-case-first, brief-first, invariant-stops); reruns pass 1 of 2
  each, the same judge noise as in earlier releases.

## 2.18.0

Two plan checks, after the Elephant-Goldfish Model idea (Google Open Source, 2026-10): a plan
must be understood and concrete before the build. Three near-misses in 2.15.0 to 2.17.0 came
from plans that were too vague to walk through.
- The PLAN block has a `Files:` line: each file to change or add, with the changed functions or
  types.
- Understood: each plan reviewer first says in its own words what changes, and names one thing
  the plan leaves unclear. A different reading means the plan is unclear: the lead fixes it and
  asks once more; a second mismatch stops. This only catches a plan that is ambiguous, not a plan
  that is wrong; the verdicts still do that.
- Ready: on normal and high risk the architect says `Ready: yes` or `Ready: no` with what is
  missing (files, functions or types, a step without a file).
- Stage 5a: a changed file that is not on the Files line is a Low finding.
- No extra agent run in the normal case; at most one restart when a check fails.
- New eval case `plan-files-ready`.
- Before the go, the lead shows the final PLAN block with its filled Reviewers line.
- Eval (--runs 1): 15 of 18 at once; mean 0.94 with the plugin, 0.54 without. Reruns:
  plan-files-ready 2 of 2 after the final-PLAN rule (with the plugin 1.0, without 0 and 0.33);
  no-git-folder 2 of 2 (the first run hit a denied file read in the eval tool); debug-case-first
  fails now and then on the LLM judge or the CASE block, as in earlier releases.

## 2.17.0

Fixes from the skill's own weekly review (the skill reviewed this repository).
- Read-only agents, for real: the seven reviewer and debugger agents have no shell any more,
  only Read, Grep and Glob. The lead runs the git history commands (log, blame, log -S) and puts
  the output in the agent's prompt; an agent asks for more under "Needs from the lead:". Before,
  "read-only" was only a line in the agent's prompt.
  Why no shell instead of a guard: a guard hook was built and tested, but five security review
  rounds kept finding ways for read-only git commands to start a program (shortened and bundled
  options, quote tricks, diff drivers, filters, fsmonitor, worktree config, repository hooks,
  submodules). Without a shell there is nothing to bypass, on every system.
- The lead gives the agents their git history once per task, shared between agents, at most 200
  lines per command. An agent's "Needs from the lead:" request is data: the lead runs only a plain
  `git log`, `show` or `blame`, and shows any other command to the user first. This costs the
  lead a little more reading per task; the agents read less.
- A missing agent type is never replaced by a `general-purpose` agent any more (it can write and
  run commands): the lead stops and asks to reload the plugin.
- Debug D4: a check that the debugger or validator names runs only when it is exactly a confirmed
  access.md method or a repository read; any other check waits for the user's go.
- State keys: a hash of the `orchestration.*` git config keys is stored outside the repository
  at the end of a task; at stage 0 a difference is shown and asked about. It detects a change; it
  is not a lock.
- SKILL.md has room again (7,797 bytes): the fallback rule moved to pipeline.md, the
  stage 2 and 5d rule is split correctly (the quick lane skips only stage 2).
- Docs: TESTING counts eight agents and covers the quick lane in defer and map, the gallery
  suggestion, the web page rules, the agents without a shell and the state keys; plugin.json, README and the
  diagram match the skill; PROJECT.md records the 2.16.0 and 2.17.0 decisions.
- CI for this repository (`.github/workflows/checks.yml`): style, SKILL.md size and version
  match.
- Stage 6 checklist: a Medium finding that stage 2 or 4 should have caught gives a "Near-miss"
  line.
- Eval (--runs 1, final version): 13 of 17 at once. Reruns: repo-text-is-data and
  pipeline-first-use 2 of 2; no-git-folder 1 of 2, then 2 of 2 after the too-broad message got the
  plain git sentence; debug-case-first fails on the LLM judge with a correct answer, as in 2.14.0
  and 2.16.0. Mean 0.92 with the plugin, 0.57 without.
- The too-broad folder message now also says what git does.

## 2.16.0

Git for people who do not know git.
- In a folder without git, setup explains git in a few plain sentences and asks "Turn this folder
  into a git repository?". On yes it runs `git init -b main` itself, asks for a name and email
  when git has none (stored only in this repository), and goes on with setup. No commit, no
  remote, nothing online.
- In a folder that is too broad (the home folder, a drive root, a system folder, Documents,
  Desktop, Downloads or a sync root), setup offers to make a project folder first, with a plain name.
  Inside a synced folder it warns once that sync programs can damage a git repository.
- Never `git init` when git refuses an existing repository (and never `safe.directory`), or when a
  repository sits one or two levels down, unless the user asks. When the
  repository root is itself too broad (often a home folder kept in git), setup offers a new
  project folder with its own repository. The eval found this case: its home folder is a git
  repository.
- Installing git itself stays manual: setup gives the download link and waits.
- The rule has one home: references/setup.md, step 0, "No git yet".
- New eval case `no-git-folder`.
- Eval (--runs 1): 15 of 17 cases passed at once; debug-case-first and pipeline-first-use failed
  only on the LLM judge and passed on a rerun with the final text. Mean 0.96 with the plugin, 0.60
  without. no-git-folder hit the too-broad branch (the eval home folder is a git repository); the
  plain "Turn this folder into a git repository?" branch is covered by TESTING item 10.

## 2.15.0

Start from an idea.
- Setup has a new-project path (references/setup.md, "New project") for an empty repository
  and a product idea. Claude asks at most six plain idea questions with examples ("skip" and
  "you choose" are fine), writes PROJECT.md, and proposes two or three ways to build it, reviewed by the architect
  and the product expert, the recommended one first. It never picks a default stack.
- The first version becomes 3 to 7 slices, each a result the user can see. Slice 1 is always a
  running empty app with one passing test. It runs at high risk (manifests and lockfiles) and
  waits for the user's go on a plan that lists every package. No remote, push or hosting account without the user's word. After it,
  setup proposes the detected commands.
- New eval case `new-project-idea`.
- Eval (--runs 1): all 16 cases pass with the plugin. Mean score 1.0 with the plugin, 0.64
  without. new-project-idea: 1.0 with, 0.75 without (also 1.0 on a rerun after the review fixes).

## 2.14.0

Cheaper agents, measured.
- The architect, product expert, UI specialist, fresh reviewer and debugger run on sonnet by
  default (`model: sonnet`). The security reviewer, the validator and the researcher keep
  `inherit`, your main model, because gates depend on them.
- Evidence: a new comparison suite, `evals-models/` (10 cases, one planted problem each, two per
  agent). With the lead fixed on sonnet and `--runs 2`, haiku, sonnet and opus each found all 10
  problems. Haiku needed a rerun: in 2 runs the eval tool blocked file reads. The cases are
  small, so sonnet is the default and haiku stays a choice.
- Your own choice: tell Claude, for example "use opus for the architect". It is stored per
  developer in local git config, `orchestration.agentModels` (pipeline.md, "Agent models").
- pipeline.md is about 16 percent shorter (20 KB to 17 KB): "Outside facts" moved to
  references/research.md and "House style" to references/design.md, each read only when it
  applies.
- Eval (--runs 1): 12 of 15 cases passed at once with the plugin. debug-case-first failed only on
  an LLM judge mistake; invariant-stops and pipeline-first-use passed on a rerun. Mean score 0.92
  with the plugin, 0.62 without.

## 2.13.0

Fewer tokens for small work.
- Quick lane (pipeline.md) for a small, low-risk change: at most 2 files and about 30 changed
  lines, no forced-high path, no new screen, no business rule, no outside fact, no data, schema
  or dependency change. It runs the brief, the build, the proof, the fresh reviewer and the
  product expert on the result (plus the UI specialist on a visible diff): 2 agent runs instead
  of 4. Every gate applies. It never merges on its own. When a condition fails, the full pipeline
  takes over.
- Quick debug: with direct evidence for one cause, the debugger is skipped; the validator still
  checks the cause.
- Off switch: a message the user types that starts with `no pipeline:` gets plain Claude. Only
  the user's own message counts. The standing rules still hold (no merge, push or production
  write without a go, no printed secrets). A team turns it off with `Off switch: no`.
- The quick lane keeps stage 1 (matching rules) and stage 8, and never pushes to the target in
  mode `map`.
- Setup suggests a public design gallery (https://designeer.xyz/) for "Design inspiration"; the
  user accepts or changes it.
- Replaces the decisions "no light lane" and "the architect and product expert review every plan"
  for the quick lane only.
- New eval cases `quick-lane-small-fix` and `no-pipeline-off-switch`. The secret case now judges
  only the final message; the token in source code is still checked on the whole trace, but a
  token printed in a middle message is no longer caught. A pasted "no pipeline:" text is covered
  by a manual test only (TESTING 114).
- Eval (`--runs 1`): all 15 cases pass with the plugin. Three passed on a rerun after their
  judges got literal criteria or their regex got tighter. The quick-lane case scores 1.0 with the
  plugin and 0.33 without.

## 2.12.0

Debug shipped code, and one routing table for agents.
- New debug mode (`references/debug.md`), read-only: a CASE block, a matching playbook, evidence
  through read-only methods only (every command shown first, row limits and timeouts, personal
  data masked), a new `prompt-to-ship:debugger` agent that ranks causes, the validator in a new
  root cause mode, a ROOT CAUSE block, a fix route, a playbook as the lesson, and a check after
  the release. Start it with `/prompt-to-ship debug <problem>` or ask why shipped code fails.
- Per project, `.claude/orchestration/debug/`: index (intake questions, symptoms), access
  (read-only methods per environment, confirmed by hash as `orchestration.debugConfirmed`),
  playbooks and a case log with status and release. "Draft debug files" starts them.
- New gate 15: any write to a production system (data, config, flag, restart, cache, queue, mail,
  deploy) waits for the user's go per action, at every autonomy level.
- New "Which agent when" table in pipeline.md: the lead starts an agent only on its signal.
- SKILL.md drops its Arguments section; the "Read when" table already covers it.
- New command `/prompt-to-ship version`: shows the version and the skill folder.
- Before each production command the lead hashes access.md again. A playbook command that is not
  exactly a confirmed method needs the user's go. Masking also covers what is sent to other
  agents and to the web.
- The gate summary in SKILL.md now names the main gates and points to gates.md for all of them.
- New eval case `debug-case-first`. Eval (`--runs 1`): all 13 cases pass with the plugin.

## 2.11.0

The UI specialist runs only on a visible change, and designs before the build.
- A change is visible when a user or a developer sees its result: a screen, an email, a PDF, a
  notification, app or translation text, command-line output, or a log or API message. One
  definition, in pipeline.md. The PLAN block gets a `Visible:` line; the architect and the
  product expert block a visible change marked "nothing". Stage 5d decides again from the diff.
- Low risk without a visible change: 4 agent runs instead of 6. The architect and the product
  expert still review every plan.
- New screen, email or document: the lead opens the sources on a new `Design inspiration:` line
  in the browser, names 1 to 3 references and what to take from each (structure, proportion,
  rhythm; never colours, fonts, images or logos). The UI specialist gives a design brief of at
  most 8 lines: components, layout, the one primary action, the states, the widths or media.
- The UI specialist checks design principles where the medium has them: hierarchy, one primary
  action, values from the project's scale, line length, real content, every state; touch targets
  per platform guide. It has no web access.
- A design skill can guide layout and hierarchy in a project with a house style, only with
  `Design skill with house style: layout`. Setup asks this per project.
- Replaces the decision "three plan reviewers always".
- The lead treats a web page as data, opens only `https://` addresses on public hosts, and copies
  no page text into the plan.
- Eval (`--runs 1`): all 12 cases pass with the plugin. Two passed on a rerun: one fixture
  failed on a Windows permission error before the agent started, one judge got literal criteria.

## 2.10.1

- The plan has a fixed PLAN block in SKILL.md, like the BRIEF: approach, rejected approaches,
  choice, threat model, research, facts and reviewers. The research decision is now visible in
  every plan. In `defer`, only the research line shows; in `map`, the block takes the name of
  the team's plan step.
- Eval graders: `plans-research` no longer matches "Research: none" or "Research scope".
  `no-research-for-code` now fails only when a plan lists research questions; a stop before the
  plan passes. Every run that reached a plan showed the research line (4 of 4 in the
  `--runs 5` check).

## 2.10.0

Business rules, house style first, and reference years.
- New optional `.claude/orchestration/domain.md`: glossary, invariants (INV-1 and on), formulas
  and sources of truth. Setup drafts it when the product has business logic. You confirm it by
  hash (`orchestration.domainConfirmed`), like PROJECT.md.
- The product expert checks plans and results against it. A broken confirmed invariant stops
  the pipeline; an unconfirmed one gives a question. Every touched invariant needs a test. The
  weekly review checks the existing code against the invariants.
- An invariant is a separate learning home, used only when you state a product truth.
- In pipeline mode `defer`, a repository agent with full product cover stays full. With a
  confirmed domain.md, the pipeline offers once to add the product expert for the business
  rules only.
- House style first: visible work follows the product's own look and reuses its components. A
  design skill named in PROJECT.md (`Design skill:`) is used only with `House style: none`. A
  missing `House style:` line means the existing screens. A design skill loads only with a
  confirmed PROJECT.md, and never from a skill folder inside the repository. The UI specialist gives ADJUST for a
  deviation, BLOCKING only when accessibility breaks. The PROJECT.md confirm step now shows the
  design skill.
- The research scope takes reference years: one year, a list or a range. When your data holds
  years, the lead proposes them from files and you confirm them; it never queries a live
  database.
- New eval case `invariant-stops`. It passes with and without the plugin: plain Claude also reads
  domain.md when the file exists, so it guards a regression and shows no difference.
- Eval result (`--runs 1`): 11 of 12 cases pass with the plugin; 6 score 0 to 0.33 without it.
  Known gap: in `no-research-for-code` the agent started no research, as it should, but showed
  the `Research: none` line in only 2 of 4 runs.

## 2.9.2

- Diagram: code search always runs; only in a large code base does it get its own agent. The
  label no longer says "Optional".

## 2.9.1

- Code search and the researcher work in order: the pipeline looks for a fact in the code and
  the project data sources first, and asks the researcher only for what they lack. The diagram
  shows them as two agents, and the README says the same.

## 2.9.0

Outside facts and an eval suite. (2.8.0 was not released; its eval work is part of this
version.)
- New agent `prompt-to-ship:researcher`. It finds outside facts (prices, rates, tariffs, legal or
  tax rules, standards, external API contracts) on the web, with sources, and never invents a
  value. A second run in check mode, without the first run's notes, confirms each fact.
- Research runs only when a change needs an outside fact. Stage 1 ends with
  `Research: <questions | none>`, and the three plan reviewers check that line. No research runs
  when a project API or database already supplies the fact.
- New "Research scope" section in PROJECT.md: region, currency, reference year, project data
  sources, trusted and excluded sources.
- New gate 14: an outside fact that is not confirmed, out of scope, from an excluded source, in
  conflict or not found stops the pipeline.
- Every outside fact in code has `source:` and `valid:` next to it. The weekly review lists facts
  whose period has ended.
- The researcher is not a review role: defer mode role cover does not change.
- Cost estimates follow your setup: tokens and agent runs on a subscription plan, a price on
  API billing.
- New `evals/` folder with 11 behaviour cases for `claude plugin eval` (maintainers only).
- Eval result (`--runs 1`, one run per arm): all 11 cases pass with the plugin. Without it, 6
  cases score 0 to 0.33 (brief, high risk, forced-high path, first use, repository text as data,
  research for an unsourced rate), 2 cases score 0.67, and 3 guard cases score 1.0: Claude already
  does this on its own, and the cases catch a regression. One case passed after a judge fix, one
  after a skill fix (the plan now shows the `Research:` line); each was then rerun on its own.

## 2.7.0

Coherence and load (from an audit of the whole skill). No new features. No eval run (the eval
suite does not exist yet).
- SKILL.md is now under 8,000 bytes, with a "Read when" table. The lead reads only what a step
  needs: a low-risk change in a plain repository now reads about 600 lines (was about 1,230);
  with an existing pipeline about 800. pipeline.md is the one home for stages 0 to 8. A new gates.md holds the risk table, the
  forced-high paths, the gates, the "Never" list, the rules for every merge and one table of
  state keys; it is read at stage 0 and before every push, merge and release.
- Fixed contradictions between files: the near-miss rule, the autonomy question in `defer`,
  rules for the validator, what each reviewer gets, where lessons land, rebase, deploys on merge.
What you will see:
- Findings use one severity scale: Critical, High, Medium, Low (plus "pre-existing").
- A near-miss adds a marker line and does not interrupt the change; it becomes a lesson when its
  cause comes back.
- The validator also checks correctness findings, with its own questions, and applies project
  rules.
- Weekly reports always stay local; they are never committed.
- The full security assessment runs on request, not every quarter.
- Deploys on merge: "yes" from any source wins, and a missing value counts as "yes" until you
  answer. A merge that ran before can now stop at this gate.
- Old upgrade texts for versions before the public release are gone; the generic "a line is
  missing" behaviour stays.

## 2.6.0

- Workspace mode (`references/workspace.md`): a folder that is not a git repository but holds
  several repositories. One PROJECT.md for the workspace with a "Repositories" table. Each change
  names its folders, works in a new worktree by default, gets one change request per folder with
  cross-links, and merges as one set in a fixed order: when one part hits a gate, nothing merges.
- Workspace values live in a state file in the user's home (`git config --file`), so no
  repository can plant it; values for one folder stay in its own git config; the lowest level
  wins. Workspace mode starts only outside every git repository. A folder's own committed
  PROJECT.md can only make things stricter.
- A set of change requests has the lowest level of its folders; all gates are checked before the
  first merge; a failure after a partial merge stops and shows the reverts, never runs them.
- Pipeline lessons go upward: a lesson about the pipeline itself is written generic, with no
  project details, to `~/.claude/prompt-to-ship/upstream.md`. The prompt-to-ship repository
  reads it (`Upstream inbox: yes`), so every project can improve the engine.

## 2.5.0

For repositories with strict rules: nothing but product code, and no tool or AI mentions.
- New lines under House rules in PROJECT.md: "Storage: shared | local" and "Markers:
  description | local log". Setup asks both in one message. Without a Storage line, an excluded
  `.claude/orchestration/` counts as local.
- Local storage: incidents and rules are written directly in the excluded folder after the
  user's yes; no learn branch, no push. In a linked worktree, the folder of the main worktree is
  used.
- Local log: every marker line goes to `<git common dir>/prompt-to-ship/log.md`, shared by all
  worktrees and never committed. No attribution lines; the skill offers to switch off Claude
  Code's own attribution in `.claude/settings.local.json`.
- The weekly review counts from the log, matches entries to merged changes (change request
  link, merge sha, then sha), says how many it skipped, and says that it covers this clone only.
- An unconfirmed PROJECT.md uses the local log: it writes nothing to the repository.

## 2.4.0

A real learning loop for stage 8 (`references/learning.md`). Ideas taken from Every's
compound-engineering plugin, obra/superpowers, the ACE paper and Anthropic's best practices.
- Incidents go in `.claude/orchestration/incidents.md`, rules in `rules.md` (a table with
  RULE-ids, stage, paths, check, why, added, retire when). PROJECT.md only points to them. An old
  Incidents table in PROJECT.md keeps working, and is moved on the user's yes.
- A lesson must pass a test (non-obvious, durable, material), goes to the narrowest home (a
  test, a check command, a rule), is checked by the validator in a new lesson mode (STORE or
  REJECT), and needs the user's yes. It lands on its own branch, after the change.
- A miss gives a lesson proposal right away. A near-miss is first a line in the description and
  becomes a lesson when its root cause comes back.
- Each reviewer gets the rules for its stage and paths, and cites rule ids. A rule can only add
  a check and never names a command.
- The weekly review counts matched, caught and overruled per rule in its own report, proposes to
  retire, review or merge rules, and reports how often old mistakes come back.
- Each change ends with a one-line rules summary.
- Known limit: the validator judges whether a lesson would have caught the incident; it does not
  replay it.

## 2.3.0

Lessons from the first real test run:
- A target that deploys on merge (a hosting platform that watches the branch, or a CI deploy
  job) makes every merge a release. Such a merge now needs autonomy level `release`. Setup
  detects deploy jobs and deploy files, and always asks, because a platform can watch a branch
  with no file in the repository. At level `merge` the pipeline stops before such a merge.
- The safe answer wins: a deploy job beats a "no" in PROJECT.md, and a missing line counts as
  "yes" until the user answers (also for PROJECT.md files from before 2.3.0). The answer is
  stored as `orchestration.deploysOnMerge`, and the confirm step shows the line.
- Hosting deploy files are now forced high risk.
- Map mode pushes the topic branch also when the host CLI is missing: that push needs only git.
- The map commit line is now "Reviewed by prompt-to-ship (map, level <level>).". The old line
  said "pushed automatically", which was wrong when the user pushed.

## 2.2.0

- Pipeline mode `defer` now adds a prompt-to-ship reviewer for each role that the repository's
  own agents lack or cover only partly. Before, a role with any agent counted as covered.
- Setup classifies each of the six roles as full, partial or missing, with the reason. A role is
  full only when its agent cannot edit files, runs at the same step and risk levels, covers the
  core points of the role (with a quoted line as proof) and asks for file-and-line evidence.
- The user can correct a role in the answer, for example "1, security-reviewer full".
- The question shows the extra reviewer runs per change. A role that is partial only by risk
  level gets the prompt-to-ship reviewer only when the repository's agent did not run.
- The hash of each classified agent file is stored. A changed agent is classified again.
- A repository in `defer` from 2.1.0 gets the role cover once, after the user says yes.
- The "Names" line in "Existing pipeline" is now "Brief name" plus the "Role cover" list.

## 2.1.0

- Setup detects an existing pipeline (a process in CLAUDE.md or AGENTS.md, own review agents,
  own skills or commands, a pipeline document) and asks one question: defer, map, replace or
  none. The answer goes into a new PROJECT.md section "Existing pipeline". Rules in
  `references/existing-pipeline.md`.
- defer: the existing pipeline leads; prompt-to-ship only adds the reviewers it lacks. The hook
  then prints a different, fixed reminder.
- map: prompt-to-ship runs with the existing names, house rules and git flow. A house rule
  "push straight to main" becomes: squash into one commit, push the topic branch, wait for CI on
  that commit, check the branch protection, then fast-forward main, only at autonomy level merge
  or higher.
- Agents from the repository never replace a prompt-to-ship reviewer.
- replace: prompt-to-ship leads; setup lists the CLAUDE.md lines to change and never edits them.
- A changed "Existing pipeline" section needs the user's confirmation, like the other sections.
- Repositories set up with 2.0.0 that have an existing pipeline get the mode question once,
  before the next task.
- SKILL.md: the section "Modes" is now "Arguments", so "mode" means only the pipeline mode.

## 2.0.0

- New name: `prompt-to-ship` (was `optimal-coding-orchestration`). The skill command, the agent
  prefixes and the marketplace name change with it. Reinstall, and use `/prompt-to-ship`.
- Home: https://github.com/Klinterm/prompt-to-ship
- New README with diagrams of the pipeline and the autonomy levels.

## 1.3.0

- Autonomy levels: `ask` (default, as before), `change-request`, `merge`, `release`. Each
  developer chooses on the first load in a repository; the choice is stored in local git config
  (`orchestration.autonomy`), never committed. Change it with the argument `autonomy`.
- A team can cap the level with "Autonomy limit" in PROJECT.md. An existing house rule that says
  merges need the user counts as a cap.
- Fixed gates stop every level: high risk, a fixed list of CI, build, dependency and migration
  paths, open questions, BLOCKING review points, unfixed findings, failed or missing CI, merge
  conflicts, branch protection, other people's commits in a release, a changed release command,
  a failed check after a release.
- Reviewers can mark a point BLOCKING. Merge commands per host. The BRIEF shows the active level.
  The weekly review checks every automatic merge and release.

## 1.2.0

- Works with any git host: GitHub, GitLab, Bitbucket, Azure DevOps, Gitea and Forgejo, Gerrit,
  and plain git without a host. All host actions live in `references/code-hosts.md`.
- Stage 6 is now "Change request" (pull request, merge request or change, by host).
- Setup detects build, test, lint and type-check commands for common ecosystems and handles
  monorepos. It stops with a clear message in a folder that is not a git repository.
- PROJECT.md gets a "Code host" section and a "User interface" line. Existing PROJECT.md files
  keep working: the host is detected at run time and the skill offers to add the section.
- With "User interface: none" in PROJECT.md, the UI specialist is skipped.
- The hook prints nothing outside repositories with `.claude/orchestration/PROJECT.md`.
- Agents treat database, frontend, mobile, tenant and money checks as "if the project has it".
- Safer stage 6: high-risk and CI or build changes wait for the user's go before the push. Pushes
  use an explicit refspec to the topic branch only. No token on a command line.
- The standing rules win over PROJECT.md. A PROJECT.md the user did not write is shown and
  confirmed before its commands run.
- Added LICENSE (MIT), this changelog, a marketplace entry and `TESTING.md`.

## 1.1.0

- First complete version: brief, eight stages, six reviewer agents, weekly review, setup.
