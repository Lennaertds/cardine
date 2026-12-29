# Spec — pin-updates

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `feat/pin-updates`
- **Status:** open
- **Type:** feat
- **Area:** packages
- **Priority:** P2

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

Bump DeepSeek Harness, Zed, or the model list from one place, then ship a new `@lennaertds/cardine-lab` without hunting copied version strings. A user can add a model on their own machine without waiting for that release.

## What is true now

- The harness pin is `@deepseek-ai/dsh@0.2.2-rc.1`. The same string is copied in `packages/lab/install-lab.sh`, `packages/lab/requirements.sh`, `docs/how-to/zed-dsh.md`, `docs/how-to/status-jarvis-dsh.md`, `docs/product/harness.md`, and the root README.
- [ADR 0003](../../decisions/0003-the-agent-loop-is-upstream-deepseek-harness-pinned-as-a-dsh-profile-acp-without-fork.md) keeps the harness upstream and pinned. The pin is allowed to move. The copies make a move slow, so the lab stays on an old preview.
- [ADR 0002](../../decisions/0002-the-ide-shell-is-upstream-zed-pulled-as-a-pinned-release-without-fork.md) says Zed is a pinned upstream release. The installer only checks that `zed` or `zeditor` exists. [docs/how-to/zed-dsh.md](../../how-to/zed-dsh.md) records `zeditor` 1.28.1 as the version on this machine. There is no bump path.
- [ADR 0023](../../decisions/0023-the-model-list-lives-in-models-yml.md) already puts the shipped list in `packages/lab/models.yml`. `make lab-models` and `cardine-lab models update` regenerate `~/.dsh/shared/models.patch.yml`. The generator keeps ids that were added by hand to the patch. A user who installed from npm still has to edit a file inside the package, and the next package upgrade can overwrite that edit.

## Scope

- **In:**
  - One pin file in `packages/lab/` for the DSH npm version and the Zed version the lab expects.
  - Install, requirements, status, and doctor read that file. Docs that name the pin point at it.
  - A bump command that writes the new pin, runs the existing lab checks, and leaves a lab package ready to tag (`lab-vX.Y.Z`).
  - The same bump path for Zed: record the version, check the installed binary, document how to move the pin.
  - A user-local model list (for example `~/.dsh/models.yml` or `~/.config/cardine/models.yml`) that `cardine-lab models update` merges on top of the shipped `models.yml`. Adding a model there survives a package upgrade.
- **Out of scope:**
  - Forking Zed or DeepSeek Harness.
  - Auto-upgrading to latest on every install.
  - Choosing a provider other than the one in `models.yml` (DeepInfra today).
  - Bumping the pin in this spec. This item builds the path; a later change uses it.

## Interfaces

- Modules and files: `packages/lab/install-lab.sh`, `packages/lab/requirements.sh`, `packages/lab/models.yml`, `packages/lab/scripts/update-models-patch.sh`, `packages/lab/bin/cardine-lab`, `packages/lab/package.json`, `docs/how-to/zed-dsh.md`
- Interface that changes: one pin file; `cardine-lab models update` also reads the user-local list; a bump command for harness and Zed
- Seams touched: lab package → host `dsh` / Zed / `~/.dsh/shared/models.patch.yml`
- Example to follow: `packages/lab/models.yml` as the single source for models ([ADR 0023](../../decisions/0023-the-model-list-lives-in-models-yml.md))

## Slices (each testable on its own, one session, through the whole stack)

1. Pin file holds the current DSH version `0.2.2-rc.1` and the Zed version the lab documents. `install-lab.sh` and `requirements.sh` read it. No second copy of those versions in those scripts.
2. `cardine-lab` (and a `make` target) bumps the DSH pin, reinstalls that version, and runs `requirements` plus the sandbox checks. Same shape for Zed: write the new expected version and check `zed --version` / `zeditor --version`.
3. Docs that currently paste `0.2.2-rc.1` or `1.28.1` link to the pin file. The lab changelog and `lab-v*` tag stay the release record ([VERSIONING.md](../../packages/VERSIONING.md)).
4. User-local models: `cardine-lab models add <id>` (or an edit of the local file) plus `cardine-lab models update` writes the merged patch. A reinstall of `@lennaertds/cardine-lab` keeps the local ids.

## Acceptance

- [ ] `rg 0.2.2-rc.1 packages/lab` hits only the pin file (and the changelog history)
- [ ] Changing the pin file and running install or requirements is enough to demand the new `dsh` version
- [ ] Zed has a recorded expected version, and the bump command updates that record
- [ ] A user can add a model without editing files inside the npm package, and the id is still present after `cardine-lab models update` following a package reinstall
- [ ] The product rules / RULES this touches still apply (not weakened): upstream, no fork, own API keys
- [ ] `make check` green

## Changed

- 2026-12-29: spec opened. The README names the DSH pin; the copies of that pin, the missing Zed pin, and models that live only in the package are the reason.


<!-- cardine-review-start -->
## Review

- **PR:** #33
- **Verdict:** REJECTED
- **Blocking:**

## Findings
- `README.md` (the `cardine`/`@lennaertds/cardine-lab` version table): the README now states `cardine` 1.0.1 and `@lennaertds/cardine-lab` 0.8.0, but the diff does not show `packages/structure/package.json` or `packages/lab/package.json` being bumped. The README claims these versions; if the manifests still say 1.0.0 and 0.7.0, the README is wrong. The diff shows the README change but not the manifest change, so this is a claim the diff does not support.
<!-- cardine-review-end -->
