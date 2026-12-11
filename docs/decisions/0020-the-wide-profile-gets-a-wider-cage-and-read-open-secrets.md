# 0020 — The wide profile gets a wider cage and read-open secrets

- **Status:** **superseded** (2026-12-11) — wide mode and `danger-full-access` are removed at the user's request; the `cardine` profile is the only cage (`CARDINE_BWRAP_WIDE`, `install-lab.sh --wide`, the `(full)` Zed entry and `check-bwrap-wide.sh` are gone). The note below stays as history.
- **Date:** 2026-11-29
- **Touches:** [0016](0016-secrets-live-outside-the-repos-and-the-filesystem-tools-are-closed.md), [0017](0017-the-agent-writes-in-the-cage-and-the-fs-write-tools-are-off.md), `packages/lab/cardine-bwrap`, `packages/lab/install-lab.sh`, `packages/lab/scripts/check-sandbox.sh`.

## Summary

In the context of an agent that lost most of a session to sandbox refusals instead of doing the work, faced with a cage whose only writable place was one workspace and whose secrets were unreadable, we chose a second, explicitly opt-in profile (`--wide`) that keeps bwrap as the only runner, binds all of `$HOME` read-write, re-binds the secrets read-only on top, and lets upstream `danger-full-access` + `approval: ask` through, over silently replacing the tight cage or removing the cage entirely, in order to reach "the agent can write where a developer writes, and still cannot leak a key", and we accept that a wide profile has a much larger write surface than the tight one.

## Context

Measured on 2026-11-29 (see the [day log](../work/logs/2026-11-29.md)):

- The tight profile allows writes in exactly one workspace. Everything else inside `$HOME` — a sibling project, a scratch file, a second repo — is refused, and a refusal is indistinguishable from a bug until it is debugged.
- `~/.ssh`, `~/.gnupg`, `~/.aws` and `~/.config` are not mounted at all in the tight cage: they cannot be read, only missed.
- `DSH_PERMISSION_MODE=danger-full-access` in the Zed entry ran **uncaged**: it was never a wide cage, it was no cage, and a write to `/etc` succeeded. A profile must not be able to reach that state by accident.
- The installed `@deepseek-ai/dsh` decides the knobs: `dsh-sandbox-policy` accepts `read-only | workspace-write | danger-full-access`; `dsh-user-approval` accepts exactly `ask | never` — there is **no `auto`** policy, `auto` is a preset (`danger-full-access` + `ask` through a reviewer).

## Decision

We add `install-lab.sh --wide`, which emits `sandbox-policy: danger-full-access`, `approval: ask` and `tool-fs` `write`/`edit`/`applyPatch` on, together with a Zed entry `DeepSeek Harness (full)` that passes `sandbox.patch.yml` **and** `CARDINE_BWRAP_WIDE=1` as a pair.

We make the cage's wide mode bind `$HOME` read-write, then re-bind `~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.netrc`, `~/.docker/config.json` and `~/.dsh/.env` read-only **on top**, so those are readable and not writable. Nothing outside `$HOME` is ever writable.

We keep `cardine-bwrap` as the runner in both modes. `danger-full-access` is only allowed by `check-sandbox.sh` when `CARDINE_BWRAP_WIDE=1` sits beside it; without the cage it stays red.

## Alternatives

| Option | Why not |
|--------|---------|
| Drop bwrap entirely in the wide profile | One typo or one bad prompt writes to `/etc` or `~/.ssh`; the `/etc/x` measurement above is what that looks like |
| Widen the tight profile for everyone | The repos that need a tight gate (`cardine`, `dep2`) would lose it; one profile cannot be both |
| Keep secrets read-closed | The agent then cannot see that a key exists, cannot `ssh -T`, and debugs the cage instead of the task |
| Use the upstream `auto` preset | It routes denials through a reviewer; here the user is the answerer, so `ask` is the honest setting |

## Consequences

- **Easier:** an agent writes anywhere in `$HOME` — a sibling repo, a scratch file, a venv — with no refusal to debug. Secrets are readable, so `ssh`, `git` over SSH and cloud CLIs can be diagnosed from inside.
- **Harder or risky:** the write surface is all of `$HOME`. A prompt-injected write to `~/.bashrc` or `~/.config` is now possible, which is exactly what the tight profile prevented. The secret list is a fixed short list; a new secret location must be added to `WIDE_SECRETS` or it is writable.
- **To do:** `/etc` is a per-cage tmpfs and therefore writable-but-throwaway; a test that expects `ETC-CLOSED` is wrong. `lib/dsh-schema.sh` searches sibling `@deepseek-ai/<domain>` packages and finds nothing on this install layout (`@deepseek-ai/dsh/node_modules/@deepseek-ai/<domain>`); fix it when the lab package is restructured. The wide profile has not been run through a full agent turn yet — the boundary was measured with `cardine-bwrap` directly.
