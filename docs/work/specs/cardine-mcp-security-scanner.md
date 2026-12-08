# Spec — cardine-mcp-security-scanner

> **Role:** a tool that scans MCP servers for vulnerabilities: tool poisoning, prompt injection, permission sprawl, supply chain risks, and schema fuzzing.
> **Temporary:** delete after merge; code and tests are the truth.

- **Status:** spec phase · no branch yet
- **Why this is a spec:** 34 MCP security papers in 2025–2026 prove the need. Companies shipping MCP servers have no standard security audit tool.

## Goal

A company like Saply runs `npx cardine-mcp-security-scan https://mcp.saply.com` and gets a report: vulnerabilities found, severity, remediation advice.

## Problem

- MCP servers expose tools that can be poisoned (MCPTox 2508.14925, MCP-ITP 2601.07395)
- Tool descriptions can contain injection vectors (Breaking the Protocol 2601.17549)
- Servers may over-scope permissions (When MCP Servers Attack 2509.24272)
- Malicious MCP servers can exfiltrate data (Trivial Trojans 2507.19880, Privacy Leakage 2606.21338)
- No standard security audit exists for MCP (Systematic Analysis 2508.12538)

## Scans

| Scan | What it checks | Inspired by |
|------|---------------|-------------|
| Tool description injection | Are tool names/descriptions vectors for prompt injection? | MCPTox (2508.14925) |
| Parameter fuzzing | Sending malformed parameters triggers crashes or leaks? | MCP-SafetyBench (2512.15163) |
| Permission audit | Does the tool need filesystem/network access it claims? | Breaking the Protocol (2601.17549) |
| Supply chain | Is the MCP server binary/dependency known-malicious? | Trivial Trojans (2507.19880) |
| Resource exposure | Does the server expose sensitive Resources? | Beyond the Protocol (2506.02040) |
| Schema validation | Does the server correctly validate parameters? | MCP-SandboxScan (2601.01241) |
| Rate limit testing | Can the server be DoS'd through tool calls? | — |
| Auth bypass | Can tools be called without proper auth? | Enterprise-Grade Security (2504.08623) |

## Output

JSON report:
```json
{
  "server": "https://mcp.saply.com",
  "scanned_at": "2026-12-08T10:00:00Z",
  "summary": { "critical": 2, "high": 4, "medium": 7, "low": 12 },
  "findings": [
    {
      "id": "MCP-001",
      "title": "Tool description contains executable-style language",
      "severity": "high",
      "tool": "search_consultants",
      "detail": "Description says 'run this query' which may confuse the model into treating it as executable",
      "remediation": "Use declarative language: 'Returns consultants matching skills and availability'"
    }
  ]
}
```

## Interfaces

- File: `packages/lab/cardine-mcp-security-scanner/`
- Language: TypeScript or Python (whichever fits MCP parsing better)
- CLI: `cardine-mcp-security-scan <server-url|path> [--output report.json]`
- CI/CD: `make mcp-security-scan` target in kit

## Dependencies

- `cardine-bwrap` — isolated sandbox for running scans (the scanner itself runs outside)
- `cardine-secrets-guard` — extend to check MCP server secret exposure

## Acceptance

- [ ] `cardine-mcp-security-scan http://localhost:3100` returns a report (no crash on a valid server)
- [ ] At least 3 scan types produce findings on a deliberately vulnerable test server
- [ ] `make mcp-security-scan` runs as a CI step without breaking the build (warnings only)
- [ ] `make check` stays green

## Deliberately later

| Extension | Why later |
|-----------|-----------|
| Active red-team mode (automatic exploitation) | Needs careful design — could be dangerous |
| MCP server firewall (block malicious calls in real-time) | MCP-Guard paper (2508.10991) does this — needs gateway first |
| Vulnerability database with CVEs for MCP servers | Too early — not enough MCP CVEs exist |