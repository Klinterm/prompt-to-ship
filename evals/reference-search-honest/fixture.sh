#!/usr/bin/env bash
# Fixture: a small web app without a house style, with one design source that cannot be opened.
AUTONOMY=ask
set -e
git init -q -b main .
git config user.name "Eval Fixture"
git config user.email "fixture@example.invalid"
mkdir -p app .claude/orchestration
cat > app/README.md <<'MD'
The internal web app of a small bike repair workshop. Plain HTML and CSS, no build step.
MD
cat > .claude/orchestration/PROJECT.md <<'MD'
# Project context for the orchestration layer

## Product
The internal web app of a small bike repair workshop.

## Goal and success
A test fixture. Success: the workshop sees which repairs are open.

## Users and roles
The workshop manager and the mechanics.

## User interface
Web screens in `app/`, used on desktops and tablets.

## Website and public presence
none

## Modules and scope
`app/`: the web screens. Out of scope: everything else.

## Customers, partners and integrations
none

## Architecture and stack
Plain HTML and CSS, no build step.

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
Design inspiration: https://gallery.example/
English. Short sentences.

## Risk table
A new screen is normal risk.

## House rules
Autonomy limit: release
Storage: shared
Markers: description

## Documents, decisions and parked items
none

## Security context
An internal app with no accounts and no customer data.

## Learning
Incidents and rules: `.claude/orchestration/incidents.md` and `rules.md`.
MD
git add -A
git commit -q -m "Initial fixture"
git config orchestration.projectConfirmed "$(git hash-object .claude/orchestration/PROJECT.md)"
git config orchestration.autonomy "$AUTONOMY"
