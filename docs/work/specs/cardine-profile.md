# Spec — one `cardine` profile for every repo

> **Role:** what the single `cardine` profile must allow, how the cage is bound, and how to get there from four profiles. Work item for 2026-11-30.
> **Not here:** the mental model of the layers ([dsh-sandbox](../../architecture/dsh-sandbox.md)); the decisions ([0020](../../decisions/0020-the-wide-profile-gets-a-wider-cage-and-read-open-secrets.md)).

## Why

Four profiles (`acp`, `cardine`, `dep2-project-group-3`, `ra-taak`) describe four different cages for one harness. They drift: `ra-taak` points at a `cardine-bwrap` that does not exist, `acp` pointed at DEP2's copy from a Cardine session, and a session ran with `danger-full-access` while its profile still looked restricted. One profile, one cage, one set of gates.

The agent opens one folder per task; jarvis indexes per repo as before. `AGENTS.md` per repo still applies because dsh loads it from the session cwd.

## The cage (what the agent sees)

| Path | Mode | Why |
|------|------|-----|
| `~/Documents` | **rw** | every repo; this is the whole write surface |
| `~/.dsh` | ro, `.env` masked | read the profiles and patches, never the key |
| `~/.config` | ro, `gh/hosts.yml` masked | read Zed settings; the GitHub token stays sealed |
| `~/.jarvis` | ro | index and registry, read for context |
| `~/.local`, `~/go` | **rw** | `pip install --user`, `go get` |
| `~/.ssh` | **rw** | git push/pull over SSH: keys readable, `known_hosts` writable (no host prompt) |
| `~/.gitconfig` | ro | git identity → `git commit` possible |
| `~/.npm` | **not mounted** | no shared npm cache (untrusted by policy) |
| `/usr`, `/lib*`, `/bin` | ro | run things |
| `/etc` | tmpfs per cage | as today; not a boundary |
| network | host | full, as today |

**Git is open by design (user request 2026-11-30):** the cage mounts `~/.gitconfig` ro for identity and `~/.ssh` rw for SSH auth, so commit/push/pull work. This reversed the earlier *"git read only by absence"* design (no `~/.gitconfig` → `git commit` impossible; no `~/.ssh` → `git push/pull` credentials absent).

## Profile knobs

```yaml
- id: sandbox-policy
  config:
    mode: workspace-write          # never danger-full-access: it skips the runner
    workspaceRoot: /home/ventje/Documents
- id: approval
  config:
    policy: never                  # nothing outside ~/Documents is reachable, so nothing prompts
- id: tool-fs
  config: {read: true, readImage: true, write: true, edit: true, applyPatch: true}
- id: sandbox
  config:
    runnerCommand: [/home/ventje/Documents/Student_Zelfstandige/Cardine/cardine/packages/lab/cardine-bwrap]
```

Kept: `mcp-jarvis`, `slice-check` (cwd-aware: runs `make check` in whichever repo is open).
Dropped: `secrets-guard` (its allowlist refuses everything outside the session cwd, which contradicts a `~/Documents` root).

## `cardine-bwrap` change

`--bind` currently comes from the caller (dsh mounts the `workspaceRoot`). The profile root moves to `~/Documents`, but the extra read-only paths (`.dsh`, `.config`, `.jarvis`) and the rw paths (`.local`, `go`) must be added by the wrapper.

Add **`--profile cardine`** mode (env `CARDINE_BWRAP_PROFILE=cardine`), which appends its own mounts after the caller's binds:

1. `--ro-bind ~/.dsh ~/.dsh`, then `--ro-bind` an empty file over `~/.dsh/.env`
2. `--ro-bind ~/.config ~/.config`, then mask `~/.config/gh/hosts.yml`
3. `--ro-bind ~/.jarvis ~/.jarvis`
4. `--bind ~/.local`, `--bind ~/go`

**Trap to respect:** the wrapper currently *silently discards* `--ro-bind`/`--ro-bind-try`/`--bind-try` from the caller (line 56: `shift 3` with no store). If dsh is switched to `ro-bind` semantics, mounts vanish without an error. The profile mode must not rely on caller-side `--ro-bind`.

The existing `CARDINE_BWRAP_WIDE` stays for (full); the two modes are exclusive and the wrapper must refuse to combine them.

## Migration

1. `install-lab.sh --profile cardine --root ~/Documents` regenerates `~/.dsh/profiles/cardine/`.
2. Delete `~/.dsh/profiles/{acp,dep2-project-group-3,ra-taak}` after a backup.
3. Zed `agent_servers`: keep one entry (`DeepSeek Harness (cardine)`), delete `(full)`, `(acp)`, `(dep2-project-group-3)`, `(ra-taak)`.
4. `pkill -f "bin/dsh"`, reopen, verify.

## Proof (a gate, not a claim)

Extend `check-bwrap-secrets.sh` and add `check-cardine-profile.sh`:

- write in `~/Documents` lands on the host; write in `~/Downloads` fails
- `cat ~/.dsh/.env` fails, `cat ~/.config/zed/settings.json` succeeds
- `cat ~/.config/gh/hosts.yml` fails
- `git commit --allow-empty` in a repo under `~/Documents` fails (no identity)
- `git status` in the same repo succeeds
- `pip install --user` succeeds; `npm install` does not reach `~/.npm`
- `wc -c /proc/self/mountinfo`-based "really inside bwrap" check, as in `check-bwrap-wide.sh`

## Deliberately later

| Extension | Why later | Ask when |
|-----------|-----------|----------|
| npm inside a container | policy: npm runs locally and is untrusted; a container of its own is a second cage | when an npm project needs to be installed here |
| Per-repo session roots back | one root is the simplification; per-repo cwd already gives per-repo `AGENTS.md` | if cross-repo writes become a problem |
