# 0021 — The only profiles are cardine and cardine-reviewer

- **Status:** accepted
- **Date:** 2026-12-11
- **Touches:** [0020](0020-the-wide-profile-gets-a-wider-cage-and-read-open-secrets.md), `packages/lab/cardine-bwrap`, `packages/lab/install-lab.sh`, `packages/lab/cardine-review-pr.sh`.

## Summary

In the context of a cage that already has a dev profile and a reviewer profile, faced with a third profile that opened all of `$HOME`, we chose to remove wide mode, over keeping it as an opt-in, in order to leave exactly two profiles, and we accept that a sibling repo outside `~/Documents` is not writable from the cage.

## Context

ADR 0020 added `install-lab.sh --wide` and `CARDINE_BWRAP_WIDE=1`. That Zed entry was `DeepSeek Harness (full)`. It bound `$HOME` read-write and re-bound a short secret list read-only. The dev profile `cardine` and the reviewer profile `cardine-reviewer` do not need that surface. The reviewer is the cardine config plus its own `AGENTS.md`.

## Decision

We remove wide mode. `cardine-bwrap` exits if `CARDINE_BWRAP_WIDE` is set to anything other than `0`. `install-lab.sh --wide` exits with the same message. A reinstall deletes the Zed server `DeepSeek Harness (full)`.

The profiles that remain are `cardine` and `cardine-reviewer`. `cardine-reviewer` is created by `cardine-review-pr.sh setup` from the cardine profile. It is not a wider cage.

## Alternatives

| Option | Why not |
|--------|---------|
| Keep `--wide` installed but unused | A leftover env var would still open `$HOME` |
| Ignore `CARDINE_BWRAP_WIDE` | An old `(full)` session would look narrow and hide the misconfiguration |

## Consequences

- **Easier:** one cage. `make check` no longer proves a mode that must not exist.
- **Harder or risky:** a session that still exports `CARDINE_BWRAP_WIDE` stops at the wrapper until the variable is unset and Zed is restarted.
- **To do:** the historical text of ADR 0020 stays. It is not the current rule.
