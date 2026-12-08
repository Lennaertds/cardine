# Spec — cardine-mcp-gateway

> **Role:** an MCP proxy that aggregates multiple backend MCP servers behind one entry point, with dynamic tool routing, auth, audit logging, rate limiting, and health checks.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Why this is a spec:** this is the first product-ready MCP component — fills the #1 enterprise gap (tool selection at scale). Needs design before coding.

## Goal

A team running 10+ MCP servers connects them all through one gateway. The model sees one server with a curated tool list. The gateway handles routing, auth, logging, and rate limiting. Companies like Saply use this to offer MCP access to their customers without exposing every internal server directly.

## Problem

- 50+ flat tools → context bloat, model selects wrong tool
- Each MCP server has its own auth (or none)
- No central audit trail of tool calls
- No cost attribution per server/tool
- One dead server breaks the whole toolset

## Features

| Priority | Feature | What it does |
|----------|---------|-------------|
| P0 | Tool aggregation | Exposes tools from N backend servers as one tool list |
| P0 | Dynamic tool routing | RAG over tool descriptions to select the right backend (inspired by RAG-MCP 2505.03275, ToolACE-MCP 2601.08276) |
| P0 | Auth proxy | OAuth 2.1 for each backend, single point of credential management |
| P1 | Audit logging | Every tool call logged: who, what, when, result, latency |
| P1 | Rate limiting | Per-server/per-user quotas to prevent token bloat |
| P1 | Health checks | Detect dead servers, circuit breaker pattern |
| P2 | Tool schema caching | Avoid re-fetching `tools/list` on every connection |
| P2 | Cost tracking | Track tokens per tool per session for billing |

## Architecture (sketch)

```
Client (DSH/Claude) ──MCP──► cardine-mcp-gateway
                                     │
                          ┌──────────┼──────────┐
                          ▼          ▼          ▼
                     MCP Svr A   MCP Svr B   MCP Svr C
                     (internal)  (Saply)     (GitHub)
```

The gateway itself is an MCP server (speaks MCP to the client). Internally it calls other MCP servers. Each backend has a registration entry with: URL, auth method, rate limit, tool prefix.

## Interfaces

- File: `packages/lab/cardine-mcp-gateway/`
- Language: TypeScript (aligns with DSH ecosystem)
- Transport: Streamable HTTP (for remote backends) + stdio (for local)
- Config: YAML file listing backend MCP servers
- Tool namespace: `gateway__<server>__<tool>` to avoid collisions

## Dependencies

- Existing cardine components: `cardine-bwrap` (sandbox for local servers), `cardine-slice-check` (middleware pattern)
- NPM: `@modelcontextprotocol/sdk` or custom stdio handling
- Auth: simple OAuth 2.1 client library

## Acceptance

- [ ] Gateway starts and exposes tools from 2+ backend MCP servers
- [ ] Model can call a tool and the gateway routes it to the right backend
- [ ] Audit log written to `data/runtime/mcp-gateway/` as JSONL
- [ ] A dead backend is detected and excluded (circuit breaker)
- [ ] `make check` stays green

## Deliberately later

| Extension | Why later |
|-----------|-----------|
| OAuth 2.1 web flow for remote servers | Local/SaaS only first; full OAuth needs a browser redirect |
| Web UI for gateway admin | CLI config is enough for v1 |
| Semantic tool routing (embeddings) | Lexical RAG over descriptions first; embeddings if needed |