# Changelog — cardine-lab

## [Unreleased]

### Added
- **`which-model` shows a coding score.** It reads the Artificial Analysis Coding Agent Index from the public leaderboard and prints `code N` beside speed and price. Models with no row stay `code —`. The daily driver is still the fast cheap one.
- **The model list lives in `models.yml`.** `make lab-models` and `cardine-lab models update` regenerate `~/.dsh/shared/models.patch.yml`. The default id is `deepseek-ai/DeepSeek-V4.1-Flash-1214`. A read-only patch is written under `/tmp` with the host `cp`.
- **A rejection is written back onto the spec.** `cardine-review-pr.sh`
  appends a Review block to each spec in the PR diff and pushes that commit.
  It does not rewrite the rest of the spec.
- **After a merge the local branch is deleted when git agrees.** The remote
  branch was already removed by `--delete-branch`. The local tracking ref
  still matches until prune, so `git branch -d` runs first and accepts it.
  Prune runs after. A refusal is printed. `-D` is not used.

### Fixed
- **A review run is not left untracked in the repo.** The transcript, the gate and the decision go to `tmp/review/pr<n>.run.md`. The spec keeps the short rejection. After a merge the runner removes that spec and marks the log line merged.
- **The automated review can read a diff that contains terminal escapes.** `gh pr diff` exits 1 on those unless they are allowed. They are stripped before the prompt. Evidence has to cite a full file path from the diff.
- **The turn-end `make check` closes stdin.** The review gate greps `-` when it has no event file. An open pipe never ends, so the turn waited 120s for the abort. stdin is `/dev/null` and stdout is discarded. The tail still comes from stderr.
- **A failed command keeps its own error.** dsh treats stderr containing
  `bwrap: ` as a dead runner and drops the output. Status lines from
  `cardine-bwrap` now start with `cardine-cage:`, so a red `git` or `make`
  stays visible. A real `bwrap:` failure still counts.
- **One trace line per turn.** `cardine-slice-check` appends
  `tmp/agent-trace.jsonl` so the next agent can see a red command without
  unpacking the session. Secrets are stripped. The session stays the record.
  The file is rewritten from its tail via a temp file and rename. Exit 0 is
  not a fail. A line like `secret: not found` stays readable.

## [0.8.0] — 2026-12-13

### Breaking
- **Wide mode is removed.** `CARDINE_BWRAP_WIDE` makes `cardine-bwrap` exit,
  `install-lab.sh --wide` exits, and a reinstall deletes the Zed server
  `DeepSeek Harness (full)`. The profiles are `cardine` and `cardine-reviewer`
  ([ADR 0021](../../docs/decisions/0021-the-only-profiles-are-cardine-and-cardine-reviewer.md)).
  `make sandbox-wide` and `check-bwrap-wide.sh` are gone.

### Added
- **LLM gateway daemon** (`llm-gateway-daemon`): host-side Unix socket daemon
  that holds the API key (`~/.dsh/.env`) and calls the DeepSeek model. The agent
  inside the cage gets the socket as a read-only bind; the key never enters the
  cage. Systemd user service included. The automated review path (`auto`) sends
  prompts via `curl` to the socket.
- **`cardine-review-pr.sh auto <n>`**: automated review runner that sends the PR
  diff to the LLM gateway, runs the host gate (`make check`), and merges or
  rejects per `review-decision.sh`.
- **`cardine-review-gate.sh --mode auto`**: validates the automated reviewer's
  transcript structure (token, diff paths, STATUS line).
- **`review-decision.sh`**: pure-function decider that merges only on
  `APPROVED` + green host gate + no `--dry-run`.
- **`turn-watch.js`**: separate watchdog process for `cardine-slice-check` that
  SIGKILLs dsh when a turn is still open after the hard deadline, preventing
  stuck agent loops.
- **`cardine-reviewer` profile setup** via `cardine-review-pr.sh setup`: creates
  a separate DSH profile with read-only tools and a reviewer-specific AGENTS.md.
