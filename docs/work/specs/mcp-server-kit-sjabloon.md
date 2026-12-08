# Spec — MCP server template in the kit

> **Role:** a reusable template in `kit/` so a new project gets an MCP server in one `make` call — the kit user does not start from scratch.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Context:** part of the MCP roadmap ([mcp-roadmap.md](../../../bron/fundament/agents/mcp-roadmap.md)) — phase 6 (distribution); extended by `cardine-mcp-enterprise-template` for enterprise
- **Why this is a spec:** the kit user (not Ventje) has different needs than the lab user. This explores the interface and the value.

## Goal

A developer who runs `cardine new` and starts a project can get a sample MCP server with a flag (`--with-mcp`) — including an `AGENTS.md` instruction, a DSH profile entry and a `make mcp-*` target. No customisation: it is a copyable starting point the user adapts.

## Why would a kit user want this?

| User | Why MCP in the kit? |
|------|---------------------|
| **Solo dev** | Wants a custom tool so the agent talks to their database, API, or deployment environment. The kit saves them figuring out the protocol. |
| **Team** | Consistency: every repo has the same MCP setup, so agents see the same tools across projects. |
| **Hobbyist** | Learning: a working example to experiment with — the best way to understand MCP. |
| **Course / workshop** | The kit as a starting point for a "build your own MCP server" session. |

## What the template contains

| Part | File | Content |
|------|------|---------|
| Server code | `mcp/example-server.ts` | Minimal TypeScript MCP server (no SDK) with 2 tools: `hello` and `time`. |
| Make target | `Makefile` fragment | `make mcp-start` and `make mcp-test` (echo 'tools/list' to stdio). |
| DSH profile patch | `.dsh/profiles/cardine/cordis.patch.yml` example | How to mount `node mcp/example-server.js` in the DSH profile. |
| AGENTS.md instruction | `AGENTS.md` fragment | Tell the agent there are MCP tools and what they are called. |

## Principles

- The template is **an example**, not a production MCP server. The user fills in their own tools.
- The server is **SDK-free** (or minimal SDK) — no hidden dependency that makes the kit heavy.
- The template works **out of the box** after `make new DIR=... --with-mcp`: `node mcp/example-server.js` starts and responds to `tools/list`.
- Three-place rule: `standard/mcp-template.md` (rules), `sjablonen/mcp-server.md` (fill-in guide), `kit/mcp/` (files).

## Interfaces

- **Three places** (P10):
  - `standard/mcp-template.md` — describes what an MCP template in the kit is and when to (not) use it.
  - `sjablonen/mcp-server.md` — fill-in guide: how to adapt the example for your use case.
  - `kit/mcp/` — the example files.
- **Makefile kit:** `make mcp-*` targets (only if `--with-mcp` on `make new`).

## Acceptance

- [ ] `make new DIR=/tmp/mcp-test --with-mcp` produces a directory with `mcp/example-server.ts` and the corresponding `Makefile` fragments.
- [ ] `cd /tmp/mcp-test && make mcp-test` returns a valid MCP `tools/list` response.
- [ ] `make check` in the kit stays green.
- [ ] P28 (Deliberately later) filled in for parts not yet ready.

## Deliberately later

| Extension | Why later | Ask when |
|-----------|-----------|----------|
| Python variant of the template | TypeScript is the primary language; Python variant if needed | A Python user asks for it |
| Sub-agent integration | First get the basic MCP working | The structure server is built and running |
| Test suite for the MCP server | The example server is too small to test | The user builds something larger and asks for a test pattern |