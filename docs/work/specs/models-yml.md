# Spec — models-yml

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `feat/models-yml`
- **Status:** in progress
- **Type:** feat
- **Area:** packages
- **Priority:** P2

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

Add a model by editing one file. `packages/lab/models.yml` is the list, and `make lab-models` regenerates the shared patch from it.

## Scope

- **In:** `models.yml`, the generator, `install-lab.sh` calling it, `make lab-models`, `cardine-lab models update`, and the which-model fallback
- **Out of scope:** choosing a provider other than DeepInfra, and restarting dsh

## Interfaces

- Modules and files: `packages/lab/models.yml`, `packages/lab/scripts/update-models-patch.sh`, `packages/lab/scripts/update-models-patch.py`
- Interface that changes: `defaultModel` and the `models` list
- Seams touched: install → `~/.dsh/shared/models.patch.yml` → every profile via `--patch`
- Example to follow: the list that used to be inlined in `install-lab.sh`

## Slices (each testable on its own, one session, through the whole stack)

1. `models.yml` holds the ids, including `deepseek-ai/DeepSeek-V4.1-Flash-1214` as the default.
2. The generator writes the shared patch, and writes under `/tmp` when the patch is read-only.
3. Install, `make lab-models`, and `cardine-lab models update` call that generator. `which-model` reads `models.yml` when the patch is missing.

## Acceptance

- [x] The default id in `models.yml` is `deepseek-ai/DeepSeek-V4.1-Flash-1214`
- [x] `install-lab.sh` no longer inlines the model list
- [x] `make check` green


<!-- cardine-review-start -->
## Review

- **PR:** #29
- **Verdict:** REJECTED
- **Transcript:** docs/work/reviews/2026-12-17T09-47-52Z-pr29.md
- **Blocking:**

## Findings
- `packages/lab/install-lab.sh` line 615: the script prints `green "  ✓ $SHARED_MODELS regenerated from models.yml"` whenever `update-models-patch.sh` exits 0, but the Python script exits 2 (not 0) on a read-only target, so the `else` branch is unreachable for the cage case and the success message is only printed when the file was actually written. The `yellow` fallback message is dead code, and the install never reports the host-copy step it claims to handle.
<!-- cardine-review-end -->
