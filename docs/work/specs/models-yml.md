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
- **Transcript:** docs/work/reviews/2026-12-17T09-46-49Z-pr29.md
- **Blocking:**

## Findings
- `packages/lab/scripts/update-models-patch.py` line 30: `read_existing_patch` calls `ef.seek(0)` and `ef.tell()` on a file opened in text mode for iteration, then re-reads with `ef.readline()` after `ef.tell()` — mixing iteration and `tell()`/`seek()` on a text-mode file raises `OSError: telling position disabled by next() call` in CPython, so the preservation of manual extras fails on any existing patch. The `except OSError` swallows it, so manual extras are silently dropped instead of preserved as the docstring and `models.yml` comment promise.
- `packages/lab/scripts/update-models-patch.py` line 30: the `except OSError` around the whole read is documented as "Read-only cage: can't read ~/.dsh", but it also catches the `tell()`/`seek()` failure above and any parse error, so a real read failure and a logic bug are indistinguishable and both silently yield "no extras".
- `packages/lab/install-lab.sh` line 615: the script now unconditionally prints `green "  ✓ $SHARED_MODELS regenerated from models.yml"` after calling `update-models-patch.sh`, but the Python script exits 0 after writing to `/tmp` when the target is read-only (cage), so the install reports the patch as regenerated at `$SHARED_MODELS` when it was not written there.
<!-- cardine-review-end -->