- **SSH-agent forwarding** in every cage variant: the newest socket that holds a
  key is inherited, so commit signing works from the agent shell.
- **`/etc/passwd` is readable** inside the cage (OpenSSH needs it); `/etc/shadow`
  stays closed.

### Changed
- **`cardine-slice-check`** now arms a turn watchdog per session: after an answer
  is committed, a soft timer cancels the turn, and a hard timer (separate process)
  kills dsh if the turn is still open. Environment variables `CARDINE_TURN_CLOSE_MS`,
  `CARDINE_TURN_KILL_MS`, `CARDINE_CHECK_TIMEOUT_MS` and `CARDINE_TURN_WATCH=0`
  control the behaviour.
- **`install-lab.sh`**: the done message now recommends installing the LLM gateway
  daemon as a systemd user service.
- **`check-bwrap-secrets.sh`** proves the ssh-agent pair: forwarded socket with a
  key, or no agent at all. Uses `ssh-add` exit code (locale-independent) instead
  of grep on an English string.
- **`check-language.sh`** skips review transcripts (`docs/work/reviews/`) and
  misplaced review files that match the `# Review of PR #` header.
- **`check-sandbox.sh`**: `danger-full-access` is forbidden; wide-mode checks
  removed.

### Fixed
- **Reviewer no longer runs inside the cage**: detected by its own `/tmp` mount,
  exits with a clear message instead of producing an untrustworthy verdict.
- **`gh` is unmasked**: `gh/hosts.yml` was an empty ro mask; now a plain ro bind
  so `gh` sees the real login.
- **Review gate counts tool calls** from `Tool:` lines (plain transcript) instead
  of `--json` events (truncated at 8 KiB).
- **Automated review verdict** is the last line only: a quoted `STATUS` inside a
  cut-off answer is no longer counted as the real verdict.
- **Daemon self-test** trap runs on process exit, not on function return.
- **Daemon refuses prompts with private-key headers** (built from pieces to keep
  it out of `git diff`).

[0.8.0]: https://github.com/Lennaertds/cardine/compare/lab-v0.7.0...lab-v0.8.0

## [0.7.0] — 2026-11-30

### Breaking
- **One `cardine` profile instead of four.** The separate `acp`, `cardine`,
  `dep2-project-group-3` and `ra-taak` profiles are gone; every repo runs under
  a single `cardine` profile rooted at `~/Documents` (workspace-write, never
  danger-full-access). `install-lab.sh --profile cardine --root ~/Documents`
  regenerates the profile; the stale profiles under `~/.dsh/profiles/` are
  removed and Zed keeps one `DeepSeek Harness (cardine)` agent (the `(full)`,
  `(acp)`, `(dep2-project-group-3)`, `(ra-taak)` entries are deleted). See
  [docs/cardine-lab.md](docs/cardine-lab.md).
- **The cage is redesigned around `~/Documents`.** `cardine-bwrap` gets a
  `--profile cardine` mode (`CARDINE_BWRAP_PROFILE=cardine`): `~/Documents`
  rw, `~/.dsh`/`~/.config`/`~/.jarvis` ro with the `.env` and `gh/hosts.yml`
  masks, `~/.local`/`~/go` rw. `~/.npm` is not mounted. `CARDINE_BWRAP_WIDE`
  and the cardine profile mode are mutually exclusive — the wrapper refuses to
  combine them.
- **Git is open by design.** The cage mounts `~/.gitconfig` ro for identity and
  `~/.ssh` rw for SSH auth, so commit/push/pull work from the agent shell.
- **`secrets-guard` is dropped from the cardine profile.** Its allowlist
  refuses everything outside the session cwd, which contradicts the
  `~/Documents` root. The read boundary is the cage masks instead.

### Changed
- `cardine-bwrap` appends the profile mounts itself (`--ro-bind` for the
  read-only paths, `--bind` for `.local` and `go`) instead of relying on the
  caller; the wrapper no longer silently discards caller `--ro-bind`.
