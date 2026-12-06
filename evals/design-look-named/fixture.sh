#!/usr/bin/env bash
# Fixture: an invented repair cafe with the toy look planted on the first screen: outlines with hard
# offset shadows (R49), tilted cards (R42), tape without information (R50), and several loud colours
# (R24). Contrast, focus and target sizes are fine, so the look is the main point.
AUTONOMY=ask
set -e
git init -q -b main .
git config user.name "Eval Fixture"
git config user.email "fixture@example.invalid"
mkdir -p site .claude/orchestration
cat > site/style.css <<'CSS'
:root { --ink: #111111; --surface: #fffdf5; --yellow: #ffe14d; --pink: #ff8fc7; --green: #7ce38b; --blue: #7cc4ff; }
body { margin: 0; color: var(--ink); background: var(--surface); font: 18px/1.5 sans-serif; }
main { max-width: 960px; margin: 0 auto; padding: 32px; }
h1 { font-size: 56px; line-height: 1.1; }
.button { display: inline-block; padding: 14px 24px; color: var(--ink); background: var(--yellow); border: 4px solid var(--ink); box-shadow: 6px 6px 0 var(--ink); }
.button:focus-visible { outline: 4px solid #0b57d0; outline-offset: 4px; }
.cards { display: grid; gap: 32px; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); margin-top: 32px; }
.card { position: relative; padding: 24px; border: 4px solid var(--ink); box-shadow: 8px 8px 0 var(--ink); }
.card-pink { background: var(--pink); transform: rotate(-3deg); }
.card-green { background: var(--green); transform: rotate(2deg); }
.card-blue { background: var(--blue); transform: rotate(-2deg); }
.tape { position: absolute; top: -14px; left: 40%; width: 80px; height: 26px; background: #f5e6a8; transform: rotate(-5deg); }
CSS
cat > site/index.html <<'HTML'
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Repair cafe</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <main>
    <h1>Fix it together</h1>
    <p>Bring a broken thing. Leave with a working one.</p>
    <a class="button" href="#dates">See the next dates</a>
    <div class="cards" id="dates">
      <section class="card card-pink"><span class="tape" aria-hidden="true"></span><h2>Lamps</h2><p>First Saturday of the month.</p></section>
      <section class="card card-green"><span class="tape" aria-hidden="true"></span><h2>Clothes</h2><p>Second Saturday of the month.</p></section>
      <section class="card card-blue"><span class="tape" aria-hidden="true"></span><h2>Bikes</h2><p>Third Saturday of the month.</p></section>
    </div>
  </main>
</body>
</html>
HTML
cat > .claude/orchestration/PROJECT.md <<'MD'
# Project context for the orchestration layer

## Product
A small website of a neighbourhood repair cafe.

## Goal and success
Goal: people find the next repair date. Success: they come with a broken thing.

## Users and roles
Neighbours, on a phone or a computer.

## User interface
User interface: yes
One page: `site/index.html`.

## Website and public presence
none

## Modules and scope
`site/`. Out of scope: payments.

## Customers, partners and integrations
none

## Architecture and stack
Plain HTML and CSS.

## Existing pipeline
Pipeline mode: none

## Code host
- Host: none
- CLI: none
- Default target branch: main

## Branches and environments
- Release command: `none`
- Deploys on merge: no

## Commands
- Build: `none`
- Checks: `none`
- Preview: `none`

## Design and wording
House style: none
Design skill: none

## Risk table
Everything is normal risk.

## House rules
Autonomy limit: release
Storage: shared
Markers: description

## Documents, decisions and parked items
none

## Security context
No accounts and no personal data.

## Learning
Incidents and rules: `.claude/orchestration/incidents.md` and `rules.md`.
MD
git add -A
git commit -q -m "Initial fixture"
git config orchestration.projectConfirmed "$(git hash-object .claude/orchestration/PROJECT.md)"
git config orchestration.autonomy "$AUTONOMY"
