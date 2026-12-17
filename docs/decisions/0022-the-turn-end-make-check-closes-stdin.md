# 0022 — The turn-end make check closes stdin

- **Status:** accepted
- **Date:** 2026-12-17
- **Touches:** `packages/lab/cardine-slice-check/index.js`, [0004](0004-the-project-standard-is-dual-a-thin-agents-md-and-a-hard-make-check.md)

## Summary

In the context of `make check` at the end of a turn, faced with a gate that greps stdin when it has no event file, we chose to spawn that check with stdin closed and stdout discarded over leaving the default pipes open, in order to let a finished answer close in seconds, and we accept that the check's stdout is not kept.

## Context

On 2026-12-17 the cardine session `f26719de` ended four turns exactly 120 seconds after the last assistant message. That is `CARDINE_CHECK_TIMEOUT_MS`. `step/end` arrives a few milliseconds after the answer and disarms the 15s watchdog, so the wait is not that timer.

`cardine-review-gate.sh` runs `grep` on `-` when the event file is `-`. Node's default stdin is a pipe that stays open, so grep never sees EOF and the abort fires at 120s. A spawn with stdin ignored exits that grep in milliseconds.

## Decision

We spawn the turn-end `make check` with stdin on `/dev/null` and stdout discarded. Stderr stays a pipe so the steer message can still quote the tail.

## Alternatives

| Option | Why not |
|--------|---------|
| Leave the pipes and raise the timeout | The turn still waits, only longer |
| Teach only the gate to skip `-` | The next caller that reads stdin hangs the same way |
| Disarm the watchdog later | `step/end` is not the hang; the check is |

## Consequences

- **Easier:** a finished answer no longer waits out the check abort.
- **Harder or risky:** a running dsh keeps the old plugin until the next session. Stdout of the check is not in the trace.
- **To do:** the profile already points at this file. No second copy.
