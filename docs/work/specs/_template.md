# Spec — <slug>

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.

- **Item:** [BACKLOG.md](../BACKLOG.md) · branch `feat/<slug>`
- **Status:** open | in progress | done (→ remove)
- **Type:** feat | fix | docs | refactor | chore
- **Area:** harness | packages | kit | research | docs
- **Priority:** P0 | P1 | P2 | P3

Priority is not the type and not the area. P0: the cage, the key, or `make check` on `main` is broken now. P1: blocks the current goal. P2: the next real piece of work. P3: real, not now. See [docs/how-to/work.md](../../how-to/work.md).

## Goal

<What the user will be able to do shortly, and why. One or two sentences.>

## Scope

- **In:** <…>
- **Out of scope:** <explicitly what not, including what seems obvious>

## Interfaces

- Modules and files: `<path>`, `<path>`
- Interface that changes: <signature, endpoint, schema>
- Seams touched: <web→api, api→db, … — see ARCHITECTURE.md § Seams>
- Example to follow: `<path/to/similar/feature>`

## Slices (each testable on its own, one session, through the whole stack)

1. <Thinnest working version>
2. <Extension>
3. <Edge cases>

## Acceptance

- [ ] <Test or command that proves it works — intent, not only "green">
- [ ] The product rules / RULES this touches still apply (not weakened)
- [ ] `make check` green