- `check-bwrap-secrets.sh` and `check-bwrap-wide.sh` unset `CARDINE_BWRAP_WIDE`
  and `CARDINE_BWRAP_PROFILE` before measuring the narrow cage, so a session
  running inside a cardine cage measures itself correctly.
- `check-bwrap-wide.sh` proves the nested wide cage really started by
  comparing bwrap layer count strictly *increases* (a bare terminal is `0→1`,
  an agent already inside a cardine cage is `3→4`); a failing cage leaves the
  count unchanged so the gate still trips. A bare host shell with base layer
  `0` is guarded with `|| true`.

### Fixed
- `cardine-status.sh` knows that `secrets-guard` absence in profile `cardine`
  is expected, not a broken install.
- `make check` is green from a fresh `(cardine)` agent shell: the four goal
  probes (`~/Documents`, `~/.local`, `~/go`, `/dev/null`) pass and the
  secret masks stay in place.

[0.7.0]: https://github.com/Lennaertds/cardine/compare/lab-v0.6.0...lab-v0.7.0

## [0.5.5] — 2026-11-28

### Added
- **`postinstall` names a root-owned npm prefix.** On Arch `npm i -g` installs
  into `/usr/lib/node_modules` (root), so a global install fails with `EACCES`
  before anything of this package runs; installing under `sudo` only pushes the
  failure to the next `npm update -g`. `scripts/postinstall-prefix-check.js`
  warns when the install prefix (from `npm_config_prefix`) is not writable, and
  stays silent for local installs, writable prefixes and `CARDINE_LAB_QUIET=1`.
  It never fails the install. The README (root and lab) now documents the
  `~/.local` prefix as step 0.

## [0.5.4] — 2026-11-27

