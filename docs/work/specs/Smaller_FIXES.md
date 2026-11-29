The user wants two things:
1. Change the git situation: open up git and open `.ssh` (currently `~/.gitconfig` is not mounted and `~/.ssh` is not mounted in the cardine profile — "git read only by absence"). They want to open the doors to git and open `.ssh`.
2. Keep going with the `acp` search — find scripts still using `acp` profile name and edit them to `cardine`.

Let me continue the acp search first while also understanding the git/.ssh change.

Let me search comprehensively for `acp` in code files across the repo.



Now let me check the Makefile at repo root and other lab files, plus the `make check` command that surfaced "check-sandbox: profile 'acp' on disk matches". Let me find where that message comes from.

Let me search for `acp` in the repo Makefile and check-sandbox.sh, plus cardine-speed.sh and other non-sh code files (Makefile.lab, package.json etc).



The `check-sandbox.sh` line 161 uses `$profile_name` variable which resolved to "acp" on the user's host because the ON-DISK profile is still named acp. Let me look at how `profile_name` is derived in check-sandbox.sh. Let me read it.

The user's "make check" output showed `profile 'acp' on disk matches` — meaning on the user's host, the installed profile directory is still named `acp` (not `cardine`). That's because install-lab.sh defaults to `acp`. So the fix is to make `install-lab.sh` default to `cardine`.

Let me read check-sandbox.sh to understand the profile_name derivation fully.



Now I understand. The `check-sandbox.sh` picks the installed profile on the user's disk. On the user's host, the installed profile directory is named `acp` (because `install-lab.sh` defaults to `PROFILE_NAME="acp"`), so `profile_name` resolves to `acp`.

However, the fallback at line 40-42 defaults to `cardine` when no matching profile is found. But since the on-disk profile IS named `acp` and its workspaceRoot covers the project, the loop at line 26-34 finds it and reports "acp".

So the essential repo fix for this: **make `install-lab.sh` default `PROFILE_NAME` to `cardine`** with `PROFILE_ROOT=~/Documents`. That's the change that makes the freshly-installed profile be named `cardine`.

Now let me handle the git/ssh change the user requested. Let me understand the current state:

In the cardine profile spec:
- `~/.gitconfig` not mounted → git commit impossible (enforced by absence)
- `~/.ssh`, `~/.npm` not mounted

The user wants to "open the doors to git and open .ssh up." So:
- Mount `~/.gitconfig` (so git commit can work — it needs an identity + credentials)
- Mount `~/.ssh` so ssh credentials are available

Now, how does this change the cage? Let me think about the cardine profile block in cardine-bwrap (lines 333-354). The user wants:
- `.ssh` opened (rw or ro? "open .ssh up")
- git config/credentials opened

Let me reconsider. The spec's design rationale (line 21-27 of the spec) was "git read only by absence". Now the user wants to reverse that: open git doors and open .ssh. This is a real change to the cardine profile.

This is a significant change that affects the spec, cardine-bwrap, and possibly the check scripts. Let me plan carefully.

But there are decisions to make:
1. How to mount `.ssh`: ro or rw? "open .ssh up" — probably read-writable so agent can use credentials. For git push/pull over SSH, it needs to READ the key, and possibly write known_hosts (host key verification appends to known_hosts). So rw makes sense for known_hosts. But the key material itself... The user just wants git to work. rw for the whole .ssh is simplest and matches "open .ssh up".
2. git config: mount `~/.gitconfig` and credentials. For git commit to work, the profile needs user identity (`~/.gitconfig`). For HTTPS git, credential helper might need `~/.git-credentials` or the keyring. For SSH git, needs `~/.ssh`.

The user said "Let's just open the doors to git and open .ssh up." So the approach: mount `~/.gitconfig` (ro or rw?) and `~/.ssh` (rw). Also possibly `~/.git-credentials`.

This is getting into design territory. Given the spec (cardine-profile.md) explicitly documented the "by absence" design and now we're reversing it, I should update:
1. `cardine-bwrap` — change the cardine profile block to mount `.ssh` and `.gitconfig`.
2. The spec `cardine-profile.md` — update the "why" and the "deliberately later" / cage table.
3. Possibly check scripts / proof.

