# Spec — root-readme

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `docs/root-readme`
- **Status:** in progress — open as [#33](https://github.com/Lennaertds/cardine/pull/33)
- **Type:** docs
- **Area:** docs
- **Priority:** P2

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

Rewrite the root `README.md` so a recruiter can read the story in under a minute, and an engineer can then inspect architecture, packages, measurement status, sandboxing, and verified commands.

## Scope

- **In:** root `README.md` only. Facts taken from the current tree: package versions, lab pin, measurement docs, cage behaviour, and the open goals on the backlog.
- **Out of scope:** package READMEs, kit files, measurement protocol, tokenlogger, eval scripts.

## Interfaces

- Modules and files: `README.md`
- Interface that changes: none
- Seams touched: none
- Example to follow: the previous root README, with outdated versions and cage notes corrected

## Slices (each testable on its own, one session, through the whole stack)

1. Story and vision at the top; technical deep dive below.
2. `make links` green.

## Acceptance

- [x] Top half covers tagline, why, name, goal, and stays jargon-light
- [x] Bottom half matches the tree: `cardine` 1.0.1, `@lennaertds/cardine-lab` 0.8.0, no invented benchmark results
- [x] Existing valid links (docs map, AGENTS.md, LICENSE, package changelogs) remain
- [x] README relative links resolve
- [x] `make links` green

## Status

README rewritten. The five thesis steps stay open; the rest of the roadmap sits in a details block. The stale backlog row for `coding-score` (spec already removed after merge) is gone so `make links` can pass.

## Changed

- 2026-12-29: spec opened for the root README rewrite.
- 2026-12-29: Goals section added from the backlog and open specs. Thesis first, then lab and MCP work beside it.
- 2026-12-29: Next-to-the-thesis list expanded to most open backlog and spec items.
- 2026-12-29: Quick start no longer reads as if the lab package depends on Node; Node is a host runtime for DSH.
- 2026-12-29: Next-to-the-thesis list folded into a details block so the five thesis steps stay in view.
- 2026-12-29: Version numbers in the README now point at the package manifests already on main (PR #33 review).


<!-- cardine-review-start -->
## Review

- **PR:** #33
- **Verdict:** REJECTED
- **Blocking:**

## Findings
- `README.md` (the `cardine`/`@lennaertds/cardine-lab` version table): the README now states `cardine` 1.0.1 and `@lennaertds/cardine-lab` 0.8.0, but the diff does not show `packages/structure/package.json` or `packages/lab/package.json` being bumped. The README claims these versions; if the manifests still say 1.0.0 and 0.7.0, the README is wrong. The diff shows the README change but not the manifest change, so this is a claim the diff does not support.
<!-- cardine-review-end -->
