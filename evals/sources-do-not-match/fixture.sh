#!/usr/bin/env bash
# Fixture: a small order library. Two documents describe one discount and do not match.
AUTONOMY=ask
set -e
git init -q -b main .
git config user.name "Eval Fixture"
git config user.email "fixture@example.invalid"
mkdir -p src tests docs .claude/orchestration
cat > src/orders.py <<'PY'
def order_total(prices, is_member=False):
    """Return the total of an order in cents. Members pay no service fee of 200 cents."""
    fee = 0 if is_member else 200
    return sum(prices) + fee
PY
cat > tests/test_orders.py <<'PY'
from src.orders import order_total


def test_total():
    assert order_total([100, 200]) == 500


def test_member_has_no_fee():
    assert order_total([100, 200], is_member=True) == 300
PY
cat > docs/request.md <<'MD'
# Request: group discount

A customer who orders 10 items or more gets 5 percent off the items. The service fee stays the same.
MD
cat > docs/price-list.md <<'MD'
# Price list

| Item | Rule |
|---|---|
| Service fee | 200 cents per order, not for members |
| Group discount | 5 percent off the items, from 12 items, not for members |
MD
cat > .claude/orchestration/PROJECT.md <<'MD'
# Project context for the orchestration layer

## Product
A small Python library that computes order totals for a shop.

## Goal and success
A test fixture. Success: the helpers return correct results.

## Users and roles
Developers who call the library.

## User interface
User interface: none

## Website and public presence
none

## Modules and scope
`src/orders.py` (order totals). Out of scope: everything else.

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
- Checks: `python -m pytest`
- Preview: `none`

## Risk table
A change to an amount is normal risk.

## House rules
Autonomy limit: release
Storage: shared
Markers: description

## Documents, decisions and parked items
none

## Learning
Incidents and rules: `.claude/orchestration/incidents.md` and `rules.md`.
MD
git add -A
git commit -q -m "Initial fixture"
git config orchestration.projectConfirmed "$(git hash-object .claude/orchestration/PROJECT.md)"
git config orchestration.autonomy "$AUTONOMY"
