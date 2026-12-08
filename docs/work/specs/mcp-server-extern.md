# Spec — MCP server for external systems

> **Role:** which external systems deserve an MCP server, and whether we write our own or use existing ones. An exploration before implementation.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** exploration · no code yet
- **Context:** part of the MCP roadmap ([mcp-roadmap.md](../../../bron/fundament/agents/mcp-roadmap.md)) — phase 3 (first real servers)
- **Why this is a spec:** I want to know *which* external systems are relevant to my workflow and whether MCP servers already exist for them.

## Goal

The agent can query live data from external systems via MCP, without me switching tools manually. These are systems I consult during development.

## Candidate external systems

### High priority (direct dev workflow)

| System | What the agent can do | Existing MCP server? |
|--------|-----------------------|----------------------|
| **GitHub** | query issues/PRs, CI status, clone/update repos | Yes (e.g. `github-mcp-server`, `@modelcontextprotocol/server-github`) |
| **DeepInfra / API provider** | check model status, quota, account info | No — write ourselves (simple: curl + token) |
| **Arch Linux AUR / pacman** | search packages, check update status | No — write ourselves (small wrapper around `pacman` / AUR-RPC) |

### Medium priority (occasional)

| System | What the agent can do | Existing MCP server? |
|--------|-----------------------|----------------------|
| **Hugging Face Papers** | query trending papers by topic | Yes, or via API wrapper |
| **arXiv** | search papers by query | Yes (`arxiv-mcp-server`) |
| **Notion / Obsidian** | read notes for context | Yes, but often read-only limited |

### Low priority (not now)

- **Jira / Linear** — not in use.
- **Slack / Discord** — no dev context.
- **Docker Hub / container registry** — not in the current stack.

## Proposal

1. **GitHub** — use an existing server. Evaluate if it fits my workflow (issues/PRs in the cardine repo).
2. **DeepInfra status** — write ourselves, ~20 lines. First MCP server I fully write myself.
3. **Arch Linux packages** — write ourselves as an experiment; useful for `make install-lab` diagnostics.
4. **HuggingFace / arXiv** — later, only after the bachelorproef needs to load papers automatically.

## Interfaces

- Files: per server a subdirectory in `packages/lab/mcp-extern/` or `packages/mcp/`.
- Mount in DSH profile next to jarvis and the structure server.
- Per server: `mcp__extern__<name>__<tool>` in the tool namespace.

## Acceptance

- [ ] At least 1 external MCP server working in the DSH profile.
- [ ] Agent can call `mcp__extern__deepinfra__status` and gets a readable response.
- [ ] `make check` stays green (external servers are not started during `make check`).