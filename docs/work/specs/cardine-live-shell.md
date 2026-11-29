# Spec — make the live `(cardine)` agent shell write-capable

> **Role:** a plan for one work item. Temporary: delete it after the merge; the code and the tests are then the truth.
> **Not here:** the mental model of the four gates ([dsh-sandbox](../../architecture/dsh-sandbox.md)); the cage/knobs of the single profile ([cardine-profile.md](cardine-profile.md)); the decisions ([0020](../../decisions/0020-the-wide-profile-gets-a-wider-cage-and-read-open-secrets.md)).

- **Item:** [BACKLOG.md](../BACKLOG.md) · direct continuation of *one `cardine` profile*
- **Status:** open

## Why

The `cardine` profile is set up correctly on disk (Zed entry → profile knobs → `cardine-bwrap`
all verified), and my file tools rewrite the workspace. But when the agent actually turns in the
live `(cardine)` shell, the **shell** has no write path and a broken `/dev/null`:

- `/` is mounted read-only and `~/Documents` is not bound rw → every shell write into the repo is `Read-only file system`;
- `/etc` and `/tmp` are read-only too (they should be a per-cage tmpfs and a shared writable bind);
- `/dev/null` is a `nobody:666` node that rejects writes → `git status`, `make`, npm, python all fail.

Because of that, `make check` / `sandbox-check` / `secrets-check` / `doctor` abort on the first
`>/dev/null` and report false reds, so the agent cannot run the suite it needs inside this cage.
Layers 1–3 are right; **layer 4 (the live cage as instantiated) is wrong**. The user wants to
know whether "the application" — a working, editable, self-checkable workspace under the `cardine`
profile — is really there.

## Scope

- **In:** diagnose why the live `(cardine)` shell mounts `/` ro, skips the `~/Documents` rw bind,
  and shows an unwritable `/dev/null` although `cardine-bwrap` adds all of them; fix the spawn
  path so the live shell's mount table matches `cardine-bwrap` run by hand; re-run the full check
  suite from inside the live shell.
- **Out of scope:** the wide `(full)` cage (`CARDINE_BWRAP_WIDE`) — already gated; the file tool
  vs shell write-scope disagreement (deliberately later in [dsh-sandbox.md](../../architecture/dsh-sandbox.md));
  anything about the standard/kit work. No code changes without a measured root cause first.

## Interfaces

- Modules and files: `packages/lab/cardine-bwrap`, `packages/lab/install-lab.sh`,
  `~/.dsh/profiles/cardine/cordis.patch.yml`, `~/.config/zed/settings.json` (host-side)
- Interface that changes: the `sandbox.runnerCommand` argv that dsh passes to `cardine-bwrap`
  (which binds/flags actually reach the wrapper in a real profile spawn)
- Seams touched: dsh server → profile → runner (`cardine-bwrap`) → bwrap
- Example to follow: how `make check` drives `check-bwrap-secrets.sh` → `cardine-bwrap` by hand
  (correct mount table) versus what a real dsh `runnerCommand` spawn produces (missing binds)

## Diagnosis messages to log first (before any fix)

1. From the live cage, compare the mount table against a by-hand `cardine-bwrap` spawn:
   - `awk '$5 ~ /rw/ {print}' /proc/self/mountinfo | grep -E "$HOME|Documents|/etc|/tmp"'` —
     is `~/Documents` there as a `--bind` rw entry? Is `/etc` a tmpfs? Is `/tmp` a bind to a host
     folder (`/tmp/cardine-bwrap-<uid>`)?
   - a `--dev-bind-try /dev/null /dev/null` mount line over the devtmpfs node — is it present, or
     is `/dev/null` still the `nobody` device?
2. Capture the exact `runnerCommand` argv as dsh spawns it (canonical: dump `/proc/<shell-ppid>` cmdline chain in the live cage), and diff it against the by-hand call. A missing `--bind "$workspace" "$workspace"`, `--bind "$tmp" /tmp`, `--tmpfs /etc`, or `--dev-bind-try /dev/null …` set is the root cause.
3. The `cardine` profile mode is exclusive with `CARDINE_BWRAP_WIDE`; confirm the spawned env did not unset the profile or inject a mode that skips the runner (the old `danger-full-access` uncages — it must be absent).

## Slices (each testable on its own, one session, through the whole stack)

1. **Root cause in the live shell.** In a `(cardine)` turn, make the mount table match the by-hand one: shell write in `~/Documents` lands on the host (`Read-only file system` gone), `/etc` is writable throwaway, `/tmp` is a host bind, and `/dev/null` is writable (no fake "bwrap missing" or false `FAIL read boundary`).
2. **Suite green from inside the cage.** `make check`, `make sandbox-check`, `make secrets-check` return **green** when run by the agent inside the live `(cardine)` shell — the matrix gate "`make check` inside the cage" (`check-sandbox.sh`) now actually passes where it previously aborted on `/dev/null`.
3. **A real work loop.** From inside the live shell: read `docs/work/…`, edit a file in the repo with the shell (git status + `git add`/`commit --allow-empty` behave, `~/.ssh` rw keys readable), run `make check` green — i.e. the agent can do an ordinary coding turn, not only file-tool edits.

## Acceptance

- [ ] From a fresh `(cardine)` session: `echo x >> tmp/probe.txt` in the repo succeeds and the file lands on the host; deleted again.
- [ ] `grep -c bwrap /proc/self/mountinfo` = 1 (inside bwrap), and `~/Documents` appears in mountinfo as an rw `--bind`.
- [ ] `/dev/null` is writable from the shell (`echo hi >/dev/null` succeeds), and `git status` in the repo works.
- [ ] `make check` and `make sandbox-check` are **green when run by the agent inside the live `(cardine)` shell** (not from a terminal).
- [ ] The secrets boundary still holds: `cat ~/.secrets/…`, `~/.ssh/…`, `~/Documents`-repo `.env` all fail from the shell; the repo still has no `.env` in git.
- [ ] The product rules / RULES this touches still apply (not weakened); no `danger-full-access` reintroduced.