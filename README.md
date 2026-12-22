# prompt-to-ship

A pipeline for coding with Claude Code. A pipeline is a fixed series of steps that every change
goes through. You ask for a change in plain words. Claude turns it into a precise task and makes
a plan. Reviewer agents check the plan. An agent is a separate Claude instance with one
task and no access to your chat. Claude then builds the change and proves that it works. Other
agents review the result. At the end, Claude opens a pull request or merge request: a request to
add the change to the main code. You decide what gets merged and released.

**For whom:** developers who use Claude Code and want changes that are planned, tested and
reviewed before they reach the main code.

**Status:** a working prototype. The acceptance test in [TESTING.md](TESTING.md) is not complete
yet. The current version and its changes are in [CHANGELOG.md](CHANGELOG.md).

Does prompt-to-ship help you? A star on GitHub helps others find it:
[Klinterm/prompt-to-ship](https://github.com/Klinterm/prompt-to-ship).

[![Star prompt-to-ship on GitHub](https://img.shields.io/github/stars/Klinterm/prompt-to-ship?style=flat)](https://github.com/Klinterm/prompt-to-ship/stargazers)

It works in any git repository and in any programming language. See [Code hosts](#code-hosts)
for GitHub, GitLab and others.

Besides changes, it has modes for one job each:

- [`debug`](#debug-shipped-code): find the cause of a problem in shipped code
- [`direction`](#find-your-direction): see where you are and choose the next goal
- [`ui`](#improve-a-screen): review a screen and fix its top problems
- [`states`](#find-hidden-states): find hidden states in code and written rules
- [`project-map`](#make-a-project-map): keep a living map of the project
- [`hosting`](#put-your-project-online): put your project online
- [`diagram`](#draw-a-verified-diagram): draw a diagram verified in the code

## How it works

<p align="center">
  <img src="docs/pipeline.svg" width="760" alt="The pipeline. You ask for a change. A hook reminds Claude of every step. Step 0: brief, waits on high risk or an open question. Step 1: understand. Code search always looks in the code and your data first, with its own agent in a large code base. The researcher looks on the web only for outside facts that are not there. Step 2: plan, checked by the architect, the product expert, and the UI specialist when the change is visible. The plan with the verdicts waits for your go on normal and high risk. Steps 3 and 4: build and prove. Step 5: review by a fresh reviewer, a security reviewer on normal and high risk, one validator per contested or High severity finding, and the product reviewer, plus the UI reviewer on a visible change. Step 6: pull or merge request, you decide about the merge. Step 7: merge and measure, your word each time. Step 8: learn.">
</p>

The diagram shows the default level, `ask`. At a higher level, some red "waits for you" boxes
go away. See [Autonomy](#autonomy).

## The steps

0. **Brief.** Claude reads the code and the documents first. Then it writes your request as a
   task of at most ten lines. The task gives the goal, the reason, the limits and the risk. It
   also says how to prove that the work is done. On high risk or an open question, Claude stops
   and asks you.
1. **Understand.** Claude reads the code that takes part, and the git history that explains it.
   Two agents can help, in this order. The **code search** agent looks in the code and in your
   own data sources; in a large code base it does the wide search. When the change needs a fact
   that is not there, such as a price, a tax rate or a legal rule, the **researcher** looks it
   up on the web. See [Outside facts](#outside-facts).
2. **Plan.** Claude chooses an approach and names its risks, in a fixed PLAN block. The plan names
   each file it changes. Reviewer agents check the plan at the same time. Each one first says in
   its own words what the plan does, so an unclear plan shows up before the build. Then it gives
   a verdict: approve, or adjust with reasons. On normal and high risk the architect also says
   whether the plan is ready to build.
   - The **architect** checks the structure, the data and whether the change can be undone.
   - The **UI specialist** checks what users will see and read. It runs only when the change is
     visible: a screen, an email, a document, a message or command-line output. For a new screen
     it first gives a short layout brief, or reviews the design brief of the built-in design skill.
   - The **product expert** checks whether the change fits the product, its users and its
     business rules.

   Sometimes only a working result can settle the choice, for example two layouts where it
   depends on how each one feels in use. When you say you cannot choose, Claude can offer to
   build two or three **candidates** at the same time, each by its own agent in a separate
   working copy next to your project. You get an estimate first, and nothing starts without
   your yes. Candidates are never merged or reviewed, and Claude checks afterwards that none was
   pushed. You try them, pick one, and the
   rest is removed. The pick then goes through the normal steps.
3. **Build.** Claude works on its own branch. A branch is a separate copy of the code where work
   happens before it joins the main code. Claude writes a failing test first when it can.
   You change your mind halfway? Say what is different. What you do not mention stays as it was. Claude
   updates the brief and the plan, and proves every "done when" point again.
   When Claude sees another problem, such as a second bug, it does not fix it now. It lists it for you
   at the end. It tells you about a security or data-loss bug at once. Signs of a hack or a leaked secret
   still stop the work at once.
4. **Prove.** Claude runs the build and the tests and shows the real output. A claim without
   output does not count.
5. **Review.** More checks, each by an agent that did not write the code:
   - The **fresh reviewer** sees only the change and the brief, and looks for bugs.
   - The **security reviewer** looks for real vulnerabilities, with evidence. It runs on normal
     and high risk.
   - A **validator** tries to disprove a finding of severity High or higher, and any finding that
     Claude contests or doubts. False alarms drop out this way.
   - The **product expert**, and on a visible change the **UI specialist**, check the result
     against the plan.

   Claude checks each finding itself before it answers it. Every finding gets an ID and one answer. FIX: fixed. CONTEST: not fixed, with evidence, and
   the reviewer must accept that. ESCALATE: you decide. DECLINE: only for severity Low, with a
   reason. A required reviewer that fails twice shows as "not run" and stops the work; a missing review
   never counts as "no findings".

   A follow-up round starts only for a FIX, a CONTEST or a reopened finding at severity Medium or
   higher, or for an ADJUST from the product expert or the UI specialist. Then the reviewer of that
   point reads again, plus the fresh reviewer as a final check of all fixes. Each of them marks
   every earlier FIX or CONTEST with a verdict (FIXED, NOT FIXED, CONTEST ACCEPTED or CONTEST
   REJECTED). At severity Medium or higher, only that verdict settles a finding. The security reviewer
   also reads when a fix touches sensitive code, for example a permission check, a query or HTML
   output. A Low finding starts no round, unless its fix touches sensitive code or a forced-high
   path. When no reviewer read a fix, the pull request says so: "Fixed after the
   last review (Low, not re-read)". After three rounds with a new or reopened finding of severity
   Medium or higher, Claude stops and asks you to rethink the approach. In the pull request it looks like this:

   | ID | Severity | Answer | Reviewer verdict | Summary |
   |---|---|---|---|---|
   | FR-1-1 | Medium | FIX | FIXED (FR, round 2) | an empty list returned None instead of 0 |
   | SR-1-1 | Low | DECLINE | - | the debug log is off in production builds |

   A `-` means that no verdict applies, for example a DECLINE.
6. **Pull or merge request.** The description always has three parts: what was tested, the risk,
   and how to revert the change.
7. **Merge and measure.** After the release, Claude checks that the goal from the brief is met.
8. **Learn.** When a mistake gets through, or a late review catches what an earlier step should
   have caught, Claude logs it. If the lesson is worth keeping, Claude puts it in the narrowest
   place: a test, a check command, or a rule for one step. You confirm each one. The weekly
   review shows which rules still catch problems and proposes to retire the rest. See
   [How it learns](#how-it-learns).

Each reviewer agent gets only the brief, the plan and the files. It never sees the chat. This
keeps its view fresh.

Once a week, the `weekly` command reviews the pull or merge requests of the last 7 days. It
also checks whether your project file and business rules still match the code, and lists each
place where they drift apart. It only reads and changes nothing.

The weekly review also notes the model it runs on. When the model changed since the last review,
and your project file has a "Model limits" section, it proposes to rerun two lists: the
workarounds your code has only because a model fell short (a pass means the workaround can go),
and the tasks the model could not do yet (a pass means it now can). It gives an estimate and runs
nothing without your yes. Setup writes that section only when your code calls a language model.

## Outside facts

Some changes compute with facts that the code cannot prove: a price, a tax rate, a tariff, a
legal rule, a standard or the contract of an external API. A wrong region or a wrong year gives
a wrong result without an error. prompt-to-ship handles these facts as follows:

1. **Only when needed.** In step 1, Claude decides if the change needs an outside fact. The plan
   always shows a research line: "none", or the questions. Normal code work never starts
   research. The plan reviewers check this line.
2. **Your own data first.** When one of your APIs or databases already supplies the fact, the
   change reads it there, and no research runs.
3. **A fixed scope.** The project file sets the region, the currency and the reference years:
   one year, a list or a range. When your data holds costs per year, Claude proposes the years
   from your files and you confirm them. A value for another region or year is never used.
4. **Sources, not guesses.** The researcher searches official sources first. It gives each fact
   with its value, region, period, source and confidence. "Not found" is a valid answer: Claude
   then stops and asks you.
5. **A second check.** A second researcher, without the first one's notes, opens each source
   again. Only confirmed facts go into the code. A conflict between sources goes to you.
6. **Traceable in the code.** Each fact gets `source:` and `valid:` next to it. The weekly
   review lists facts whose period has ended, for example after a new year starts.

Set the scope in `.claude/orchestration/PROJECT.md`, section "Research scope". Write
"Research scope: none" when your product does not compute with outside facts.

## Debug shipped code

Sometimes you do not want to build something, but to find out why shipped code fails. Ask in
plain words ("why do some invoices show the wrong total since yesterday?"), or type
`/prompt-to-ship debug <problem>`. Claude then works read-only:

1. **Case.** It writes the problem as a CASE: symptom, what should happen, where, since when,
   evidence. It asks what is missing.
2. **Playbook.** It looks for a known failure mode in your project's debug files.
3. **Evidence.** It reads logs, data and the git history around the release, only in the
   read-only ways that your debug files allow. It shows every command first, and it masks
   personal data.
4. **Causes.** A separate **debugger** agent ranks the possible causes, each with the check that
   proves or rules it out.
5. **Root cause.** A validator tries to disprove the cause. Only a cause that survives reaches you.
6. **Fix.** A code fix goes through the normal pipeline. Any write on a production system, such as
   a data fix, a config change or a restart, waits for your go per action.
7. **Learn.** The case becomes a playbook, so the next case with the same symptom goes faster.
   After the release, Claude checks again that the symptom is gone.

Your debug files live in `.claude/orchestration/debug/`: intake questions, how to read each
environment read-only, one playbook per known failure mode, and a case log. Ask "draft debug
files" to start them. You confirm the access file before any command from it runs.

## Find your direction

Sometimes you lose track of what you were doing. Type `/prompt-to-ship direction`, or say "I lost
track" in a repository that opted in. Claude changes no code and starts no agents:

1. **Findings.** It shows where you are in at most ten lines: the written goal, your recent work,
   your open work, and where the recent work moved away from the goal. It does not fetch: run
   `git fetch` first to see work from another computer.
2. **Interview.** It asks at most five questions, one at a time, with numbered options.
3. **Direction.** It shows a block like this one, in your language:

```
DIRECTION
Goal:          Users find any old note within ten seconds.
Why:           You keep losing notes, and that is why you started this tool.
Based on:      The written goal, and three releases that only added colour themes.
Leave for now: A fourth colour theme.
Next:
1. Add a search command.
   Done when: a search for one word lists the right notes.
2. Add a test with 1,000 notes.
   Done when: the test passes in under one second.
```

Reply `yes` to save the block as a local note. That only saves. The note is in
`~/.claude/prompt-to-ship/direction/`, outside your repository, so it does not follow you to another
computer.

Reply a step number to start that step in the normal pipeline, with the brief first. It runs at
your autonomy level. At level `change-request` or higher it can go on without another question, and
Claude says so first. To wait at each stop, reply the number and "do this one manually".

## Improve a screen

Type `/prompt-to-ship ui <screen>`, or say "review the UI" in a repository that opted in. Give a URL
or screenshots, or say yes to a command that Claude shows you. Claude scores the screen against the
rules of the built-in design skill. You do not need to turn that skill on. The review changes no
code, starts no agents and runs no command without your yes. You get the top problems as numbered fixes,
each with a measured value:

```
Screen: http://localhost:3000 at 375, 768 and 1440. I changed nothing.
Score: 9 of 14; 5-second test not run; K3 not shown. Floor failures: 2.
1. Header, menu link, F7: target 18 px, needs 44 px. Fix: padding to reach 44 px.
2. Body, grey text, F1: contrast 3.1, needs 4.5. Fix: darken the token. Changes a token: you decide.
3. Hero, two filled buttons, H2: 2 primary actions, needs 1. Fix: make the second a secondary button.
Needs a redesign: the type needs a second font for the headings.

Reply 1, 2 or 3 to apply that fix, for example 1 and 3 together.
Reply redesign to redesign this screen.
```

The score only ranks: it is not a pass or a fail. Without screenshots, the first line says that the
review comes from code only, and "not shown" does not mean fine.

Before Claude opens any address other than localhost, or goes on behind a sign-in, it says that the
review runs with your session in that browser, and it offers screenshots first.

- **A number** starts the normal pipeline on that fix, with the brief first. Your house style stays.
  It runs at your autonomy level: at level `change-request` or higher it can go on without another
  question, and Claude says so first.
- **`redesign`** starts the normal pipeline on a new look for that screen. It always waits for your
  go on the plan and on the merge. With `Design skill: built-in` it runs the full design workflow,
  with directions for you to pick from.

## Find hidden states

Some things move between a few conditions, such as an order that goes from paid to shipped, and
nobody wrote those conditions down. Each place then decides for itself, and sooner or later two
places disagree. Type `/prompt-to-ship states [path]` to find these places, in code in any language
and in written rules.
The review changes no code, starts no agents and runs no command. You get numbered
actions, each with the lines and the case that goes wrong:

```
States: src. I changed no project file and ran no project code.
Found: 3 hidden states: 1 leave as-is, 1 tidy up, 1 write the states down. Not read: nothing; links not checked.

1. Order status, src/orders.py:14, src/warehouse.py:2
   States: paid, shipped and cancelled are three flags; each function sets its own.
   Problem: a cancelled order still ships when pay and ship run after it. Based on reading only.
   Decision: write the states down in one place. Why: customers do not get a cancelled order
   shipped, and developers see all moves at once.
   Change: one status value and one function for the moves. Behaviour changes: a cancelled order no longer ships.
   Change risk: normal (the BRIEF sets the real risk). Test: a test for each move that is not allowed.
2. Release approval, docs/release.md:12, docs/hotfix.md:30
   States: draft, approved, released, described in two documents.
   Problem: release.md needs one approval for a hotfix, hotfix.md needs two. Based on reading only.
   Decision: tidy up. Why: developers find one answer.
   Change: one table in docs/release.md, and a link from the other. Behaviour unchanged.
   Change risk: low (the BRIEF sets the real risk). Test: read both documents.
Leave as-is: job retry, src/jobs.py:40, one flag with one reader.

Reply 1 or 2 to start that action, for example 1 and 2 together.
A number starts the normal flow, with the brief first. If your autonomy level is above ask, it may go on without another question, unless a gate stops it. To wait at each stop, add "do this one manually".
```

Only the word `states` starts this review. It is based on reading, so test a case before you rely
on it. A case that goes wrong always stays an action, also when a comment or a written decision says
it is fine: you decide.

## Make a project map

A project map is one Figma file where an owner, the team and outside experts see what exists, how
it works, where it runs, the status of each part, the next steps, the risks and the open choices.
Type `/prompt-to-ship project-map`. It needs the official Figma MCP connector, with edit access to
the file. Claude first asks who reads the map and for the link to the file. Then it reads the
repository and shows a write list:

```
Project map: Product map. Audience: the owner. I changed no project file.
This goes to Figma. Everyone with access to that file can see it.
1. Start / Where we are: change card "PDF export": "Builds the report as a PDF". Status Built to Test, evidence branch in test, CI passed, 2026-11-10.
2. Direction and risks / Risks: add card "Photo limit": "Reports keep at most 40 photos (src/report.py:1)". Status none to Risk, evidence src/report.py, 2026-11-10.
Risks and endpoints in this list: 2.
Left out: one API token in docs/setup.md.
Reply yes to write this list and save the manifest at ~/.claude/prompt-to-ship/project-map/<id>.json. Nothing is written without it.
```

- A status comes from evidence: git, CI and, with a confirmed `debug/access.md`, the live endpoint.
  Without evidence the card says "not verified". Work older than two weeks that never deployed is
  Parked.
- Nothing is written without your yes, at every autonomy level. The yes starts no change, push or
  merge. The mode changes no project file: when a fact is wrong, fix the doc first, then the map.
- `/prompt-to-ship project-map refresh` checks every status again and shows the changes as a new
  write list.
- The manifest stays on your computer, outside the repository. Access to the map and deleting its
  content are up to you, in Figma.

## Put your project online

Type `/prompt-to-ship hosting`. Claude reads your project, asks up to three plain questions (free to
start? data in the EU? will it earn money?) and offers two or three hosting platforms that fit, the
best fit first. It writes nothing and runs no command:

```
For a static website, these fit best:

1. Cloudflare
   Runs static sites and JavaScript apps.
   Your site is plain files, which it serves directly.
   Code that uses its own data services needs changes to move elsewhere.
   Official page: https://developers.cloudflare.com/workers/platform/pricing/
2. Netlify
   Hosts static and framework sites, with Functions.
   Also fits a plain static site.
   Downside: not checked by me. Read its page.
   Official page: https://docs.netlify.com/build/functions/overview/

Prices and a payment method are your own choice. Facts read on 2026-11-13.
Reply 1 or 2 to set it up with me, or 0 to stop.

Answer these in words and I adjust the list, for example: free yes, EU no, money I don't know.
- Free: should it be free to start?
- EU: must the data stay in the EU?
- Money: will it earn money or serve customers?
```

- No platform is the default. Cloudflare comes first only for static sites, single-page apps and
  JavaScript apps. A server in another language or a Docker image gets Cloudflare with its
  Containers downside, or not at all.
- Only Cloudflare has written steps so far. For another platform, Claude follows its official docs
  and shows each step before it runs.
- You create the account, accept the terms, sign in (`npx wrangler login --use-keyring`, in your
  own terminal) and type each secret yourself. Claude never sees a token.
- A preview link comes first. Then you choose: every merge goes live by itself (only when previews
  cannot touch live data), or you say go each time. Every deploy to the live site waits for your go
  or your autonomy level, and a live site gets the production gate for each upload and deploy.
- Plain words such as "put it online" run the normal pipeline, with the platform choice in the plan.
- Mail from a project on Cloudflare: Claude says first that it is a beta, for transactional mail
  only (a receipt, a reset link), and that the Free plan sends only to addresses you verified. Tests
  use the local simulator. Every real send waits for your go, at every autonomy level, also with
  any other mail provider: a sent mail cannot be taken back.

## Draw a verified diagram

Type `/prompt-to-ship diagram the order flow`. Claude first asks which areas belong on it, with the
number of search agent runs each choice costs. Then it reads the code of each area, at the git refs,
and draws only what the code shows:

- An overview in swimlanes: a numbered column per phase of the main object, a lane per actor or
  system, a store with an arrow to every reader and from every writer, and a legend.
- A zoom panel per service: its steps, who decides each one (AI, code or database), and the stores it
  reads and writes.
- Every box has a source line in the code, or the mark "not confirmed". A changed flow from a plan is
  drawn as "proposed", never as verified.
- Surprises found on the way (a probable bug, a cost that is not logged) are listed with their file
  and line. They start nothing.

An example, drawn in a dry run on a small sample repository:

<p align="center">
  <img src="docs/diagram-example.svg" width="760" alt="Example of a verified diagram: the order flow of a small sample repository. Four phases: place order, add photo, nightly close, report. Lanes for people and apps, backend, jobs and services, storage, data via link, and external services. Every box shows its file and line; boxes the code cannot confirm are dotted. Two zoom panels show the steps of the report service and the nightly job, who decides each step, and the risks found in the code.">
</p>

Without a `Diagram tool:` line in PROJECT.md you get an SVG file in the session's scratch folder, and
the chat shows its path. More than five findings go into a text file next to it. With a design file,
nothing is written without your yes. When a plan changes a flow, Claude offers a diagram once.

## Close leftover chats

Old chats in a repository hide open work. At the end of each task, and when you type
`/prompt-to-ship tidy`, Claude looks for leftover chats of this repository:

- It first saves the open work of each chat in `.claude/orchestration/open-work.md`: open items,
  decisions, findings, the branch and the change request.
- Then it lists the chats and asks one question. Nothing closes without your yes. After a no, it
  does not ask again about the same chats until they change.
- To skip the question from then on, tell Claude in chat to close leftover chats automatically.
  Tell it to ask first again to undo.
- Closing archives a chat. You can open it again from the chat list. Nothing is deleted.
- It never closes a chat that is working, pinned, waiting for your answer, has uncommitted changes
  or an unmerged branch, or names an open change request. It never touches chats in another folder or
  project.
- `open-work.md` stays out of git, so chat text never becomes public. A team that wants to share it
  adds `Open work: shared` to the House rules in PROJECT.md; then you read each change first.
- Direction mode reads the sections marked `Status: open`.

Without a host tool that lists and closes chats, tidy does nothing and says so.

## Public websites: be found by search engines and AI assistants

When `.claude/orchestration/PROJECT.md` says `Public website: yes`, every change to that site is
checked against one list for search and AI visibility: `references/seo-geo.md`. No new command.
Without that line, the only change is one question when a change touches public pages: "Is this a
public website that should be found by search engines?" An app behind a sign-in sees none of this.

- It checks the basics on every changed page: one canonical URL, a unique title and description,
  one main heading, the page language, links between language versions, the sitemap and the
  robots rules.
- It asks you before a site becomes indexable (can be found in search), before a draft goes
  public, and before any review, quote, logo, price or award goes on the site that you did not
  give. That is gate 17.
- When a change touches the robots rules, it asks you which AI crawlers may read the site (for
  example GPTBot, ClaudeBot or PerplexityBot): allow all, allow search but block training, or
  block all. There is no default.
- It never signs in for you, never sends a mail or a request, and never creates an account or a
  listing. It drafts the text; you act.
- Title and description lengths come from your PROJECT.md (`Title and description limits:`).
  Google documents no character limit, and it no longer shows FAQ rich results. An `llms.txt` file
  is optional: Google says it needs no AI text files.

Each outside fact in the list names its official source and the date it was read.

## Business rules

Some rules of a product are not visible in one piece of code: "VAT is applied once, on the
total", or "an amount comes from the database, never from AI output". When a change breaks such
a rule, the code still runs, but the results are wrong.

Write these rules in `.claude/orchestration/domain.md`. Setup drafts the file when your product
has business logic, such as money, quantities or rates. In a project that already uses
prompt-to-ship, ask Claude to "draft domain.md". It has four parts: a glossary, the
invariants (rules that must always hold, numbered INV-1, INV-2 and so on), the formulas, and the source of
truth for each value. Then:
- The product expert checks every plan (except in the quick lane) and every result against
  it. A broken invariant stops the change.
- Every invariant that a change touches needs a test.
- The weekly review checks the existing code against the invariants, so old flaws show up too.

Like the project file, you confirm domain.md before it is used. Until then, a broken invariant
gives a question instead of a stop.

## House style

New screens follow the look your product already has: its theme, its components, its style
guide, or its existing screens. prompt-to-ship never restyles existing screens unless you ask for
a redesign in your request. A new kind of screen is built from the nearest existing pattern.

For a new screen, email or document, Claude first searches the sources on the
`Design inspiration:` line of your project file. A source is a site, opened in the browser, or a
connector that you already use. You see the search terms and a shortlist of up to 5 references. Each
has its link, its maker, why it fits and what to take from it. Claude chooses 1 to 3 for the plan, and
you can change that. It downloads nothing, signs in nowhere, and names only references that it
opened. Say "no references" to skip the search. Setup suggests https://designeer.xyz/, a curated
catalogue of design work, as a starting point. You choose the sources, and you must be allowed to use
them this way. Claude takes the structure, the
proportions and the rhythm of 1 to 3 references, never their colours, fonts, images or logos.
Without the built-in design skill, the UI specialist then gives a short layout brief: components,
layout, the one primary action, and the empty, loading and error states. With it, Claude writes
the design brief itself and the UI specialist reviews it.

A design skill (`Design skill: <skill name>`) shapes new screens in a product without a house
style. With a house style, it guides only layout and hierarchy, and only when the project file
says `Design skill with house style: layout`. When that skill is not installed, Claude says so
and builds without it.

### The built-in design skill

The plugin ships its own design skill. Turn it on with `Design skill: built-in` in your project
file, or call it directly as `/prompt-to-ship:design`. For a new key screen it asks for
references and real content first, writes the system down in a `DESIGN.md`, builds three
directions of the first screen for you to pick from, and then critiques screenshots at three
widths. It has a product variant for apps, dashboards and forms.

A redesign or rebuild that you name in your request lifts the old look for the pages in the
change. For a site that already has pages, the skill also makes an inventory of the old site,
maps every old URL to a new one, a redirect or a confirmed "gone", keeps search basics, finds the
consent and legal rules for your region through research instead of writing them from memory,
builds page templates and sweeps every page, and launches only with a way back. A 3D scene in the
browser can be one of the three directions when the subject needs it (scene mode); you pick it.
In the pipeline, a separate screenshot-only check answers the 5-second test.

Its tier list checks every visible change, also without the opt-in:
- Floor: objective items such as contrast, focus, keyboard use, target size, a broken layout or
  an invented fact. A Floor failure stops the change.
- Reflex: the usual generated look. It goes, unless the plan or the "Reflex exceptions" table in
  `DESIGN.md` gives a reason that names a user need.
- Stock looks: five whole looks that generated pages fall back to (standard page, dark glow, toy,
  printed paper, quiet editorial). Claude names the look and proposes another direction instead of small fixes. You
  can keep the look.
- Finish: polish. It is advice.

Only new or changed code is checked. With a house style, Reflex and Finish never restyle what
exists. To turn the tier check off, write `Design tiers: off` in your project file;
contrast and accessibility still stop a change.
`skills/design/SOURCES.md` credits the public projects it learned from.

## Autonomy

The first time the skill loads in a repository, it asks how far it may go on its own. You can
change your answer at any time.

<p align="center">
  <img src="docs/autonomy.svg" width="760" alt="Autonomy levels. ask: you approve plans with normal or high risk, you merge and release. change-request: no wait for the plan, you merge and release. merge: Claude merges when every check passes, you release. release: Claude merges and releases when every check passes. At every level, high-risk changes wait for you before anything is pushed.">
</p>

At every level, Claude stops and waits for you in these cases:

- The risk is high.
- The change touches CI, build, dependency, migration, access, secret or agent setup files. CI
  (continuous integration) is the automatic build and test that your host runs. The full list of
  files is in [references/gates.md](references/gates.md).
- The brief has an open question, or a reviewer marks a point as blocking.
- A finding is not settled, or a test or CI run fails.
- The merge has a conflict, or the branch protection on your host refuses it.
- A check fails after a release. Claude then proposes a revert, but does not run it.

At levels merge and release you can tell Claude in chat that your go on a high-risk diff also
covers its merge (and at level release its release). Claude then still shows you the diff and
waits, but after your go it merges, and at level release releases, exactly that commit without
asking again. A new push ends this, and every other stop above still holds. Tell Claude in chat
to turn it off.

Claude never approves its own pull or merge request. It never bypasses branch protection.

Does your main branch deploy as soon as something lands on it? Then a merge is a release. Setup
notes this, and only level `release` lets Claude merge there.

Claude stores your level in the git config of your own copy of the repository
(`orchestration.autonomy`). Git never commits this setting, so a repository you download cannot
raise your level. A team can set a maximum for everyone with "Autonomy limit" in its project
file.

### The guard hook

Rules in a text are no guarantee. So a small program, the guard hook, also reads each `git`, `gh`
and `glab` command that Claude Code wants to run, just before it runs, in repositories where you
set up prompt-to-ship. A shared branch is here `main`, `master` or a target branch named in your
project file.

| Command | What happens |
|---|---|
| A push to a shared branch, or deleting one | Claude Code asks you, at every level. Allow or refuse. |
| A force push with `--force`, `-f` or `+` (it overwrites the branch on the server), or any force push to a shared branch | blocked |
| A push of every branch at once, or one that does not name the remote and the branch | blocked |
| A `gh` merge that skips the branch protection | blocked |
| A `gh` or `glab` merge that does not name the exact commit | blocked, except in mode `defer` |
| A push to a topic branch or another branch that is not shared, a release tag, a merge that names the commit | runs as before |

After a block, Claude reads the reason and corrects its command, or stops and tells you why.

It is a safety net, not a lock. It checks how a command is written. It does not check whether you
said go, whether the tests passed, or whether the named commit is the reviewed one. It does not
stop a rebase merge, an automatic merge, or Claude approving its own change request: only the
written rules forbid those. It does not know other long-lived branches, such as `production`. It
does not see a command inside a script or an alias, a program called by its full path, a change
through `gh api` or another host tool, or what you type in your own terminal. When the hook does
not answer in time, or finds no project file, the command runs. In a run without a user, such as
CI, a question counts as a refusal.

It adds about a tenth of a second to each `git`, `gh` and `glab` command on Windows, and less in
repositories without prompt-to-ship. To turn it off for yourself, in all your repositories, run
this in your own terminal: `git config --global prompt-to-ship.guard false`. To turn it on again:
`git config --global --unset prompt-to-ship.guard`. In a repository where you set up
prompt-to-ship, the hook blocks the command that turns it off when Claude runs it.

## Code hosts

| Host | What works |
|---|---|
| GitHub (`gh`), GitLab (`glab`) | everything, including the automatic merge |
| Azure DevOps (`az`), Gitea and Forgejo (`tea`) | everything. Azure needs the `azure-devops` extension. |
| Bitbucket | pull requests by hand: Claude gives you the link. No automatic merge. |
| Gerrit | changes for review. No automatic merge, because a merge needs a +2 from another person. |
| Plain git, no host | work stays on a local branch. Claude gives you the commands to review it. |

Without the command-line tool of your host, or when it is not signed in, Claude works as with
plain git and tells you how to sign in.

## Requirements

- [Claude Code](https://code.claude.com).
- Git, the free program that keeps every version of your files (https://git-scm.com/downloads).
  You do not need a repository yet: Claude asks and sets it up in your project folder.
- Optional: the command-line tool of your host, signed in. See [Code hosts](#code-hosts).
- Windows: Git for Windows. Claude Code runs hooks in Git Bash. A hook is a small command that
  Claude Code runs by itself. prompt-to-ship has two: a reminder on each message, and the
  [guard hook](#the-guard-hook) before each `git`, `gh` or `glab` command. Without Git Bash both do
  nothing: the skill still works, but no push or merge is checked by a hook.
- For the guard hook: Claude Code 2.1.147 or newer. An older version can miss a push, or start the
  hook on every command.

## Install

**A. As a plugin**

1. In Claude Code, run `/plugin marketplace add Klinterm/prompt-to-ship`. No SSH key for GitHub?
   Then this step can fail. First set the environment variable `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`,
   as the
   [Claude Code plugin documentation](https://code.claude.com/docs/en/plugins/host-marketplace)
   says. In bash, add `export CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` to your shell profile. In
   PowerShell, run
   `[Environment]::SetEnvironmentVariable('CLAUDE_CODE_PLUGIN_PREFER_HTTPS','1','User')` and start
   a new terminal.
2. Run `/plugin install prompt-to-ship@prompt-to-ship`.
3. Start a new session. The command is `/prompt-to-ship:prompt-to-ship`.

**B. As a skills folder**

1. Clone the repository into your skills folder:

   ```bash
   git clone https://github.com/Klinterm/prompt-to-ship ~/.claude/skills/prompt-to-ship
   ```

   On Windows the folder is `%USERPROFILE%\.claude\skills\prompt-to-ship`.
2. Start a new session. The command is `/prompt-to-ship`. The agents appear as
   `prompt-to-ship:architect` and so on.

To share it with a team, copy the folder into the repository's `.claude/skills/` folder and
commit it. Do not copy the `.git` folder inside it. Each teammate accepts the workspace trust
prompt once. A copied folder gets no update through Claude: the team updates the copy.

## Commands

Type these in the Claude Code chat. With install way B (skills folder) the command is
`/prompt-to-ship`. With way A (plugin) it is `/prompt-to-ship:prompt-to-ship`.

| Way B (skills folder) | Way A (plugin) | What it does |
|---|---|---|
| `/prompt-to-ship setup` | `/prompt-to-ship:prompt-to-ship setup` | Gets to know the repository and writes `.claude/orchestration/PROJECT.md`. Asks the pipeline mode and your autonomy level. |
| `/prompt-to-ship autonomy` | `/prompt-to-ship:prompt-to-ship autonomy` | Shows your autonomy level and lets you change it. |
| `/prompt-to-ship weekly` | `/prompt-to-ship:prompt-to-ship weekly` | Reviews the pull or merge requests of the last 7 days. Changes nothing. |
| `/prompt-to-ship debug <problem>` | `/prompt-to-ship:prompt-to-ship debug <problem>` | Finds the cause of a problem in shipped code. Read-only. |
| `/prompt-to-ship direction` | `/prompt-to-ship:prompt-to-ship direction` | Shows where you are and helps you choose the next goal. Changes no code. |
| `/prompt-to-ship ui [screen]` | `/prompt-to-ship:prompt-to-ship ui [screen]` | Reviews a screen, ranks the top problems, then fixes or redesigns it when you choose. The review changes no code. |
| `/prompt-to-ship states [path]` | `/prompt-to-ship:prompt-to-ship states [path]` | Finds hidden states: things that move between conditions with no written list of them. Proposes numbered actions. The review changes no code. |
| `/prompt-to-ship project-map [refresh]` | `/prompt-to-ship:prompt-to-ship project-map [refresh]` | Builds or refreshes a project map in a Figma file. Writes only after your yes on a write list. Changes no code. |
| `/prompt-to-ship hosting` | `/prompt-to-ship:prompt-to-ship hosting` | Offers hosting platforms that fit your project, then guides the setup when you pick one. The offer changes no code. |
| `/prompt-to-ship diagram [subject]` | `/prompt-to-ship:prompt-to-ship diagram [subject]` | Draws a process diagram that is verified in the code, after one scope question. Changes no code. |
| `/prompt-to-ship tidy` | `/prompt-to-ship:prompt-to-ship tidy` | Saves the open work of leftover chats in this repository to `open-work.md`, then closes those chats after your yes. Deletes nothing. |
| `/prompt-to-ship version` | `/prompt-to-ship:prompt-to-ship version` | Shows the installed version, the folder it runs from, and the newest version seen. Changes nothing. |
| `/prompt-to-ship <your request>` | `/prompt-to-ship:prompt-to-ship <your request>` | Runs the pipeline on your request. |

After setup you do not need the command for a change. Ask in plain words, for example "Fix the
date format on the invoice page". The reminder hook reminds Claude to use the pipeline.

You can also say these things in the chat:

| You say | What happens |
|---|---|
| "go" | Claude continues after a stop, for example after the plan. |
| "stop" | Claude stops the current task. |
| "do this one manually" | Claude uses level `ask` for this task only. |
| "revert" | After a failed check following a release, Claude runs the revert it proposed. |
| "draft debug files" | Claude drafts the debug files for this project: intake questions, read-only access, playbooks. |
| "draft domain.md" | Claude drafts the business rules for this project. |

Commands for install, update and removal are in [Install](#install) and
[Update and remove](#update-and-remove).

## Use

1. Start Claude Code in the root folder of your repository.
2. Run `/prompt-to-ship setup` (see [Commands](#commands)). The first use does this
   automatically. Claude reads the code,
   the build files, the documents and the public website. It finds the git host. Then it asks
   you up to seven questions about the goal, the users and the limits. It writes the result to
   `.claude/orchestration/PROJECT.md`. Read this file and correct it. The reviewers base their
   verdicts on it.
3. Choose your autonomy level when Claude asks. Change it later with `/prompt-to-ship autonomy`.
4. Ask for a change in plain words. You see the brief first, then the plan with the reviewers'
   verdicts (the quick lane has no plan verdicts).
5. Run `/prompt-to-ship weekly` once a week, or schedule it.

In a repository without `.claude/orchestration/PROJECT.md`, both hooks stay silent.

### Start from an idea

You have an idea and an empty folder. Start Claude in that folder and type
`/prompt-to-ship build an app where neighbours can lend each other tools`. Claude then works in
small, checked steps:

0. **A git repository.** If the folder has no git repository yet, Claude explains in a few plain
   sentences what git does and asks to set one up. Nothing goes online. In a folder that is too broad, such as your
   Documents folder, Claude first offers to make a new project folder.
1. **A few questions.** Claude asks at most six plain questions about the idea: what it is, who uses
   it, what the first version must do, what it becomes (a website, a phone app, a program), and
   what it must use. Then one question about going live. "Skip" and "you choose" are fine answers.
2. **A choice of how to build it.** Claude proposes two or three options. Each one says what it
   is, why it fits your answers, and what it costs in money, effort or lock-in. The first one is
   the recommendation. The architect and the product expert check the options first. You answer
   A, B or C.
3. **A list of small steps.** The first version becomes 3 to 7 steps, each one a result you can
   see, such as "You can sign up and see an empty list". Step 1 is always a running empty app with
   one passing test. It proves that the setup works.
4. **Step 1, then the next.** Claude shows the plan for step 1, with every package it will install.
   It builds after your go, and you read the result before it is merged. Then you ask for step 2,
   and so on. Nothing goes online and no account is
   made without your word.

### A workspace with several repositories

Do you keep one folder for a whole product, with several git repositories and documents, and
start Claude there? Then setup offers a **workspace**:

```
product/      the workspace (not a git repository)
  api/        a git repository
  web/        a git repository
  docs/       documents
```

One PROJECT.md for the workspace lists the repositories, with their target branch, code host and
commands. Each change names the repositories it touches, gets one pull or merge request per
repository, and is merged as one set in a fixed order. Everything prompt-to-ship writes stays in
the workspace folder on your machine. Start Claude in the workspace, not inside one repository.

### A repository with strict rules

Some teams allow nothing in a repository except product code, or forbid any mention of tools or
AI in commits. Setup asks two questions for this:
- **Files: local.** PROJECT.md and the learning files stay on your machine. They are not shared
  with teammates, and `git clean -x` deletes them.
- **Tool lines: local log.** Lines such as "Rules matched" go to a log inside your git folder,
  never into descriptions or commits. Claude also offers to switch off Claude Code's own
  attribution lines, in a local settings file.

### A repository with its own pipeline

Some repositories already have their own process, for example in CLAUDE.md or with their own
review agents. Setup finds this and asks you how prompt-to-ship must work with it:

| Mode | What happens |
|---|---|
| `defer` (recommended) | Your existing pipeline leads. prompt-to-ship adds its reviewer for each role that your agents lack or cover only partly. |
| `map` | prompt-to-ship runs, with your names, house rules and git flow. The prompt-to-ship reviewers always run. |
| `replace` | prompt-to-ship leads. Setup lists the lines in CLAUDE.md that you must change yourself. |
| `none` | What setup found is not a pipeline. prompt-to-ship runs as normal. |

For `defer`, setup compares each of your review agents with the matching prompt-to-ship
reviewer. It marks each role as full, partial or missing, and tells you why. You can correct
this in your answer.

Setup never edits CLAUDE.md. A change reaches your main branch only on your word. In `map`,
`replace` and `none`, autonomy level `merge` or higher can allow the merge. A push straight to that
branch gets a question from the [guard hook](#the-guard-hook) in every mode, while that hook is on.
So in `map` a run without a user stops there. In `defer`, Claude always asks. To change
the mode later, run `/prompt-to-ship setup` again, or tell Claude in the chat. The full rules are
in [references/existing-pipeline.md](references/existing-pipeline.md).

## Update and remove

When the skill runs, Claude looks for a new version, at most once a day, at
https://github.com/Klinterm/prompt-to-ship. It uses no git sign-in. It keeps the answer in a small
file in `~/.claude/prompt-to-ship/`. When a new version is out, you see one line before the brief,
with a link to what is new. Reply just `update` to install it, or just continue: the line comes back
in your next conversation. When the check fails, for example offline, it stays silent: you see no
offer and no error. Claude installs the update only into an unchanged copy of this repository, and
only that version. In every other case it shows you the command to type. To switch
the check off, run `git config --global prompt-to-ship.versionCheck false`.

- **Update, way A:** run `/plugin marketplace update prompt-to-ship`.
- **Update, way B:** reply `update` to the offer, or run `git pull` in the skills folder.
- **Remove, way A:** run `/plugin uninstall prompt-to-ship@prompt-to-ship`.
- **Remove, way B:** delete the folder `~/.claude/skills/prompt-to-ship`.

Removal leaves two things in each repository where you used it. The first is the project file
`.claude/orchestration/PROJECT.md`. The second is the git config keys that start with
`orchestration.` To remove the keys, run `git config --local --remove-section orchestration`.

## Cost

Each agent uses tokens, the units in which Claude usage is counted. So a change costs more than a
single chat answer. Agent runs per change, for one review round:

| Risk | Agent runs |
|---|---|
| Low, quick lane | 2: the fresh reviewer and the product expert on the result; 3 when the diff is visible |
| Low | 4: architect and product expert on the plan, the fresh reviewer, the product expert on the result; 6 on a visible change (plus the UI specialist twice) |
| Normal | 5, or 7 on a visible change: the same, plus the security reviewer |
| High | the same as normal, and you read the change yourself |

The modes cost less, because most run no agent:

| Mode | Agent runs |
|---|---|
| `debug` | 2: the debugger and the validator, or 1 when the evidence points to one cause directly |
| `direction` | none |
| `ui` | none for the review; a fix or a redesign runs the normal pipeline |
| `states` | none for the report; an action you start runs the normal pipeline |
| `project-map` | none, or 1 search agent run for large documents |
| `hosting` | none for the offer; the setup you pick runs the normal pipeline |
| `diagram` | 1 search agent run per area, at most 6 |
| `tidy` | none; reading up to 10 chats uses tokens |

A search agent is the host's read-only code search agent, not a reviewer. A change that needs
outside facts adds two researcher runs: one to find them and one to check them. Most changes need
none.

In the review, a contested finding, or one of severity High or higher, adds one validator run. A
finding of severity Medium or higher adds a follow-up round: the reviewer of that finding and the
fresh reviewer read again, and the security reviewer when a fix touches sensitive code.

A repository without a user interface can set "User interface: none" in its project file. This
saves two runs per change.

**Agent models.** Not every agent needs your main model:

| Agent | Default model |
|---|---|
| architect, product expert, UI specialist, fresh reviewer, debugger | sonnet |
| security reviewer, validator, researcher | your main model |

The security reviewer and the validator decide gates, and the researcher's facts go into your
code, so these three keep your main model. The defaults come from a comparison on haiku, sonnet and opus (`evals-models/`): all three found
every planted problem, but the cases are small, so the default is sonnet, not haiku.

To change it, tell Claude, for example "use opus for the architect" or "use haiku for all
agents". Claude stores it for you only, in local git config (`orchestration.agentModels`), like
the autonomy level. When your own main model is haiku, a sonnet default costs more than your main
model: then tell Claude "use haiku for all agents".

## Small changes and the off switch

**Quick lane.** A small, low-risk change gets a short route: the brief, the build, the proof, the
fresh reviewer and the product expert on the result, with no plan reviewers. Small means: one or
two files, about 30 changed lines, no sensitive file (a forced-high path), no new screen, no business rule, no outside fact, no data,
schema or dependency change. The brief says "quick lane". When the change grows, Claude says
"Pipeline: full" and runs the plan reviewers after all. A quick-lane change never merges on its
own: it stops at the pull or merge request. A repository in pipeline mode `defer` gets no quick
lane.

**Off switch.** Start a request with `no pipeline:`, with the colon, for example
`no pipeline: rename this variable`. The phrase is the same in every language. Claude then works
as plain Claude: no brief, no agents, no reviews. Only your own typed message counts, never a
pasted text. A few safety rules still hold: no merge, no push to a shared branch and no write to
production without your go, and no printed secrets. A team can turn the off switch off with
`Off switch: no` in its project file. With the prefix, prompt-to-ship does not check your project file, so a local edit can change
this line. Keep it in the shared project file. The [guard hook](#the-guard-hook) does not see the prefix, so it stays on.
It has its own off switch, a personal git setting.

## Why it works this way

- **Layers.** Each review misses some problems. Few problems get through all of them.
- **Proof.** A test run or a screenshot shows that something works. A statement does not.
- **Short instructions.** The main file stays small; the rest loads only when a step needs it.
- **Fresh eyes.** A reviewer that did not see the chat finds what the author missed.
- **A limit on rounds.** An author agent and a reviewer agent can go on forever. Three rounds is
  the maximum. Then Claude stops and asks you.
- **Evidence for security findings.** Each finding needs a path from the input to the risk, with
  file and line. A validator tries to disprove it at severity High or higher, or when Claude contests it.
- **Read-only agents.** The reviewer agents have no shell: they can only read files. Claude runs
  the git history commands itself and gives them the output. An agent that needs more asks for a
  plain git command, and Claude shows you anything else first. So text in your code cannot make a
  reviewer run a command.
- **A folder with its own git settings is not protected.** A folder that reaches you with its own
  `.git` folder (an archive, a shared drive, a copied folder) can make git start a program, and it
  can hold a false confirmation. Claude does not detect this. Clone such a folder first:
  `git clone --no-local <folder> <new folder>`, then `git -C <new folder> remote remove origin`. Then
  work in the new folder.
- **Learning.** A mistake that gets through gives a lesson. A lesson that passes the test and your
  yes becomes a check at the step that should have caught it. Checks that stop paying off are retired.

## How it learns

Claude keeps two files next to PROJECT.md: `incidents.md` (what went wrong) and `rules.md` (the
checks it learned).

1. **Log.** A miss (a problem that reached your main branch or production) is logged right
   away. A near-miss
   (a late review caught what the plan should have caught) is first one line in the request.
   It becomes a lesson only when the same cause comes back.
2. **Test.** A lesson is kept only when it is non-obvious, durable and material.
3. **Narrowest home.** A test first, then a check command, then a rule for one step and the
   files it applies to.
4. **Verify.** The validator checks that the lesson would have caught the mistake, and that it
   only adds a check. A rule can never remove a reviewer, a gate or a safety rule.
5. **Confirm.** You see each lesson and decide.
6. **Use.** Each reviewer gets the rules for its own step. A finding names the rule that caused
   it.
7. **Count and retire.** The weekly review counts how often each rule applied, caught something
   or was overruled. It shows whether old mistakes come back, and proposes to retire rules that
   no longer help.

Some lessons are about the pipeline itself, not about your code: a missing question or gate that
would matter in any repository. Claude writes those as a generic proposal, with no names from
your project, in a file in your home folder. The prompt-to-ship repository reads that file, so
every project you use it in can make the pipeline better.

At the end of each change you see one line, for example: "Rules: 11 active, 3 matched this
change, 1 caught (RULE-012)." The full rules are in
[references/learning.md](references/learning.md).

## Problems and ideas

Open an issue at https://github.com/Klinterm/prompt-to-ship/issues (you need a GitHub account).
Issues are public: leave out private details of your project, and any security details of a problem
in this skill.

## Contents

```
prompt-to-ship/
  SKILL.md                         the main instructions
  .claude-plugin/plugin.json       makes the folder a plugin, so agents and the hooks load with it
  .claude-plugin/marketplace.json  lets you install this repository as a plugin
  agents/                          architect, ui-specialist, product-expert,
                                   fresh-reviewer, security-reviewer, validator, and the
                                   researcher for outside facts, debugger (all read-only)
  hooks/                           a short reminder on each message, and the guard hook before git, gh
                                   and glab commands; both silent in other repositories
  references/                      pipeline, gates, setup, workspace, existing pipeline, debug, checklist,
                                   code hosts, autonomy, learning, security rules, weekly review,
                                   research (outside facts), design (house style), update, direction, ui,
                                   states, project map, hosting, diagrams, seo-geo (search and
                                   AI visibility), tidy (leftover chats)
  skills/design/                   the built-in design skill (/prompt-to-ship:design)
  tests/                           the hook tests and the structure test, also run in CI
  docs/                            the README diagrams, and the script that draws them
  evals/                           behaviour tests for maintainers (claude plugin eval); users do
                                   not need them
  evals-models/                    the agent model comparison for maintainers
  TESTING.md                       the acceptance test before a release
  CHANGELOG.md, LICENSE
```

## Contributing

This repository uses its own pipeline. Its project file is
[.claude/orchestration/PROJECT.md](.claude/orchestration/PROJECT.md). When you change a behaviour,
raise the version in `.claude-plugin/plugin.json` and add a line to `CHANGELOG.md`. Run the checks
in [TESTING.md](TESTING.md) before a release, including the behaviour tests in `evals/`:
`claude plugin eval . --runs <n> --max-cost-usd <cap> --no-publish --scaffold --allow-tools Edit Write`.
You choose the number of runs: 1 is a quick check, 3 gives more certainty and uses about three
times as much. When a step changes, change the diagrams too:
edit `docs/make-diagrams.py` and run `python docs/make-diagrams.py docs`.

## License

MIT. See [LICENSE](LICENSE).
