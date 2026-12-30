# Spec — icm-architect

> **Role:** park the ICM kit remainder after the study. Temporary: delete after the merge that lands the kit change; until then this file is the plan.
> **Not here:** the transfer analysis ([bron/icm-brug.md](../../../bron/icm-brug.md)), the paper ([§473](../../../bron/bronnen.md)).

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `docs/icm-park-remainder`
- **Status:** parked
- **Type:** docs
- **Area:** kit
- **Priority:** P3

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

Keep the ICM study on record and park the kit work that is still missing, so a later kit change can start from this spec instead of from the inbox. The source is [RinDig/icm-architect](https://github.com/RinDig/icm-architect.git).

## What is true now

The study is done. [bron/icm-brug.md](../../../bron/icm-brug.md) compares ICM with Cardine. §473 holds the paper.

Already in Cardine, partly before ICM:

- Small `AGENTS.md` as router (ICM L0).
- Fixed skeleton tree; `docs/` split by topic.
- `make check` at repo level.
- Work via `docs/work/specs/` and the backlog, not numbered `01_` folders as the default.
- Two readers, one truth, in [bron/principes.md](../../../bron/principes.md).
- Profiles `app`, `research`, `studie`, `schoolwerk` (P29). `app` stays one profile; stacks choose website, data, or fullstack.

Cardine differs on purpose: software projects are not linear content pipelines, so numbered stage folders are not the default layout.

## Scope

- **In (when unparked):** the bridge candidates that are still absent from `standard/`, `sjablonen/`, and `kit/`:
  1. Optional stage-contract template (Inputs / Process / Outputs / Check) in `sjablonen/`.
  2. Factory vs product per profile in `standard/profielen.md`.
  3. A "Do NOT load" rule for `AGENTS.md`.
  4. Optional `stages/` module with `01_<name>/`, `02_<name>/` for projects that do have a fixed order.
  5. Per-step checks that write `pass` / `fail`.
  6. A generic `make new-item` that copies a template (today only `make spec`).
  7. Human vs agent columns on the skeleton and per-file standard.
  8. A comment guideline: the *why* next to the code (P6).
  9. Per-profile human checks (P18 / P19).
- **Out of scope:**
  - Agent personalities per layer, and a communication window between layer-agents (inbox group on specialised agents; ICM does not define those).
  - Changing the default tree to numbered ICM folders.
  - Kit edits in this parked slice. A kit change waits for the three-place rule and an explicit yes.
  - Inbox notes that already live in principles or ADRs.

## Interfaces

- Modules and files: `docs/work/specs/icm-architect.md`, `docs/work/BACKLOG.md`, `bron/icm-brug.md`
- Interface that changes: none until unparked
- Seams touched: none
- Example to follow: [bron/icm-brug.md](../../../bron/icm-brug.md) § Brug-kandidaten

## Slices (when unparked)

1. Short-term templates and standard lines (candidates 1–3).
2. Optional stages module and per-step check (candidates 4–5).
3. The remaining standard and comment guideline (candidates 6–9).

## Acceptance

- [ ] This spec names what the study found and what stays parked
- [ ] BACKLOG lists the item under Parked
- [ ] No kit, standard, or sjablonen file changes in the parking slice
- [ ] `make check` green

## Waiting on

The bachelorproef, and an explicit yes before any kit change.
