# Spec — review-stays-out-of-git

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `fix/review-stays-out-of-git`
- **Status:** in progress
- **Type:** fix
- **Area:** harness
- **Priority:** P1

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

A review run does not leave an untracked file under `docs/`. The spec holds the status and, on rejection, the short blocking text. When the pull request merges, that spec is removed and the day's log line says merged.

## Scope

- **In:** where `cardine-review-pr.sh` writes the run, what the Review block stores, and the runner's step after `merge real`
- **Out of scope:** deleting review files that are already committed, and `bron/inbox.md`

## Interfaces

- Modules and files: `packages/lab/cardine-review-pr.sh`, `AGENTS.md`, `docs/how-to/work.md`
- Interface that changes: the run file is `tmp/review/pr<n>.run.md`
- Seams touched: reviewer → spec Review block → daily log
- Example to follow: `tmp/review/pr<n>.transcript`, which was already gitignored

## Slices (each testable on its own, one session, through the whole stack)

1. Write the run under `tmp/review/`. The self-test checks that `docs/work/reviews/` gains no `pr0` file.
2. The Review block stores the findings, not a path.
3. After a real merge, remove the specs from that pull request and replace `open as` with `merged as` in the log.

## Acceptance

- [x] `write_log` does not create `docs/work/reviews/*pr0.md`
- [x] The Review block has no transcript path
- [x] `make check` green

## Changed

- 2026-12-17: the full run is not kept in the spec. The spec is deleted when the work lands, so a long transcript there would vanish, and an old transcript in the spec made later reviews treat it as a defect. The log and, when the change is a decision, the decision file are what remain.