But wait — I need to be careful. AGENTS.md says "Do exactly what the prompt says — no more, no less." The user asked to:
1. Continue the acp search and edit scripts using acp → cardine.
2. Open the doors to git and open .ssh up.

Let me first handle the clear, well-scoped task (acp → cardine edits in scripts), then handle the git/ssh change.

But I should clarify the git/ssh specifics briefly? The user gave a fairly clear directive: "open the doors to git and open .ssh up." Let me interpret reasonably:
- "open the doors to git" = allow git write/commit (present at least `~/.gitconfig` so identity is known).
- "open .ssh up" = make `~/.ssh` available (so ssh key auth to github works).

I think the safest interpretation for a sane working setup: mount `~/.gitconfig` and `~/.ssh` in the cardine profile. Let me decide ro vs rw. 

For `.ssh`: to clone/push over SSH, the agent needs to read the private key and write `known_hosts` (for host-key verification on first connect). Conventionally agents' cages make `.ssh` **rw** so they can push without prompts. Given "open .ssh up", I'll make it rw.

For git: mount `~/.gitconfig` so git has identity. Also GitHub via HTTPS uses `gh` (`~/.config/gh/hosts.yml`), and SSH uses `~/.ssh`. Since we're opening .ssh, the git auth flows through ssh. For `~/.gitconfig` with credential helpers pointing to the macOS keychain or gh... Let me keep it simple: mount `~/.gitconfig` (rw so git can update it, but it's config... rw is fine but unusual; ro could break `git config` writes by the agent. To "open the doors to git", rw is most open). 

Hmm, but I want to be conservative and not over-engineer. Let me present a brief decision to the user with a concrete proposal? The user has already given a directive twice, so they want action, not more questions. But the earlier guidance in AGENTS.md says ask one short question if unclear.

Actually, the AGENTS.md "three-place rule": "a change to the standard touches standard/<topic>.md, the kit/ file and sjablonen/<topic>.md." But this is lab/harness work, not standard/kit. So the three-place rule doesn't apply here.

Let me be pragmatic but not reckless. The git/ssh change affects:
1. `cardine-bwrap` (the cage mount logic) — the actual mechanism.
2. The spec `cardine-profile.md` (the design document) — for consistency.

Let me also reconsider: does opening git/ssh conflict with `check-secrets.sh` (which asserts secrets are not readable in the cage) or `check-bwrap-secrets.sh` (which asserts `~/.ssh` not readable)?

Yes — `check-secrets.sh` line 122 has `"$LAB_DIR/cardine-bwrap" -- /bin/bash -c 'ls -d "$HOME/.secrets" ...'` and asserts `~/.secrets` unreachable — that's `.secrets`, not `.ssh`, so fine. But `check-bwrap-secrets.sh` line 101 has probes `LEESBAAR $home/.ssh` and asserts it's NOT readable (line 218-222). And `check-bwrap-wide.sh` checks that `.ssh` is readable but not writable in wide mode with `CARDINE_BWRAP_PROFILE` pinned off.

So if I open `.ssh` in the *narrow cardine profile*, the `check-bwrap-secrets.sh` probes (which run with `unset CARDINE_BWRAP_PROFILE`, i.e., base narrow cage WITHOUT the cardine profile mounts) would still see `.ssh` closed. Good — the check pins off the profile, so it measures the base narrow cage, not cardine. So opening `.ssh` in the cardine profile won't break `check-bwrap-secrets.sh`.

But `cardine-status.sh` might have checks, and the spec's proof. And line 101 of check-bwrap-secrets probe only runs in the base cage with profile unset, so `.ssh` stays closed there. Good.

However — there's a subtle issue. The cardine profile mounts `.dsh` and `.config` as ro in the cardine block (lines 349-350). Now we're adding `.ssh` and `.gitconfig`. These need to be added as `ro_binds` (or binds) in the cardine profile block.

Wait, but is the base cage (without cardine profile) what actually runs for the user? The user's cardine profile sets `CARDINE_BWRAP_PROFILE=cardine`, so when dsh starts the runner, `cardine-bwrap` gets env `CARDINE_BWRAP_PROFILE=cardine` and mounts the cardine block. So the actual agent shell gets `.ssh` and `.gitconfig` open.

