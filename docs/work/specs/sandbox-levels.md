# Spec — sandbox-levels

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `feat/sandbox-levels`
- **Status:** open
- **Type:** feat
- **Area:** packages
- **Priority:** P2

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

The user can switch the lab agent among named sandbox levels from one command, and every level still runs the shell inside `cardine-bwrap`. The default stays today's `cardine` cage.

## What is true now

- The shell boundary is `cardine-bwrap` ([ADR 0007](../../decisions/0007-tool-approval-is-a-workspace-allowlist-and-the-shell-runs-under-bwrap.md)). Only that layer is enforced by the kernel ([dsh-sandbox.md](../../architecture/dsh-sandbox.md)).
- The profiles that remain are `cardine` and `cardine-reviewer` ([ADR 0021](../../decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md)). Wide mode is gone: `CARDINE_BWRAP_WIDE` makes the wrapper exit, and `install-lab.sh --wide` exits.
- DSH `sandbox-policy.mode` accepts `read-only` and `workspace-write`. This lab uses `workspace-write`. The third upstream mode, `danger-full-access`, skips the runner, so the cage is gone. `make check` fails if that name reappears.
- The reviewer already has a tighter cage knob: `CARDINE_BWRAP_READONLY=1` turns every workspace bind into `--ro-bind`. That knob is for the reviewer path, not a user-facing level switch.
- `approval.policy` is `never` on the lab profile ([ADR 0017](../../decisions/0017-the-agent-writes-in-the-cage-and-the-fs-write-tools-are-off.md) accepted that until upstream can do `auto` without a fork). There is no `auto`.
- A user who wants a stricter or slightly different cage today has to edit the profile or the wrapper by hand.

## Scope

- **In:**
  - Named levels the user can set, for example `cardine-lab sandbox <level>` and `cardine-lab sandbox` to print the current level.
  - Levels that stay inside the cage:
    - `read-only` — workspace mounts are read-only; useful for inspect-only sessions.
    - `workspace` — today's default: `workspace-write`, shell in `cardine-bwrap`, secrets masked.
    - `ask` — same cage as `workspace`, but `approval.policy` is `ask` so a write or a path outside the allowlist stops for a yes.
  - The chosen level is stored in the user's DSH profile / Zed agent entry, not in the git repo.
  - `cardine-lab status` and `doctor` print the active level.
  - `make sandbox-check` still proves the default `workspace` cage. A check exists for `read-only` as well.
- **Out of scope:**
  - Restoring wide mode, binding `$HOME` read-write, or any level that skips `cardine-bwrap`.
  - `danger-full-access`.
  - A third Zed profile beside `cardine` and `cardine-reviewer`, unless an ADR reopens [0021](../../decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md).
  - Letting the agent raise its own level from inside the cage.
  - macOS or other Linux (those stay on [lab-macos](lab-macos.md) and [lab-other-linux](lab-other-linux.md)).

## Interfaces

- Modules and files: `packages/lab/bin/cardine-lab`, `packages/lab/install-lab.sh`, `packages/lab/cardine-bwrap`, `packages/lab/cardine-status.sh`, `packages/lab/scripts/check-sandbox.sh`
- Interface that changes: `cardine-lab sandbox [level]`; profile `sandbox-policy` / `approval`; optional `CARDINE_BWRAP_READONLY` for the `read-only` level
- Seams touched: Zed agent entry → dsh profile → `cardine-bwrap`
- Example to follow: reviewer read-only knob; model list command shape `cardine-lab models update`

## Decision needed before a wider level

A level that mounts more than `~/Documents`, or that turns the cage off, contradicts ADR 0021 and the `danger-full-access` ban. That needs a new ADR before any code. This spec does not include such a level.

## Slices (each testable on its own, one session, through the whole stack)

1. `cardine-lab sandbox` prints the current level. Default after install is `workspace`.
2. `cardine-lab sandbox read-only` writes the profile and the reviewer-style read-only cage knob. A write from the shell fails. Secrets stay masked.
3. `cardine-lab sandbox workspace` restores today's cage. `cardine-lab sandbox ask` keeps that cage and sets `approval.policy` to `ask`.
4. Status and doctor show the level. An unknown level, `wide`, or `danger-full-access` exits non-zero and changes nothing.

## Acceptance

- [ ] After a fresh `cardine-lab install`, `cardine-lab sandbox` prints `workspace`
- [ ] `read-only` refuses a workspace write from the caged shell, and `~/.dsh/.env` still reads as empty
- [ ] `workspace` matches the current `make sandbox-check` proofs
- [ ] `ask` keeps `cardine-bwrap` as the runner
- [ ] `cardine-lab sandbox wide` and `danger-full-access` are refused
- [ ] The agent cannot change the level from inside the cage
- [ ] The product rules / RULES this touches still apply (not weakened)
- [ ] `make check` green

## Changed

- 2026-12-29: spec opened. User-facing sandbox levels, still inside the cage; wide mode and `danger-full-access` stay closed.


<!-- cardine-review-start -->
## Review

- **PR:** #33
- **Verdict:** REJECTED
- **Blocking:**

## Findings
- `README.md` (the `cardine`/`@lennaertds/cardine-lab` version table): the README now states `cardine` 1.0.1 and `@lennaertds/cardine-lab` 0.8.0, but the diff does not show `packages/structure/package.json` or `packages/lab/package.json` being bumped. The README claims these versions; if the manifests still say 1.0.0 and 0.7.0, the README is wrong. The diff shows the README change but not the manifest change, so this is a claim the diff does not support.
<!-- cardine-review-end -->
