# What an agent can and cannot do here — start here if you are new

> **Role:** the one page a new agent reads first. How this repo starts an
> agent, what the cage is, what you can and cannot see — and the things that
> look like bugs but are the security design working.
> **Not here:** the reviewer's own model → [reviewer.md](reviewer.md); the four
> gates in detail → [dsh-sandbox.md](dsh-sandbox.md); the rules you must follow
> → [AGENTS.md](../../AGENTS.md); the decisions → [docs/decisions](../decisions/).

## The 30-second version

```
Zed  ──spawns──►  dsh --profile cardine  ──►  an agent
                  │  reads ~/.dsh/.env at BOOT  ← the only place the key enters
                  │  shell tools  →  cardine-bwrap (bwrap cage) → the host
                  │  file tools   →  the dsh host process (NOT caged; a guard stops secrets)
                  └  no .env, no ~/.ssh, no ~/.secrets inside the shell cage
```

- **You are a process started by Zed.** Your tools run in three different
  places, and they disagree on purpose (see the table below).
- **The API key is not yours.** dsh reads it once at boot from `~/.dsh/.env`.
  You can *use* the model; you cannot *read* the key. Anything you spawn
  starts without it.
- **The cage is the boundary.** Policies and guards are cooperation; `bwrap` is
  the only thing the kernel enforces.

## The three places your tools actually run

This is the most important table here. "It works in bash but not in read" is
almost always this, not a bug.

| Tool | Runs in | Sees |
|---|---|---|
| `bash` | `cardine-bwrap` (bwrap) | the workspace, `~/.ssh` ro, the agent socket, `~/.dsh` ro — **not** the real `.env` |
| `read` / `glob` / `grep` | the **dsh host process**, behind `secrets-guard` | the whole host minus denied paths (`~/.secrets`, `~/.dsh`, `~/.ssh`, `.env`) |
| `write` / `edit` | the dsh host process | the workspace |

Measured 2026-12-11: `$XDG_RUNTIME_DIR` is writable by `bash` but **invisible**
to `read`. Two layers, two answers. Do not share files there.

## The mask: why `~/.dsh/.env` looks empty

`~/.dsh/.env` is **67 bytes** on the host. Inside the cage, `cardine-bwrap`
binds an empty read-only tmpfs over it, so you read **0 bytes**.

**This is not an empty file. It is a mask.** A mask and an empty file look
identical, and reading one as the other sent this project down a multi-hour
wrong path ("there is no key"). If a security file looks empty or missing:

1. Tell the user what you see (`stat`, size, `head -c 16 … | od -c`).
2. **Ask them** for what is real.
3. Never conclude "it does not exist" from a 0-byte read.

## How the key gets in (and why a child agent cannot have it)

| Layer | Fact |
|---|---|
| Where | `~/.dsh/.env`, mode 600, **not** in any Zed `env` block |
| When | dsh's `llm-pi-ai` resolves `apiKeyEnv` **at boot**, from dsh's `launchEnvironment` |
| Who sees it | only the dsh process Zed started. Not its shells, not its tools, not its children |

So a process **you** start (a subagent, a script, `dsh headless`) boots
**keyless**. That is not a limitation to work around — forwarding the key into
a process is forbidden. If you need a second agent, it must be a **sibling**
Zed starts (that is what the reviewer is).

## What you can and cannot touch

| Path | In `bash` (cage) | In `read`/`write` |
|---|---|---|
| the repo | read + write | read + write |
| `~/.ssh` | read-only | denied |
| ssh-agent socket | forwarded (the only way to **sign**) | n/a |
| `~/.config/gh/hosts.yml` | read-only → `gh` works | denied |
| `~/.dsh/**` (profiles, shared) | read-only | denied |
| `~/.dsh/.env` | 0-byte mask | denied |
| `~/.dsh/run/llm-gateway.sock` | **read-only bind** (when the daemon is running) | n/a — socket |
| `~/.secrets` | absent | denied |
| `~/.config/zed/`, `~/sync/` | **not mounted** | visible |
| `/tmp`, `$XDG_RUNTIME_DIR` | host-backed, shared | `/tmp` yes, `/run/user` **no** |

