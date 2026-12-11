# DSH sandbox — how the layers fit together

> **Role:** the mental model of the harness: who decides what an agent may read, write and run, in which order, and how to tell which layer refused. Read this before changing a profile or the cage.
> **Not here:** what to do with a specific error ([sandbox-troubleshoot](../how-to/sandbox-troubleshoot.md)); installing DSH/Zed ([zed-dsh](../how-to/zed-dsh.md)); the decisions themselves ([0007](../decisions/0007-tool-approval-is-a-workspace-allowlist-and-the-shell-runs-under-bwrap.md), [0016](../decisions/0016-secrets-live-outside-the-repos-and-the-filesystem-tools-are-closed.md), [0017](../decisions/0017-the-agent-writes-in-the-cage-and-the-fs-write-tools-are-off.md), [0020](../decisions/0020-the-wide-profile-gets-a-wider-cage-and-read-open-secrets.md)).
>
> **The reviewer has its own copy of this model, with its own cage knobs and the
> API-key rule:** [reviewer.md](reviewer.md). If a statement here and there
> disagree, that file wins for the reviewer.

## The short version

An agent's action passes **four gates**, outside to inside. Each can refuse, and a refusal from one looks nothing like a refusal from another:

```
Zed ─► dsh server ─► profile (policy) ─► tool ─► cardine-bwrap (kernel) ─► action
      (--profile,                         (bash/fs)
       --patch)
```

1. **Zed** decides *which* server to start and with what environment.
2. **dsh** loads a profile and applies `--patch` files on top.
3. **The policy** (`sandbox-policy`, `approval`) and the tool itself (`tool-fs`, `tool-bash`) decide what the agent is *allowed to attempt*.
4. **The cage** (`cardine-bwrap`, bwrap) decides what actually reaches the host.

**Only layer 4 is a boundary.** Layers 1–3 are cooperation: a wrong `--patch` and dsh happily does something else. That is why `make check` measures the cage directly instead of trusting the profile.

## Layer 1 — Zed

`~/.config/zed/settings.json` → `agent_servers.<name>`:

```json
"DeepSeek Harness (cardine)": {
  "command": "/home/ventje/.local/bin/dsh",
  "args": ["--profile", "cardine", "--patch", "/home/ventje/.dsh/shared/models.patch.yml"],
  "env": { "DSH_TELEMETRY_MODE": "OFF", "PATH": "…" }
}
```

- **The server name is the only "profile" Zed knows.** Several entries may share one `--profile`; the env makes them behave differently (`(full)` and `DeepSeek Harness` both run `acp`).
- **Env is read at process spawn.** Editing settings does nothing to a running server: `pkill -f "bin/dsh"` and the next prompt spawns a fresh one.
- `~/.config/zed/settings.json` is a **symlink** into `~/sync/dotfiles/`. Edit the dotfiles file.
- **No sandbox mode in this repo leaves the cage.** `cardine-bwrap` unsets `DSH_PERMISSION_MODE`, `install-lab.sh` never writes `danger-full-access` (wide mode is `workspace-write` + `CARDINE_BWRAP_WIDE=1`), and `make check` fails if the generator asks for it. The cage is the only thing that widens.

## Layer 2 — dsh and the profile

A profile is a directory `~/.dsh/profiles/<name>/` with:

| File | Role |
|------|------|
| `cordis.yml` | the root entry list; an empty `[]` in practice |
| `package.json` | `dsh.profile.bundles` — which upstream bundles compose the tree (`dsh-base`, `dsh-acp-app`) |
| `cordis.patch.yml` | the **edit surface**: `- id: X / config:` overrides, `- id: X / disabled: true`, `- insert:` for local plugins |

Composition order: **bundles → `cordis.patch.yml` → `--patch` files, left to right**. Later wins.

**There is no `include:` and no auto-loading of `~/.dsh/shared/`.** A shared file only exists for you if every `agent_servers` entry names it with `--patch`. `models.patch.yml` works only because `install-lab.sh` writes that flag into each entry; a new shared file that nobody names is inert.

Things that are real plugin ids and can be patched by id: `sandbox-policy`, `approval`, `sandbox`, `tool-fs`, `tool-fs-search`, `llm-pi-ai`, `acp`, `agent-default-model`.

## Layer 3 — policy and tools

Verified on 2026-11-29 against the installed `@deepseek-ai/dsh` (plugins live at
`~/.local/lib/node_modules/@deepseek-ai/dsh/node_modules/@deepseek-ai/<domain>/`):

| Knob | Accepted | Notes |
|------|----------|-------|
| `sandbox-policy.mode` | `read-only`, `workspace-write` | This repo uses `workspace-write` only. The third upstream mode skips the runner, so the cage is gone rather than wider — it is not used here, and `make check` fails if it reappears. |
| `approval.policy` | `ask`, `never` | **There is no `auto`.** `auto` is a *preset* upstream that turns the sandbox off and asks; this repo does not use it. |
| `tool-fs` | `read`, `readImage`, `write`, `edit`, `applyPatch` | the tools are left out when false |
| `sandbox.runnerCommand` | a command list | the wrapper that becomes the shell (`cardine-bwrap`) |