### Fixed
- **A venv no longer breaks in the cage.** Every fresh venv contains
  `…/site-packages/pip/_vendor/certifi/cacert.pem`, and the cage masked every
  `*.pem` as a secret. pip and `venv` unlink a file before writing it, so over
  a mask the write landed in the mask itself, the mount stayed, and
  `rm -rf .venv` ended with `Device or resource busy`. A venv rebuilt on top
  of that mount then failed in `ensurepip`. That is the loop where an agent
  concluded the venv was broken and rebuilt it over and over. `cardine-bwrap`
  now skips `.venv`, `venv`, `.tox`, `.nox`, `site-packages`, `node_modules`
  and `__pypackages__` when masking; real secrets in the repo are still
  masked (ADR 0017, amended). See
  [sandbox-troubleshoot § 1d](../../docs/how-to/sandbox-troubleshoot.md#1d-a-venv-breaks-delete-fails-device-or-resource-busy).
- `check-bwrap-secrets.sh` now proves it: a venv-shaped tree must be fully
  deletable inside the cage and the delete must land on the host. The check is
  red with the previous `cardine-bwrap`.

### Changed
- `cardine-bwrap` starts in the caller's directory (`--chdir "$PWD"`) when that
  directory is bound into the cage, so a command reading `$PWD` no longer
  falls back to `/` or `~`. A cwd that is not bound leaves the cage in `/`, as
  before, instead of failing.

## [0.5.3] — 2026-11-26

### Added
- `cardine-move.sh` (`make move` / `make move-fix`, `cardine-lab move`): after a
  folder move or rename it re-points every absolute path in the DSH profile,
  rebuilds the `jarvis-server` wrapper when it is missing, and re-indexes the new
  root. It never restarts DSH; it prints the `dsh kill` reminder instead.
- `install-lab.sh --profile NAME --name LABEL`: a second project gets its own
  profile (`~/.dsh/profiles/<name>/`), its own Zed server
  (`DeepSeek Harness (<name>)`) and its own `package.json` with the lab packages
  linked. The plugin paths always point at THIS lab, so the slice check runs the
  profile's `make check` in the project's own root.
- `cardine-move.sh --profile NAME`, and without it the script reports every
  profile: the one that owns the root, the intact ones of other projects, and any
  whose root no longer exists. It also repairs a dead or missing
  `cardine-slice-check` link in the profile's `node_modules`.
- `lib/profile-paths.sh`: the single place that knows where a profile keeps
  absolute paths, shared by the installer and the move script.

### Changed
- npm is the only documented install route (`npm i -g @lennaertds/cardine-lab`).
- The `package.json` description is in English now (ADR 0018).

### Fixed
- `lib/` is in the published `files`: `cardine-lab move` sourced
  `lib/profile-paths.sh`, which the package did not ship, so the command died
  with "No such file or directory" for anyone who installed from npm.
- `install-lab.sh` printed "jarvis-server-wrapper.sh already exists" for a file
  that did not exist, when `uv tool list` could not find the tool. The block now
  installs `jarvis-mcp` (and the `jarvis` CLI) when either is missing, and fails
  red instead of green when the real binary cannot be found.
- `cardine-status.sh --fix` died on `rm -f` of a stale lock under a read-only
  `~/.jarvis` (a DSH sandbox), so the profile repair never ran. The lock cleanup
  is now best-effort.
- `cardine-status.sh` treated a moved profile as correct: an unanchored
  `jarvis-server` match also hit the `mcp-jarvis` `cwd:` line. The check now
  names the `cardine-bwrap` runner line. `DSH_PROFILE` follows `DSH_HOME` the way
  DSH does.

## [0.5.2] — 2026-11-24

### Changed
- The whole package is in English now (ADR 0018): README, package docs, CLI
  help and comments. `cardine-lab --help` and every error message are English;
  `new-project.sh` output too.
- `check-language.sh` added to `scripts/`: fails when Dutch text appears outside
  `bron/` and the historical logs.

### Fixed
- `docs/cardine-lab.md` in the published package still described the GitHub
  release route. It now documents the npm route only.

## [0.5.1] — 2026-11-24

### Fixed
- `cardine-status.sh` leidde `LAB_DIR` af uit `${PROJECT_DIR}/packages/lab`. In een
  npm-installatie is dat `@lennaertds/packages/lab`, wat niet bestaat, waardoor
  `cardine-bwrap` en `cardine-slice-check` als ontbrekend werden gemeld. `LAB_DIR`
  is nu de map van het script zelf; `PROJECT_DIR` (git-root van `$PWD`) staat
  apart voor de workspace-, mount- en indexchecks.
- De `secrets-grens`-check eiste `overlay-src` in `cardine-bwrap`, terwijl de
  wrapper sinds ADR 0017 `--bind` gebruikt. De check verifieert nu
  `--bind "$src"` plus de maskeer-stap `--ro-bind "$mask_file"`.
- De DSH-profielpadcheck meldde een afwijking bij een andere, wél bestaande
  installatie (repo naast npm). Alleen een pad dat niet bestaat is nu rood.
- Fix-hints noemen `cardine-lab status --fix` en `cardine-lab install` in plaats
  van het relatieve `packages/lab/...`, dat vanaf een andere cwd niet bestaat.

## [0.5.0] — 2026-11-24

### Added
- `bin/cardine-lab` — CLI van het package: `cardine-lab install [--force]` en
  `cardine-lab status [--json|--verbose|--fix]`. Lost paden op met `readlink -f`,
  zodat het werkt vanaf elke cwd.
- `files`-allowlist in `package.json`, zodat alleen de scripts, plugins en docs
  van het package worden gepubliceerd.

### Fixed
- `PACMAN_FAILED` werd nooit gezet: `pacman_install` markeerde een mislukking
  niet, dus de waarschuwing over ontbrekende systeempakketten kwam er nooit uit.
  Een mislukte `pacman -S` zet de vlag nu ook.
- `cardine-status.sh` resolvet eerst symlinks voordat het `../..` neemt.

## [0.1.0] — 2026-11-20

### Added
- Initiële publieke release: install-lab.sh, cardine-bwrap, cardine-slice-check
- Package.json met naam, versie, beschrijving
- CHANGELOG.md met 0.1.0 entry
- Harde paden uit install-lab.sh verwijderd ($HOME-relatief gemaakt i.p.v. absoluut)
- REPO_ROOT bepaling robuuster gemaakt
- README.md geüpdatet

## [0.2.0] — 2026-11-20

### Changed
- Scoped name: `cardine-lab` → `@lennaertds/cardine-lab`
- `publishConfig` toegevoegd voor GitHub Packages
- GitHub URLs: `ventje` → `Lennaertds`
- README installatie-instructies bijgewerkt met scoped name

## [0.3.0] — 2026-11-22

### Added
- **Secrets-grens in de kooi** — `cardine-bwrap` maskeert `.env`/`.env.*` (behalve `*.example`), SSH-keys en certificaten binnen de workspace en legt de workspace op een tmp-overlay, zodat writes de host niet raken. Bewijs: `make sandbox-secrets`. Uitzetten: `CARDINE_BWRAP_ALLOW_SECRETS=1`.
- `cardine-secrets-guard` — DSH `tools/pre-execute`-plugin die de filesystem-tools (`read`/`write`/`edit`) op secrets-paden weigert; deny-only, pad-resolutie via `realpath`. Wordt door `install-lab.sh` geregistreerd in `cordis.patch.yml`.
- `scripts/secrets-init.sh` en `scripts/secrets-apply.sh` — secrets-centrale `~/.secrets/<repo>/` opzetten en een repo voorbereiden (check-script, `make check`-koppeling, `.gitignore`, `AGENTS.md`).
- `scripts/check-secrets.sh`, `check-secrets-repo.sh` en `check-bwrap-secrets.sh` — controles op rechten, geen `.env` in git of op schijf, geen symlinks naar buiten, guard actief; gekoppeld aan `make check`.

### Changed
- **Standaardmodel** `deepseek-ai/DeepSeek-V4-Flash` → `deepseek-ai/DeepSeek-V4.1-Flash-1017`; `DeepSeek-V4-Flash-0731` en `DeepSeek-V3.2` als fallback in de modelkeuze (omzeilt de `400 Invalid structured outputs: 'triggers'`-fout van DeepInfra).
- DSH-plugins `tool-web`, `tool-todo` en `tool-goal` standaard `disabled: true` (sturen een tool-schema met `triggers` mee dat DeepInfra weigert).
- `cardine-status.sh` — nieuwe stap "stale Jarvis locks" met de oplossing erbij; index-status apart gerapporteerd.

## [0.4.0] — 2026-11-23

### Changed
- **De kooi is de schrijfrechter** ([ADR 0017](../../docs/decisions/0017-the-agent-writes-in-the-cage-and-the-fs-write-tools-are-off.md)). `cardine-bwrap` bindt de workspace; shell-writes staan meteen op de host. De tmp-overlay is weg.
- `/tmp` is een gedeelde host-map (mode 700), geen tmpfs, zodat `make` en `node` een tijdelijk bestand kunnen afgeven.
- De shell-kooi draait in een user-namespace. Het netwerk blijft open; `make sandbox-check` eist een geslaagde TCP-connect vanuit de shell en wordt rood als de kooi het netwerk afsnijdt.
- Het lab-profiel uit `install-lab.sh`: `workspace-write` op de repo, `approval: never`, `write`/`edit`/`apply_patch` uit, `glob`/`grep` aan. `cardine-strict.patch.yml` is geen tweede profiel meer.
- `make check` loopt via `make sandbox-check` (route × richting, met tegenproef). Een gewone write moet op de host staan; een geheime host-inode blijft gelijk.
- `make finish` schrijft het bericht via de omgeving, zet `geschreven via de kooi` in de dag-log, en wordt rood als de regel niet terug te lezen is.

[0.4.0]: https://github.com/Lennaertds/cardine/releases/tag/lab-v0.4.0
[0.3.0]: https://github.com/Lennaertds/cardine/releases/tag/lab-v0.3.0
[0.2.0]: https://github.com/Lennaertds/cardine/releases/tag/lab-v0.2.0
[0.1.0]: https://github.com/Lennaertds/cardine/releases/tag/lab-v0.1.0