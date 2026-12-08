# Spec — MCP server for structure and documentation

> **Role:** an MCP server that lets the agent search project structure (`standard/`, `kit/`, `docs/`, `sjablonen/`) with knowledge of the rules — so the agent does not have to guess which file belongs to which rule.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Context:** part of the MCP roadmap ([mcp-roadmap.md](../../../bron/fundament/agents/mcp-roadmap.md)) — phase 3 (first real servers)
- **Why this is a spec:** I do not yet know exactly what the agent needs — this explores the interface.

## Goal

The agent can get the right project-structure fragment in one MCP call, with context of which rules apply. No `grep` tour through 20 files.

## What it delivers

- Fewer tokens per turn (no repeated file reads for structure questions).
- Fewer errors (the agent finds the right rule without guessing).
- First custom MCP server beyond jarvis — learning experience.

## Scope

- **In:** an MCP server (TypeScript or Python) that indexes `standard/`, `kit/`, `docs/`, `sjablonen/` by frontmatter/heading structure.
- **Tools:** `get_rule(<topic>)`, `get_slice(<path>)`, `search_structure(<query>)`.
- **Source:** the existing Markdown files — no duplicate index.
- **Out:** no changes to the existing documentation; the MCP server is a read-only layer on top.

## Interfaces

- File: `packages/lab/mcp-structure-server/` (or `packages/mcp/` — TBD).
- Mount in DSH profile next to jarvis.
- Tools (preliminary design):
  - `get_rule(topic: string)` → relevant rules from `standard/` and `kit/`.
  - `get_slice(path: string)` → the `##` section of a file.
  - `search_structure(query: string)` → search docs + structure.
- Protocol: MCP (JSON-RPC over stdio), same as jarvis.

## Open questions

1. TypeScript (MCP SDK) or Python (fast MCP)? — TypeScript fits the rest of the tooling, but Python is faster for text processing.
2. How to determine which files count as "structure"? — Fixed list, or `# > **Role:**` detection?
3. Should it also cover `bron/`? — No, that's knowledge, not structure.
4. Cache / re-indexing? — Initially at server start; later fs-events.

## Acceptance

- [ ] `make mcp-structure` starts the server and shows `ListToolsRequest` in the logs.
- [ ] Agent can call `get_rule("skelet")` and gets the right rules from `skelet.md`.
- [ ] `make check` stays green.