# Spec — MCP Enterprise Template (kit)

> **Role:** extend the kit MCP template from solo-dev to enterprise: production server, gateway, security scan, documentation standards, and adoption guide.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Why this is a spec:** companies want to adopt MCP but have no standard starting point. The kit's solo-dev template ([mcp-server-kit-sjabloon.md](mcp-server-kit-sjabloon.md)) needs enterprise extensions.

## Goal

A company evaluating MCP can clone the cardine kit, run `make new --with-mcp-enterprise`, and get a production-ready MCP server with auth, logging, security scanning, and deployment scripts.

## What the enterprise template adds beyond the solo template

The solo template (`kit/mcp/example-server.ts`) is a learning tool. The enterprise template adds production features.

| Component | Solo (exists as spec) | Enterprise (this spec) |
|-----------|----------------------|----------------------|
| Server | `example-server.ts` (hello + time) | `provider-server.ts` with auth + logging + rate limiting |
| Gateway | — | `gateway.ts` routing to multiple backends |
| Security | — | `security-scan.sh` CI/CD integration |
| AGENTS.md | Basic tool names | Tool docs standard, usage guidelines, examples |
| Makefile | `make mcp-start` + `make mcp-test` | `make mcp-deploy`, `make mcp-scan`, `make mcp-logs` |
| Docs | — | `docs/mcp-adoption.md` — how to start with MCP |
| CI/CD | — | GitHub Actions template for MCP deployment |

## Enterprise components

### provider-server.ts

Based on `@cardine/mcp-provider` SDK (see [cardine-mcp-provider-sdk.md](cardine-mcp-provider-sdk.md)). Includes:
- OAuth 2.1 via environment variables
- Audit logging to structured file
- Rate limiting per tool
- Health endpoint for gateways

### gateway.ts (optional, included when --with-gateway)

Routes to multiple backend MCP servers (see [cardine-mcp-gateway.md](cardine-mcp-gateway.md)).

### security-scan.sh

Runs `cardine-mcp-security-scanner` against the deployed server (see [cardine-mcp-security-scanner.md](cardine-mcp-security-scanner.md)).

### AGENTS.md fragment

```markdown
## MCP Tools

This project exposes MCP tools via the provider server. The agent can call:

| Tool | What it does | Parameters |
|------|-------------|------------|
| `search_consultants` | Find consultants matching criteria | `skills: string[]`, `availability: date` |
| `match_rfp_to_bench` | Match RFP to existing proposals | `rfp_text: string` |

Guidelines:
- Call these tools when asked about consultant availability or RFP matching
- Do NOT call these tools for general knowledge questions
- Rate limit: max 10 calls/min per tool
```

### docs/mcp-adoption.md

Guide covering:
- When to use MCP (and when not — anti-patterns from mcp-use-cases.md §15)
- MCP Consumer vs Provider: which role are you?
- Security checklist before deploying an MCP server
- How to choose between stdio and Streamable HTTP
- How to name tools (convention)
- How to write good tool descriptions (anti-injection)

## Interfaces

- Three-place rule (P10):
  - `standard/mcp-enterprise.md` — rules for enterprise MCP adoption
  - `sjablonen/mcp-enterprise.md` — fill-in guide for enterprise teams
  - `kit/mcp-enterprise/` — template files
- Makefile: `make new --with-mcp-enterprise` or `make new --with-mcp-enterprise --with-gateway`

## Acceptance

- [ ] `make new DIR=/tmp/mcp-ent-test --with-mcp-enterprise` produces a directory with matching files
- [ ] `cd /tmp/mcp-ent-test && make mcp-start` starts a server with auth + logging
- [ ] `cd /tmp/mcp-ent-test && make mcp-scan` runs the security scanner (or explains it's not installed)
- [ ] `make check` in the kit stays green
- [ ] P28 (Deliberately later) filled in

## Deliberately later

| Extension | Why later |
|-----------|-----------|
| Kubernetes deployment manifests | Only when a company asks for k8s |
| Terraform module for MCP infra | Too early — no demand yet |
| Multi-region MCP gateway | Enterprise-scale only |