**The trap that cost this project a session:** the third upstream mode (`danger-full-access`) and `runnerCommand` look like they combine, and they do not. The mode wins and the runner is skipped, so the agent runs with **no cage** while the profile still *looks* restricted. `make check` reported it as `~/.secrets` reachable, which was true — and that is why the name is now banned in this repo rather than merely discouraged.

Tools run in the **dsh host process**; only the shell route goes through the runner. That is why `tool-fs` write scope and the cage's write scope are two different things and can disagree.

## Layer 4 — the cage

`packages/lab/cardine-bwrap` is a wrapper that builds a bwrap command line. Default (narrow) mode:

| Path | How |
|------|-----|
| `/usr`, `/lib*`, `/bin` | read-only bind |
| `/etc` | **`--tmpfs`**: writable per cage, disappears with it (a write there is neither a leak nor a boundary) |
| `/tmp` | bound to a private host dir, cleaned on exit |
| workspace | `--bind`, so a write lands on the host immediately |
| `~/.dsh/profiles` | read-only |
| `~/.ssh`, `~/.secrets`, `~/.aws`, `~/Documents` outside the workspace | **not mounted at all** (§ the `cardine` profile re-opens `~/.ssh` rw and `~/.gitconfig` ro — git doors, 2026-11-30) |
| ordinary `/dev/*` device nodes | `--dev /dev` then **re-bound from the host** (a bare `--dev` in the user namespace mknod's them as `nobody`) |
| `.env`, `*.pem`, `id_*` inside the workspace | masked with a read-only empty file (skipped in `.venv`, `node_modules`, `site-packages`: pip unlinks before writing, and a mask breaks `rm -rf .venv`) |

**Wide mode** (`CARDINE_BWRAP_WIDE=1`, ADR 0020): bind all of `$HOME` read-write, then re-bind `~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.netrc`, `~/.docker/config.json`, `~/.dsh/.env` **read-only on top**. Read everything, write `$HOME`, write no secret, write nothing outside `$HOME`.

**How to tell which layer refused**, in one command each:

```bash
grep -c bwrap /proc/self/mountinfo      # 0 = no cage at all (a config bug, not a policy)
test -w ~/Documents && echo open        # is the cage wide?
```

- `0` → layer 1–3 is wrong; `make check` will say so.
- `Permission denied (os error 13)` on a workspace path → dsh policy (layer 3).
- `Read-only file system` → the cage (layer 4), and it means "by design".

## The gates

`make check` runs `check-sandbox.sh`, which composes the proofs:

| Script | Proves |
|--------|--------|
| `check-bwrap-secrets.sh` | the **narrow** cage: writes land, secrets do not, no sibling visibility. Always pinned `CARDINE_BWRAP_WIDE=0`. |
| `check-secrets.sh` | read boundary + no secret in git. Pinned narrow for the same reason. |
| `check-bwrap-wide.sh` | the **wide** cage: `$HOME` open, `/usr` closed, a secret readable **and not writable**, plus a counter-check that without the flag `$HOME` is closed. |

Pinning is deliberate: a check that measures the narrow cage must not inherit the wide flag from the session it runs in, or `make check` inside a `(full)` session reports the wide mode's *intent* as a failure.

## Installing: `install-lab.sh`

Generates `~/.dsh/profiles/<name>/cordis.patch.yml`, the linked plugin deps, the shared
`models.patch.yml`, and the Zed `agent_servers` entry. `--wide` switches
`SANDBOX_MODE`/`APPROVAL_POLICY`/`TOOL_WRITE` through one template so the tight and the wide
profile cannot drift apart.

Two rules that came out of failures:

- **A reinstall must recreate everything it needs.** A shared `--patch` that only exists because
  someone typed it into Zed silently disappears on the next install.
- **A gate that asserts a literal string in the generator breaks the moment the generator gets a
  variable.** `check-sandbox.sh` asserts both branches of the knob assignment instead.

## Where the layers disagree today

- `workspace-write` scopes `tool-fs` `write`/`edit` to the workspace, while the wide cage lets the
  **shell** write all of `$HOME`. Real, and unresolved.
- `lib/dsh-schema.sh` searches `@deepseek-ai/<domain>` as sibling packages; this install nests them
  under `@deepseek-ai/dsh/node_modules/@deepseek-ai/`. The probe silently finds nothing.

## Deliberately later

| Extension | Why later | Ask when |
|-----------|-----------|----------|
| A cage scoped to `~/Documents` instead of `$HOME` | the shape is proven first with `$HOME`; a narrower root is a parameter of the same bind | when a second project root exists beside Cardine |
| File tools that follow the cage instead of `workspace-write` | needs a decision about what "the workspace" means once there are several | when an agent asks to write outside the workspace with `write`/`edit` |
