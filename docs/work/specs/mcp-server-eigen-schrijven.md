# Spec — Write a minimal MCP server from scratch (learning goal)

> **Role:** a minimal MCP server built entirely without a SDK to understand the protocol — a learning exercise.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Context:** part of the MCP roadmap ([mcp-roadmap.md](../../../bron/fundament/agents/mcp-roadmap.md)) — phase 2 (protocol depth)
- **Why this is a spec:** it is a learning task, not a product feature. The knowledge feeds into the other MCP servers.

## Goal

Understand the MCP protocol (JSON-RPC over stdio) by implementing one. The server does something trivial — e.g. the current time and a random joke — so the focus is on the protocol, not the business logic.

## Scope

- **In:** one MCP server in < 100 lines, no SDK, using an existing MCP client (DSH) for testing.
- **Tools:** `hello()` (returns "Hello, this is my own MCP server"), `time()` (returns current time in NL timezone), `joke()` (returns a dry programmer joke).
- **Out:** no production robustness, no tests (except manual), no CI.
- **Out:** no changes to DSH or other servers.

## Implementation ideas

- **Language:** TypeScript (without SDK) or Python (standard library only). TypeScript has `node:process` for stdio, Python has `sys.stdin`/`sys.stdout` — both are equally simple.
- **Protocol:** `{"jsonrpc": "2.0", "method": "tools/list", "id": 1}` → `{"jsonrpc": "2.0", "id": 1, "result": {"tools": [...]}}`.
- **Lifecycle:** `initialize` → `tools/list` → `tools/call` → ... → shutdown on stdin close.

## Learning goals

1. Understand what DSH expects on the other side of stdio.
2. Understand how tool descriptions, parameters and errors flow over the protocol.
3. Be able to evaluate an existing MCP SDK for quality afterwards.

## Acceptance

- [ ] `echo '{"jsonrpc":"2.0","method":"tools/list","id":1}' | node server.js` returns a valid response.
- [ ] Server runs under DSH's MCP client and tools are visible to the agent.
- [ ] `--help` or `--version` flag works.