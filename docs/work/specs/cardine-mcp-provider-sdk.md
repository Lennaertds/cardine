# Spec — @cardine/mcp-provider SDK

> **Role:** a TypeScript SDK for building production-grade MCP servers with built-in OAuth 2.1, sampling, rate limiting, audit logging, and middleware pipeline.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Why this is a spec:** the official MCP SDKs are minimal — no OAuth helper, no sampling standard, no rate limiting, no audit. Companies building MCP servers (like Saply) need these features out of the box.

## Goal

A company building an MCP server can install `@cardine/mcp-provider` and get OAuth, sampling, rate limiting, and audit logging with 3 lines of config — instead of building each from scratch.

## Problem

- MCP spec defines Sampling but no SDK implements it as a first-class citizen
- OAuth 2.1 + Streamable HTTP requires significant boilerplate
- Rate limiting needs to be re-implemented per server
- Audit logging is an afterthought in every MCP server
- No standard middleware pattern exists (compose guards, loggers, caches)

## SDK features

| Feature | What it does |
|---------|-------------|
| OAuth 2.1 middleware | Out-of-the-box auth for Streamable HTTP |
| Sampling | First-class support for server-initiated LLM calls — server asks client to run inference |
| Rate limiter | Decorator-based per-tool quotas (calls/min, tokens/min) |
| Audit logger | Structured JSONL logging per tool call |
| Middleware pipeline | Compose guards, loggers, rate limiters, caches |
| OpenAPI → MCP | Generate MCP server from OpenAPI 3.x spec |
| Tool schema validation | Auto-validate parameters against JSON Schema |
| Health endpoint | Built-in `GET /health` for gateways/load balancers |

## Example usage

```typescript
import { MCPServer, oauth, rateLimit, audit } from '@cardine/mcp-provider';

const server = new MCPServer({
  transport: 'streamable-http',
  port: 3100,
  middleware: [
    audit({ output: './audit.jsonl' }),
    oauth({ provider: 'auth0', audience: 'https://api.saply.com' }),
    rateLimit({ tools: { 'search_consultants': 10 } }), // 10 calls/min
  ],
});

server.tool('search_consultants', {
  description: 'Find consultants matching skills and availability',
  parameters: z.object({ skills: z.array(z.string()), availability_date: z.string() }),
  handler: async (params, ctx) => {
    // ctx.auth, ctx.rateLimit, ctx.audit are populated by middleware
    return { consultants: await db.search(params) };
  },
});

server.listen();
```

## Interfaces

- Package: `@cardine/mcp-provider` on npm
- Language: TypeScript
- Minimum Node: 20+
- MCP spec version: latest (2025)
- Also: Python version if there's demand (v2)

## Dependencies

- MCP spec knowledge from `mcp-server-eigen-schrijven` (learning spec)
- `@modelcontextprotocol/sdk` (or custom — depends on quality assessment)
- Zod or similar for parameter validation

## Acceptance

- [ ] `npm create @cardine/mcp-provider my-server` scaffolds a working MCP server
- [ ] The scaffolded server has OAuth, rate limiting, and audit logging working
- [ ] Sampling works: server can request an LLM completion from the client
- [ ] `make check` stays green

## Deliberately later

| Extension | Why later |
|-----------|-----------|
| Python SDK | TypeScript first; Python if there's demand |
| OpenAPI → MCP codegen | Needs OpenAPI 3.x parser — big feature |
| Web UI for server config | CLI config is enough for v1 |