Consequences you will hit within an hour:

- **`git commit` fails without the ssh-agent.** The key is
  passphrase-protected and cannot be decrypted in the cage. The
  `cardine-cage: ssh-agent …` line on stderr is **not an error** — it names the
  socket that was forwarded. The prefix is not `bwrap:`: dsh treats that
  substring as a dead runner and replaces the command's own error with
  "no sandbox backend is usable".
- **`gh` is logged in, `gh auth login` is not possible** from the cage.
- **You cannot edit `~/.dsh/`** (read-only). Profile changes are a user action.

## The mode that must never exist

`danger-full-access` (an upstream dsh sandbox mode) **skips the runner
entirely**: the cage is gone, not wider, and the profile still *looks*
restricted. It was live once in this repo for the reviewer, which meant a
process an agent could start that reads `~/.dsh/.env` and every secret.

It is now banned: `install-lab.sh` never writes it, and `make check` fails if
it returns. Wide mode is removed too
([0021](../decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md)).
If you are ever tempted because a command "cannot run inside the
cage": that is a cage-surface bug to fix or report, **never** a reason to leave
the cage.

## The LLM gateway: how the agent calls the model without the key

The agent cannot boot dsh and cannot read `~/.dsh/.env`. But it still needs to
call the model for automated reviews. The solution is the **LLM gateway**: a
small daemon on the host that reads the key and exposes a Unix socket.

```
Host:  llm-gateway-daemon (reads ~/.dsh/.env)
         │
         └── socket (~/.dsh/run/llm-gateway.sock)
              │  --ro-bind into the cage
              ▼
Cage:  curl --unix-socket → sends prompt → receives model text
       (the key never enters the cage)
```

The socket is bound read-only into the cage, exactly like `docker.sock` or
`ssh-agent.sock`. The agent finds it at `$CARDINE_LLM_SOCKET` when the daemon
is running. The review flow is in [reviewer.md](reviewer.md).

## Vocabulary you will see

| Term | Means |
|---|---|
| **profile** | `~/.dsh/profiles/<name>/`: `package.json` (bundles) + `cordis.patch.yml` (config) + `AGENTS.md` (rules) |
| **bundle** | a package's `cordis.patch.yml` inserted into the profile tree (e.g. `dsh-headless`) |
| **overlay / `--patch`** | a patch file applied last; used for `models.patch.yml`, nothing else now |
| **cage** | `packages/lab/cardine-bwrap`, a `bwrap` wrapper; the only enforced boundary |
| **cage knob** | env for the cage: `CARDINE_BWRAP_PROFILE=cardine`, `CARDINE_BWRAP_READONLY=1`. `CARDINE_BWRAP_WIDE` is refused |
| **sibling vs child** | sibling = started by Zed, has the key; child = started by you, keyless |
| **host gate** | the runner's own `make check`, independent of what the reviewer claims |

## Debugging the previous agent

The full trail is the dsh session under `~/.dsh/sessions/`. `read` and `grep`
cannot see that directory. After each turn, `cardine-slice-check` appends one
JSON line to `tmp/agent-trace.jsonl` in the session's working directory: the time, the
session id, the `make check` result, and every tool call that did not exit 0
(the command and a stderr tail, with secrets removed). Read that file first.
Open the session from `bash` (`zstdcat`) only when the tail is not enough. Do
not copy a secret from the tail into an answer. The session stays the record;
the line is only an index.

## Where to go next

- Reviewer: [reviewer.md](reviewer.md)
- Gates and refusal messages: [dsh-sandbox.md](dsh-sandbox.md)
- Why secrets are where they are: [0016](../decisions/0016-secrets-live-outside-the-repos-and-the-filesystem-tools-are-closed.md), [0017](../decisions/0017-the-agent-writes-in-the-cage-and-the-fs-write-tools-are-off.md)
- The rule that ties this to behaviour: [AGENTS.md](../../AGENTS.md) *When you cannot see something*