Let me now also reconsider: The user said "my other agent is complaining about it" — the git read-only by absence is causing the other agent trouble (can't commit). So opening git/ssh is to let the agent use git.

Now let me plan the concrete edits:

### Task 1: acp → cardine in scripts

Files in `packages/lab` that use `acp`:
- `install-lab.sh`:
  - Line 28 comment: "One profile per project root. The default is `acp`" → change to cardine. Actually the comment describes multi-profile support. Since we now have ONE profile `cardine`, line 28-32 should reflect that cardine is the default.
  - Line 32: `PROFILE_NAME="acp"` → `PROFILE_NAME="cardine"`
  - Line 665: `- id: acp` — this is the shared models patch provider-id (deepinfra model provider). NOT a DSH profile name. KEEP.
  - Line 688: comment "the acp profile is linked" → cardine
  - Line 703: `@deepseek-ai/dsh-acp-app` — upstream package bundle name. KEEP.
  - Line 783: comment "('DeepSeek Harness' and '(full)' both run acp" → this describes the key naming logic. Update.
  - Line 788: `: PROFILE === "acp" ? "DeepSeek Harness" : ...` — generic key-name logic. The CARDINE check (line 781) already handles cardine. The `acp` branch is now dead for our single-profile. I should keep the generic logic but it references "acp" as a special non-suffixed name. Since cardine now produces "DeepSeek Harness (cardine)" via CARDINE branch, the acp branch is unused. I can leave it or update. Leaving `PROFILE === "acp"` generic is harmless since it's generic multi-profile support. But the user said edit scripts using acp. This is a script reference. However, removing the acp special-case would change behavior for anyone still using acp. Since we consolidated to cardine, I could simplify. But to be safe and targeted per "Do exactly what the prompt says", I'll focus on the default name and comments. Actually, the check-dsh-schema uses `dsh-acp-app` (package name, keep).

Let me look at the root Makefile and any other scripts. Also let me check `docs` — but the user said "scripts". Let me also check the `packages/lab/README.md` — it's a README, not a script. Its acp references are ADR links (historical). Keep.

Wait, let me reconsider line 665 `- id: acp`. Let me look at its context — it's in the SHARED_MODELS heredoc. This `- id: acp` is the agent-config provider block within the shared model patch (dsh config). Is this a "profile name"? No — it's a DSH provider id in the model config. Actually, let me look more carefully. In install-lab.sh lines 655-674:

```
          - id: deepseek-ai/DeepSeek-V4-Flash-0731
            name: DeepSeek V4 Flash 0731 (DeepInfra)
          ...
- id: acp
  config:
    provider: deepinfra
    model: deepseek-ai/DeepSeek-V4.1-Flash-1017

- id: agent-default-model
  config:
    provider: deepinfra
    model: deepseek-ai/DeepSeek-V4.1-Flash-1017
```

This `- id: acp` is an agent-config block in the shared model patch, where `acp` is the ACP agent identity name. This is a dsh-internal identifier (the ACP session config), not a filesystem profile. It should be kept as-is — it's the upstream model/agent config, and renaming it to `cardine` could break model loading. Actually wait — is this the "profile name" conceptually? It's `- id: acp` for the agent config. Hmm. This is the shared model patch. Renaming this could be meaningful but risky. Let me keep `- id: acp`, `agent-default-model`, and `@deepseek-ai/dsh-acp-app` — these are dsh/upstream identifiers, not the DSH profile directory name.

So the actual profile-name `acp` occurrences to change:
- install-lab.sh line 32: `PROFILE_NAME="acp"` → `"cardine"`
- install-lab.sh line 28 comment
- install-lab.sh line 688 comment
- install-lab.sh line 783 comment (describes acp)
- install-lab.sh line 788: the key-name branch (generic)

Let me also double-check: are there other scripts/code OUTSIDE packages/lab? Let me grep the whole repo for `acp-profile` or `profile acp` or `--profile acp` (the actual invocation) in code.

Let me search for `--profile acp` and `profiles/acp` across the repo to find real profile references.

Let me do a broad grep for `\bacp\b` excluding docs to be thorough — but also the user's own `make check` message path. Let me search `--profile acp` and `/profiles/acp`.

Let me run that search to be complete.

### Task 2: git/ssh in cardine profile

Let me handle after confirming task 1 fully.

Let me run the additional search.
