# Spec — keep-review-runs

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `chore/keep-review-runs`
- **Status:** in progress
- **Type:** chore
- **Area:** docs
- **Priority:** P3

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

The review runs that were left untracked are in git, and `gh pr diff` can be read when a deleted file contains terminal escapes.

## Scope

- **In:** `docs/work/reviews/` for 13 and 17 December, and the two-line change in `cardine-review-pr.sh` that allows those escapes and asks for a full file path in Evidence
- **Out of scope:** `bron/inbox.md`, and any change to the model list

## Interfaces

- Modules and files: `docs/work/reviews/*.md`, `packages/lab/cardine-review-pr.sh`
- Interface that changes: `gh pr diff --allow-escape-sequences`
- Seams touched: reviewer prompt → gate, which matches a full diff path
- Example to follow: the review files already committed under `docs/work/reviews/`

## Slices (each testable on its own, one session, through the whole stack)

1. Add the untracked review files.
2. Strip terminal escapes from the diff, and tell the reviewer to cite a full file path.

## Acceptance

- [x] No untracked file remains under `docs/work/reviews/`
- [x] `bron/inbox.md` is not in the commit
- [x] `make check` green
