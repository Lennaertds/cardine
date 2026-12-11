# Spec — LLM gateway daemon: call the model without exposing the key

> **Role:** the design document for the LLM gateway daemon — a small host-side
> process that holds the API key, listens on a Unix socket, accepts prompts, and
> returns model responses. The agent inside the cage can use it to run automated
> reviews without ever reading `~/.dsh/.env`.
> **Not here:** what the agent does with the response (the review gate, decision,
> merge) → [reviewer-sibling.md](reviewer-sibling.md); the cage surface →
> [dsh-sandbox.md](../../architecture/dsh-sandbox.md); the existing reviewer
> architecture → [reviewer.md](../../architecture/reviewer.md).

## Status

- **Branch:** `feat/llm-gateway-daemon` (PR #15)
- **State:** the checks that ship are `make review-auto-check` (rate limit,
  secret refusal, one cited diff path). A live model review is a separate
  run of `auto <n>` and is not claimed here.
- **What this replaces:** the manual Zed-sibling reviewer path for automated
  reviews. The sibling path stays as a fallback for humans.

## Problem

The agent cannot start a dsh session — the cage binds `~/.dsh/profiles` read-only
(EROFS) and masks `~/.dsh/.env` to empty. A sibling started by Zed has the key
but needs a human to open it. There is no way for the agent to call the LLM API
without either the human or the key being in the cage.

**The constraint is correct:** the cage must not expose the API key. The solution
is not to weaken the cage but to give the agent a **narrow capability** — a
socket to a daemon that holds the key and does only one thing.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│  Host                                                │
│                                                      │
│  ~/.dsh/.env ──► llm-gateway.service (systemd user)  │
│                   reads ~/.dsh/.env at startup        │
│                   listens on ~/.dsh/run/llm-gateway.sock │
│                   accepts JSON request, returns JSON   │
│                   never exposes the key over the socke │
│                   dies on SIGHUP/SIGTERM              │
│                                                      │
│                   ┌── socket (--ro-bind) ──┐         │
└───────────────────│────────────────────────│─────────┘
                    │                        │
┌───────────────────▼──────────┐ ┌──────────▼────────┐
│  Cage (cardine-bwrap)        │ │  Cage              │
│                              │ │  (same cage)       │
│  Agent session               │ │  Background job    │
│  runs review flow:            │ │  waits for .trans. │
│  1. write .request            │ │  gates + decides   │
│  2. curl --unix-socket        │ │                    │
│     ~/.dsh/run/llm.sock       │ │                    │
│     -d '{"prompt":"..."}'     │ │                    │
│  3. write response to         │ │                    │
│     .transcript               │ │                    │
│  4. gate + decide + merge     │ │                    │
└──────────────────────────────┘ └────────────────────┘
```

### Key property: capability, not credential

The daemon's socket returns **only the model's response text**. The agent's
`curl` receives the LLM output, never the API key. The daemon is a ~60-line
auditable process whose sole job is: read key → listen → accept prompt → call
API → return text. There is no endpoint that returns the key, writes files, or
starts subprocesses.

This is the same pattern as `ssh-agent.sock` (signs without exposing the key)
and `docker.sock` (runs containers without exposing the daemon's state).

## The daemon

### File: `packages/lab/llm-gateway-daemon`

A bash script that:

1. Requires `DEEPSEEK_API_KEY` as a line in `DSH_HOME/.env` (default
   `~/.dsh/.env`). The bash parent does not load the key. Python reads the file.
2. Opens a Unix socket at `~/.dsh/run/llm-gateway.sock` (configurable via
   `$LLM_GATEWAY_SOCKET_DIR`).
3. Accepts one JSON request per connection: `{"prompt": "..."}`.
4. Uses **Python** as the socket listener. It accepts one HTTP request from
   `curl --unix-socket` (or one raw JSON blob) and parses the body itself.
   There is no `--handle` process. Debian's `nc -e` is not used: the help text
   lists `-e` and the binary rejects it.
5. Calls the DeepInfra OpenAI-compatible API with Python `urllib` (`API_URL` is
   `api.deepinfra.com`). The variable is still `DEEPSEEK_API_KEY` because that
   is the name already stored in `~/.dsh/.env`. The key is not a process
   argument. Python builds the JSON payload.
6. Returns the model's response as JSON: `{"text": "..."}` or `{"error": "..."}`.
7. Rejects any request where `prompt` exceeds `MAX_PROMPT_LENGTH` (200k chars).
8. Logs to `~/.local/share/llm-gateway/daemon.log` — only timestamps and
   response sizes, never the key or prompt content.
9. Supports CLI flags: `--install` (copies daemon + service, enables systemd
   unit), `--status`, `--stop`, `--test`.

**Socket protocol:**

```
REQUEST (agent → daemon):
  {"prompt": "<review task, then the PR diff. make check is not in the prompt>"}

RESPONSE (daemon → agent):
  {"text": "<model response — the three-block verdict>"}
  or
  {"error": "<error message>"}
```

**Why a new socket in `~/.dsh/run/`:** `~/.dsh/` is already read-only mounted in
the cage, but sockets can be bound read-only with `--ro-bind`. The parent dir
`~/.dsh/run/` is created by the daemon at startup. The cage binds the socket
file specifically, not the whole `run/` dir — the agent cannot write new sockets
there.

### File: `packages/lab/llm-gateway-daemon.service`

A systemd user service template:

```ini
[Unit]
Description=Cardine LLM gateway daemon — API key holder for automated reviews
Documentation=https://github.com/Lennaertds/cardine/blob/main/docs/work/specs/llm-gateway-daemon.md

[Service]
ExecStart=%h/.local/bin/llm-gateway-daemon
Restart=on-failure
RestartSec=5
Environment=DSH_HOME=%h/.dsh

[Install]
WantedBy=default.target
```

Installed with: `systemctl --user enable --now llm-gateway-daemon`

### What the daemon does NOT do

- **Does not expose the key.** No endpoint returns it. The daemon reads one
  `DEEPSEEK_API_KEY=` line (it does not `source` the file). `curl` gets the
  header from a config file descriptor, so the key is not in `curl`'s argv.
  The cage has its own pid namespace (`--unshare-pid`), so it cannot read the
  host daemon's `/proc`.
- **Does not write files.** The agent writes its own request and transcript
  files — the daemon only returns text over the socket.
- **Does not start dsh, bwrap, or any subprocess beyond `curl`.**
- **Does not accept arbitrary API parameters.** Only `prompt` → model response.
  Model, temperature, max_tokens are hardcoded in the daemon.
- **Does not log the prompt or the key.** Only connection count and response
  size in bytes.

## Changes to the cage

### `packages/lab/cardine-bwrap`

Add socket binding for the LLM gateway when `CARDINE_BWRAP_PROFILE=cardine`:

```bash
# LLM gateway socket — the only way the agent calls the model with the key.
# The daemon runs on the host; the cage gets a read-only bind of the socket,
# exactly like docker.sock and ssh-agent.sock.
LLM_SOCK="${HOME_DIR}/.dsh/run/llm-gateway.sock"
if [[ -S "$LLM_SOCK" ]]; then
  add_dirs "${LLM_SOCK%/*}"
  # Do NOT forward via env — the agent finds the socket by known path, same
  # as docker.sock. The env CARDINE_LLM_SOCKET is reserved for testing.
  args+=(--ro-bind "$LLM_SOCK" "$LLM_SOCK")
fi
```

Also set an env var the agent can check:
```bash
if [[ -S "$LLM_SOCK" ]]; then
  args+=(--setenv CARDINE_LLM_SOCKET "$LLM_SOCK")
fi
```

This goes in the `CARDINE_BWRAP_PROFILE=cardine` block (around line 368 of
`cardine-bwrap`), alongside the existing `~/.config/gh/hosts.yml` and `~/.ssh`
ro binds. The socket is optional — if the daemon is not running, the env var is
unset and the agent falls back to the sibling path.

## Changes to the review flow

### `packages/lab/cardine-review-pr.sh`

New verb: `auto <n> [--dry-run]`

This verb implements the fully automated review:

1. `cmd_request <n>` — writes `tmp/review/pr<n>.request` (same as `start`).
2. Reads `$CARDINE_LLM_SOCKET` (set by the cage when the daemon socket is
   mounted). If unset or the socket is missing, die with "LLM gateway not
   running — use `start` for the sibling path or start the daemon".
3. Builds the full prompt: the request file content + `gh pr diff <n>` + the
   output of `make check` (the host gate data the reviewer needs).
4. Sends the prompt to the gateway socket via `curl --unix-socket`:
   ```bash
   curl -s --unix-socket "$CARDINE_LLM_SOCKET" \
     http://localhost/ -d '{"prompt":"'"$prompt"'"}'
   ```
5. Parses the JSON response — if `"text"`, writes it to
   `tmp/review/pr<n>.transcript`. If `"error"`, dies with the error.
6. Calls `cmd_from_transcript <n>` (existing — gate + decide + act).
7. Exits with the same codes: 0 merged, 3 approved-but-held, 1 rejected, 2
   failed.

The existing `start` verb stays unchanged — it waits for the sibling transcript.
The new `auto` verb replaces the wait entirely: it gets the transcript from the
gateway in seconds.

### `packages/lab/cardine-review-gate.sh`

The gate currently requires ≥3 tool calls (JSON `tool_call` events or `Tool:`
lines). An API call produces neither — the model reads the diff from the prompt,
not from tool calls.

New gate mode: when the source is an automated (API) review, check:

1. **Prompt included the diff?** `auto` writes `tmp/review/pr<n>.request` once.
   That file is a new prompt: automated instructions, `PR number:`, `Base branch:`,
   a one-run token, and `gh pr diff`. It does not include `prompts/pr-reviewer.md`
   or `make check` output. The sibling prompt assumes a shell, and telling this
   reviewer that a missing command is a rejection made every fresh call fail.
   The gate checks `## Findings`, `## Evidence`, `STATUS:`, one diff path cited
   in Evidence, and that same token.
2. **Host `make check`** — runs in the gate, not in the prompt.
3. **No error events** — unchanged.
4. **Exit code.** A clean REJECTED exits 0, so the decision can say the
   reviewer rejected. Exit 1 means the transcript structure failed or `make check` was red.

The gate gets a new flag `--mode auto` that switches to prompt-content validation
instead of tool-call counting. When `--mode auto` is passed:

- Tool-call count check is skipped (it is 0 by design).
- Instead: verify that `## Findings`, `## Evidence`, and `STATUS:` exist, that
  Evidence names at least one path from the diff, and that Evidence repeats
  this run's gate token.
- This is weaker than checking tool calls, but is bounded by the host gate
  (`make check`) and the Decision function: a hallucinated APPROVED still
  needs a green `make check` to merge.

### `review-decision.sh`

No changes. The pure function already handles all verdicts and gate exits.

## The full automated review flow

```
1. Agent commits, creates PR with `gh pr create`
2. Agent runs: cardine-review-pr.sh auto <n> [--dry-run]
   a. Reads the PR diff: gh pr diff <n>
   b. Writes tmp/review/pr<n>.request once, with the new prompt
   c. The gate runs `make check` after the verdict. The prompt does not include it.
   d. Builds a new prompt (not pr-reviewer.md, no earlier transcript):
      automated instructions, this run's gate token
      PR number: <n>
      Repository: <path>
      Base branch: <base>
      ## PR diff
      <gh pr diff output>
   e. Sends prompt to llm-gateway.sock via curl
   f. Writes response to tmp/review/pr<n>.transcript
   g. Runs gate with --mode auto
   h. Runs review-decision.sh
   i. On merge real: gh pr merge --squash --delete-branch
      On REJECTED: gh pr comment with findings
   j. Cleanup: git checkout main, pull, branch -d, fetch --prune
3. Agent reports exit code and result
```

## File manifest

| File | Role | Status |
|------|------|--------|
| `packages/lab/llm-gateway-daemon` | The host daemon — reads key, listens on socket, calls API. Supports `--install`, `--status`, `--stop`, `--test`. Python is the listener and speaks HTTP for `curl --unix-socket`. | New |
| `packages/lab/llm-gateway-daemon.service` | systemd user service template | New |
| `packages/lab/cardine-review-pr.sh` | New verb `auto`, prompt builder `build_auto_prompt` | Modified |
| `packages/lab/cardine-review-gate.sh` | New `--mode auto` flag, validates transcript structure instead of tool calls | Modified |
| `packages/lab/cardine-bwrap` | Socket bind for `llm-gateway.sock`, sets `$CARDINE_LLM_SOCKET` | Modified |
| `packages/lab/install-lab.sh` | Added daemon install instructions to the done message | Modified |
| `docs/work/specs/reviewer-sibling.md` | Add `auto` path, keep sibling as fallback | Modified |
| `docs/architecture/reviewer.md` | Update architecture diagram, add gateway | Modified |
| `docs/architecture/agent-environment.md` | Add gateway socket to visibility table, new section | Modified |
| `AGENTS.md` §Independent review | Update flow, add `auto` verb | Modified |

## Security analysis

| Threat | Mitigation |
|--------|-----------|
| Agent reads the API key | The key is in `~/.dsh/.env` which is masked to empty in the cage. The daemon reads it on the host; the agent only sees the socket. |
| Agent calls arbitrary API endpoints | The socket accepts only `{"prompt": "..."}`. The daemon constructs the API call itself. No endpoint, model, or parameter is configurable from the socket. |
| Key leaks via daemon crash or `ps` | The listener reads `DEEPSEEK_API_KEY` from the env file inside one Python process and calls the API with urllib. The key is not in argv and not in the process environment. On crash the process exits. |
| Socket hijacking | The socket lives at `~/.dsh/run/llm-gateway.sock`. The cage mounts it read-only. A process outside the cage could connect, but that process is on the host and could read `~/.dsh/.env` anyway. |
| Agent sends huge prompts | The daemon rejects prompts longer than `MAX_PROMPT_LENGTH` (200k chars, default). |
| Daemon logs the key | The daemon logs nothing containing `Authorization`, `Bearer`, or the value of the key. Only `connection from <pid>`, `response: <N> bytes`. |
| Agent uses the gateway for non-review purposes | The daemon accepts a prompt only when it contains `PR number:`, `Base branch:` and `## PR diff`, and it refuses known secret shapes. At most 8 successful calls per hour. `auto` puts a new token in that same prompt and tells the model to copy it into Evidence, so the gate can bind the transcript to this request. The token is not a secret. This is a shape check plus the host `make check`. It does not prove the model inspected every line. |

## No-changes

- The sibling path (`start` + human opens Zed) stays unchanged. It is the
  fallback when the daemon is not running or when a human wants to review
  manually.
- The cage's `~/.dsh/.env` mask stays: `--ro-bind "$mask_file"`.
- `review-decision.sh` keeps its existing behaviour. `--mode auto` is opt-in.
  In that mode a clean REJECTED exits 0 from the gate; a failed structure
  check or a red `make check` still exits 1.
- No new secrets, config files, or env vars in the repo. The daemon reads the
  existing `~/.dsh/.env`.

## Deliberately later

| Extension | Why later | Ask when |
|-----------|-----------|----------|
| Multiple gateway instances (one per model) | One model is enough for reviews; the sibling path covers the rest | If the agent needs to call different models from inside the cage |
| Gateway authentication (the socket requires a token) | The socket is already protected by filesystem permissions (600, owned by the user) | If the socket needs to be shared across users |
| Gateway metrics (prompt/response times, error rates) | Not needed yet; `journalctl` covers crash debugging | After the first month of automated reviews |
| Streaming responses | The agent writes the transcript after the full response; streaming adds complexity with no benefit | If the API adds streaming-only models |

## Implementation status

| Step | File | Status |
|------|------|--------|
| 1 | `packages/lab/llm-gateway-daemon` | Done — bash script, Python HTTP listener, reads `~/.dsh/.env`, calls DeepInfra API |
| 2 | `packages/lab/llm-gateway-daemon.service` | Done — systemd user service template |
| 3 | `packages/lab/cardine-bwrap` | Done — socket bind + `$CARDINE_LLM_SOCKET` env var |
| 4 | `packages/lab/cardine-review-gate.sh` | Done — `--mode auto` validates transcript structure |
| 5 | `packages/lab/cardine-review-pr.sh` | Done — `auto` verb with `build_auto_prompt` |
| 6 | `docs/` + `AGENTS.md` | Done — all architecture and spec docs updated |
| 7 | `packages/lab/install-lab.sh` | Done — install instructions in done message |

### Remaining before use

1. Install the daemon on the host (outside the cage):
   ```
   bash packages/lab/llm-gateway-daemon --install
   systemctl --user enable --now llm-gateway-daemon
   ```
2. Verify the socket exists: `ls -la ~/.dsh/run/llm-gateway.sock`
3. The daemon must be running **before** the cage session starts — the socket
   is bound at cage startup. If the daemon was just started, open a fresh
   dsh/Zed session.
4. Test with a dry-run review from the host terminal:
   ```
   bash packages/lab/cardine-review-pr.sh auto 15 --dry-run
   ```

### Known issues and workarounds

| Issue | Cause | Fix |
|-------|-------|-----|
| Socket file disappears while systemd still says active | The `EXIT` trap ran for every invocation, including `--status` and `--handle`, and unlinked the socket. `ss` still showed the path; `ls` did not. | The trap is installed only in `start_daemon`. `--status` reports "process up but socket missing" when the file is gone. |
| `curl --unix-socket` gets no JSON | The listener read one raw `recv` and wrote raw JSON back. curl speaks HTTP. | The Python listener reads `Content-Length` and answers with an HTTP response. |
| Every request fails with an unbound `API_KEY` | `--handle` was a new process. The parent read `~/.dsh/.env` and did not export the key. | There is no `--handle`. The Python listener reads the key from the env file. The bash parent does not load it. |
| Handler returns nothing (`{"error":"empty handler response"}`) | `read` returns 1 on a JSON body that has no trailing newline, so the loop never keeps the line. | There is no handler process. The Python listener parses the body. |
| Auto gate always blocks with "request missing PR diff" | `build_task` writes the request file. The diff is added only in the prompt sent to the model. | `auto` writes the request file once, and that write is the full prompt including the diff. |
| `nc: invalid option -- 'e'` | Debian's nc lists `-e` and rejects it. | The listener is Python only. |
| Socket not visible inside an existing cage | bwrap binds the socket only at cage startup. | Restart the dsh session after the daemon is up. The service starts at login, so this is a one-time issue. |
| Dry-run log makes `make links` red | The log quoted the PR diff inside a ` ``` ` fence. The diff contains its own fences, which close the log's fence, and the diff's relative links are then dead. | The log stores the task and the transcript, each in a fence longer than any backtick line inside. The diff stays in `tmp/review/`. |
