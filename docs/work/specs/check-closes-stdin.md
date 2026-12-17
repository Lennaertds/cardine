# Spec — check-closes-stdin

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `fix/check-closes-stdin`
- **Status:** in progress
- **Type:** fix
- **Area:** packages
- **Priority:** P1

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

A finished answer closes in seconds. The turn-end `make check` must not sit on an open stdin until the 120s abort.

## Scope

- **In:** stdin and stdout of the `make check` spawn in `cardine-slice-check`
- **Out of scope:** the 15s turn watchdog, the model list, and restarting a running dsh

## Interfaces

- Modules and files: `packages/lab/cardine-slice-check/index.js`
- Interface that changes: `spawn("make", ["check"], { stdio })`
- Seams touched: turn-stopping hook → `make check` → `cardine-review-gate.sh`
- Example to follow: the gate greps `-` when the event file is `-`

## Slices (each testable on its own, one session, through the whole stack)

1. Close stdin (`ignore`) and discard stdout. Keep stderr for the tail.

## Acceptance

- [x] The spawn sets `stdio` to `["ignore", "ignore", "pipe"]`
- [x] `grep` on `-` with that stdin exits in milliseconds, not at the abort
- [x] `make check` green
