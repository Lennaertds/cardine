# Spec — coding-score

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `feat/coding-score`
- **Status:** in progress
- **Type:** feat
- **Area:** packages
- **Priority:** P2

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

`make which-model` shows a coding score next to speed and price, so a model can be ranked by how well it codes and not only by how cheap or fast it is.

## Scope

- **In:** fetch the Artificial Analysis Coding Agent Index for the configured models and print it. Put `DeepSeek-V4.1-Flash-1214` with the other Flash models.
- **Out of scope:** changing the default model, and a paid Artificial Analysis key

## Interfaces

- Modules and files: `packages/lab/cardine-which-model.sh`, `packages/lab/cardine-which-model-render.py`
- Interface that changes: each ranked line gains `code N` or `code —`
- Seams touched: public leaderboard page → renderer
- Example to follow: the existing DeepInfra pricing fetch, which fails soft

## Slices (each testable on its own, one session, through the whole stack)

1. Parse `indexScore` and the model short name out of the public coding-agents page. Prefer the DeepSeek Harness row when several agents share a name.
2. Match that name to a configured id. Print the score. Sort each group by the score, then by speed. Keep the daily-driver line on speed and price, and add a line for the highest coding score.
3. A failed fetch leaves the speed and price table intact.

## Acceptance

- [x] A fixture with `indexScore` 0.49 for "DeepSeek V4.1 Flash 1214" matches `deepseek-ai/DeepSeek-V4.1-Flash-1214` as 49
- [x] 1214 is a workhorse, not a thinker
- [x] `make check` green

## Changed

- 2026-12-17: the free models API leaves `artificial_analysis_coding_index` null, and the coding-agents API is Pro. The public leaderboard page embeds `indexScore` (0–1, equal weight on its three benchmarks). That is the score we read.
