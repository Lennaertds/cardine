#!/usr/bin/env bash
# cardine-review-pr.sh — one independent reviewer for one pull request.
#
#   bash packages/lab/cardine-review-pr.sh review <n> [--dry-run] [--wait SECS]
#                                       # start a reviewer subagent, wait, judge, act
#   bash packages/lab/cardine-review-pr.sh start <n> [--dry-run]   # request + wait + decide
#   bash packages/lab/cardine-review-pr.sh wait <n> [--dry-run]    # wait again
#   bash packages/lab/cardine-review-pr.sh <n> [--dry-run]         # run it inline (host terminal)
#   bash packages/lab/cardine-review-pr.sh setup                   # install the rules once
#
# TWO WAYS TO RUN, ONE PROTOCOL:
#   review  — an agent calls it. It writes the request and WAITS (a background
#             job; it exits with the decision). The agent then delegates the
#             request to a subagent with its own prompt, and the subagent writes
#             tmp/review/pr<n>.transcript. Exit: 0 merged, 3 approved but not
#             merged, 1 rejected, 2 failed — the agent never merges itself.
#   <n>     — a host terminal with a writable ~/.dsh (the merge path that does
#             not depend on a model). Reserved for the user and the scripts,
#             never for the agent: the agent cannot boot dsh (EROFS on
#             ~/.dsh/profiles).
# Under both: the reviewer is a role, not a second harness — prompts/
# pr-reviewer.md + one file installed as the profile's AGENTS.md
# (prompts/cardine-reviewer.AGENTS.md). Same cage, same tools, same writes.
#
# How it starts: a sibling, not a child. The API key is in ~/.dsh/.env and dsh
# reads it at boot; the cage masks that file, so nothing the agent spawns can
# have it. A subagent spawned by the agent inherits the agent's model session,
# so it needs no key either; user-space Zed siblings are the terminal-only path.
# No key is ever forwarded.
#
# How they talk: two files in tmp/review/ (in the repo, gitignored, visible to
# bash AND the file tools). `start` writes pr<n>.request and waits for
# pr<n>.transcript, then gates and decides. Nothing else crosses.
#
# The reviewer never merges. review-decision.sh merges only on APPROVED + a
# green host gate + no --dry-run; the merge happens in `wait`, which is the
# reviewer's caller (the caller's user for a subagent), not the reviewer.
#
# Exit status: 0 merged, 3 approved but held (dry run or a red gate — read the
#              Decision line), 1 rejected, 2 setup or run failure.
set -euo pipefail

SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_NAME="${CARDINE_REVIEWER_PROFILE:-cardine-reviewer}"
PROMPT="${SELF_DIR}/prompts/pr-reviewer.md"
# Installed as the profile's AGENTS.md: a user-global file wins the instruction
# chain by being broader, so the repo root AGENTS.md no longer reaches the
# reviewer. This is the "own box, own rules" half of the reviewer.
PROFILE_INSTRUCTIONS="${SELF_DIR}/prompts/cardine-reviewer.AGENTS.md"
REPO_ROOT="$(git -C "$SELF_DIR" rev-parse --show-toplevel 2>/dev/null || pwd)"

say() { printf '%s\n' "$*"; }
die() { printf 'cardine-review-pr: %s\n' "$*" >&2; exit 2; }

# Two different things, do not merge them:
#   - the REVIEWER runs inside cardine-bwrap, like the dev agent: same tools,
#     same writes. It is a role, not a cage.
#   - only the INLINE `<n>` path boots dsh, which needs a writable ~/.dsh (the
#     boot writes cordis.yml there). A cage cannot do that (measured
#     EROFS ~/.dsh/profiles/.../cordis.yml), so the agent uses `review` +
#     `wait` and the terminal uses `<n>`.
# An uncaged reviewer was tried (danger-full-access, 2026-12-11) to get around
# the second, and it is exactly the wrong trade: the reviewer would read
# ~/.dsh/.env and every secret. The cage is the point, not the obstacle.
reviewer_ready() {
    local dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    if [[ -e "$dir" ]] && [[ ! -w "$dir" ]]; then
        die "cannot write $dir — run the reviewer from the host (the cage mounts ~/.dsh read-only)"
    fi
    command -v gh >/dev/null 2>&1 || die "gh not on PATH — the reviewer cannot read the PR"
}

# The non-booting path needs the installed rules to be current (a stale
# AGENTS.md makes the subagent read the dev rules). Written into the install in
# a worktree; the setup hint assumes the main checkout.
installed_ready() {
    local dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    [[ -f "$PROFILE_INSTRUCTIONS" ]] || die "reviewer prompt missing: $PROFILE_INSTRUCTIONS"
    command -v gh >/dev/null 2>&1 || die "gh not on PATH — the runner could not read or act on the PR"
    # A stale install is the silent failure: the reviewer silently falls back
    # to the dev AGENTS.md. Compare, do not guess.
    cmp -s "$PROFILE_INSTRUCTIONS" "$dir/AGENTS.md" 2>/dev/null \
        || die "reviewer AGENTS.md missing or stale — run from your terminal: bash ${REPO_ROOT}/packages/lab/cardine-review-pr.sh setup"
}

setup() {
    command -v dsh >/dev/null 2>&1 || die "dsh not on PATH"
    local dir base_dir
    dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    base_dir="${DSH_HOME:-$HOME/.dsh}/profiles/cardine"
    mkdir -p "$dir" 2>/dev/null || die "cannot create $dir — run setup from the host"
    [[ -f "$base_dir/cordis.patch.yml" ]] \
        || die "no $base_dir/cordis.patch.yml — run install-lab.sh first; the reviewer profile IS the cardine config"
    # The reviewer profile is the cardine config, byte for byte, plus one file:
    # its own AGENTS.md. Same cage, same tools, same writes — no second harness
    # to drift (the old overlay said danger-full-access once and nobody saw it).
    # Copy, do not symlink: dsh composes from the profile dir.
    cp "$base_dir/cordis.patch.yml" "$dir/cordis.patch.yml"
    cp "$base_dir/package.json" "$dir/package.json" 2>/dev/null || true
    rm -f "$dir/reviewer.patch.yml"
    [[ -f "$PROFILE_INSTRUCTIONS" ]] || die "reviewer instructions missing: $PROFILE_INSTRUCTIONS"
    cp "$PROFILE_INSTRUCTIONS" "$dir/AGENTS.md"
    say "reviewer profile = the cardine config + reviewer AGENTS.md ($dir)"
    say "Zed entry: --profile ${PROFILE_NAME} --patch ~/.dsh/shared/models.patch.yml, env CARDINE_BWRAP_PROFILE=cardine"
}

run_review() {
    local pr="${1:?PR number required}"
    [[ "$pr" =~ ^[0-9]+$ ]] || die "PR number must be numeric, got '$pr'"
    shift
    local dry=0 notify=1
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=1 ;;
            --no-notify) notify=0 ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    [[ -f "$PROMPT" ]] || die "reviewer prompt missing: $PROMPT"
    local dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    installed_ready
    # Booting dsh writes cordis.yml into the profile dir: only reachable from
    # the host. Say so before the EROFS stack trace does.
    [[ -w "$dir" ]] || die "cannot boot dsh from here ($dir is read-only) — the agent path is: $0 review $pr (empty transcript) started as a background job"

    local base task
    base="$(pr_base "$pr")"
    task="$(build_task "$pr" "$base" "$dry")"

    local out rc=0 started ended events
    local gate="${SELF_DIR}/cardine-review-gate.sh"
    started="$(date +%s)"
    events="$(mktemp "${TMPDIR:-/tmp}/cardine-review.XXXXXX")"
    # The terminal gets one line; the event stream and the full text go into
    # the log. --verbose keeps the old behaviour for debugging.
    # The DeepInfra route lives in the shared patch, not in any profile: without
    # it the reviewer falls back to the bundled DeepSeek catalog and the
    # DeepInfra key is rejected (AUTH, measured 2026-12-11).
    local shared="${DSH_HOME:-$HOME/.dsh}/shared/models.patch.yml"
    [[ -f "$shared" ]] || die "no shared model patch at $shared — the reviewer would use the wrong provider"
    # Plain text on stdout, not --json: the --json projection caps every event
    # at 8 KiB and truncates exactly the diffs the reviewer spent calls on
    # (measured 2026-12-11: "truncated":true on the PR diff). The gate counts
    # tool calls from the `tool_call` card by default, not from that stream.
    #
    # The key is NOT forwarded, deliberately: dsh boots from the host
    # environment and reads ~/.dsh/.env itself. Nothing in this script ever
    # holds or passes the key. This path is terminal-only (see reviewer_ready).
    out="$(cd "$REPO_ROOT" && dsh --profile "$PROFILE_NAME" \
        --patch "$shared" - <<<"$task" 2>&1)" || rc=$?
    ended="$(date +%s)"
    printf '%s\n' "$out" >"$events"
    [[ "${VERBOSE:-0}" == 1 ]] && say "$out"
    ( write_log "$pr" "$dry" "$task" "$out" "$rc" "$((ended - started))" "$events" "$base" )
    local status_line
    status_line="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' <<<"$out" | tail -1 || true)"
    say "${status_line:-STATUS: (none)}"
    local log_path="$REPO_ROOT/docs/work/reviews/$(ls -t "$REPO_ROOT/docs/work/reviews" | grep -- "-pr${pr}.md$" | head -1)"
    # The deterministic half: tool-call count plus the gate run on the host.
    # It never touches the branch; its exit code only says whether an automatic
    # merge is allowed, which review-decision.sh below turns into an action.
    local gate_rc=0 why
    bash "$gate" "$((ended - started))" "$log_path" "$events" "$log_path" || gate_rc=$?
    # The decision, then the merge when — and only when — the table says so.
    # The reviewer never merges: its REJECTED is final (and becomes a PR
    # comment), its APPROVED is a proposal that needs the host gate. Both halves
    # are written into the log, so the PR carries its own reason.
    local final_status merge_rc=0 line
    final_status="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' <<<"$out" | tail -1 | sed 's/^STATUS: \([A-Z]*\).*/\1/' || true)"
    line="$(bash "${SELF_DIR}/review-decision.sh" "${final_status:-none}" "$gate_rc" "$([[ "$dry" -eq 1 ]] && echo dry || true)")"
    {
        printf '\n## Decision (host)\n\n'
        printf -- '- **Reviewer verdict:** %s\n' "${final_status:-none}"
        printf -- '- **Host gate:** exit %s\n' "$gate_rc"
        printf -- '- **Action:** %s\n' "$line"
    } >>"$log_path"
    case "$line" in
        merge\ real\ *)
            gh pr merge "$pr" --squash --delete-branch >/dev/null 2>&1 || merge_rc=$?
            printf -- '- **Merge:** %s\n' "$([[ "$merge_rc" -eq 0 ]] && echo 'done (--squash --delete-branch)' || echo "FAILED, exit $merge_rc")" >>"$log_path"
            ;;
        hold*)
            # The author reads the PR, not the log: the findings go there.
            if [[ "${final_status:-none}" == REJECTED ]]; then
                local body
                body="$(sed -n '/^## Findings/,/^## Evidence/p' <<<"$out" | sed '${/^## Evidence$/d;}')"
                [[ -n "$body" ]] || body="$(sed -n '/^## Findings/,/^STATUS:/p' <<<"$out")"
                gh pr comment "$pr" --body "${body:-Reviewer rejected without a findings block; see docs/work/reviews.}" >/dev/null 2>&1 || true
                printf -- '- **PR comment:** %s\n' 'posted (findings)' >>"$log_path"
            fi
            ;;
    esac
    why="$(sed -n '/^Blocking:/,/^```/p' "$log_path" | grep '^- ' | head -2 | tr '\n' ' ')"
    if [[ "$gate_rc" -eq 0 ]]; then
        say "gate: auto-merge allowed"
    else
        say "gate: NO auto-merge — ${why:-see the Gate block in the log}"
    fi
    rm -f "$events"
    if [[ "$line" == merge\ real\ * && "$merge_rc" -ne 0 ]]; then
        notify "$notify" "PR #${pr}: merge failed" "gh pr merge exited ${merge_rc}" critical
        return 2
    fi
    if [[ "$rc" -ne 0 ]]; then
        notify "$notify" "PR #${pr} reviewer failed (exit ${rc})" \
            "$(grep '^dsh:' <<<"$out" | tail -1 || true)" critical
        return 2
    fi
    local status
    status="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' <<<"$out" | tail -1 || true)"
    if [[ -z "$status" ]]; then
        notify "$notify" "PR #${pr}: reviewer gave no verdict" "no STATUS line — check the run" critical
        return 2
    fi
    case "$status" in
        STATUS:\ MERGED*|STATUS:\ APPROVED*)
            # A merge was attempted above; only its result counts.
            if [[ "$line" == merge\ real\ * && "$merge_rc" -eq 0 ]]; then
                notify "$notify" "PR #${pr} merged" "${status#*| }"
                return 0
            fi
            notify "$notify" "PR #${pr}: no merge — $line" "${status#*| }" critical
            return 2
            ;;
        *)
            notify "$notify" "PR #${pr} rejected" "${status#*| }" critical
            return 1
            ;;
    esac
}

# One file per run, in the repo, so a verdict can be re-read after the fact
# and a false one can be spotted later. The log is the transcript, not a
# summary: nothing is rewritten on the way in.
write_log() {
    local pr="$1" dry="$2" task="$3" out="$4" rc="$5" secs="$6" events="${7:-}" base="${8:-}"
    local log_dir="$REPO_ROOT/docs/work/reviews"
    local stamp log verdict
    stamp="$(date -u +%Y-%m-%dT%H-%M-%SZ)"
    log="$log_dir/${stamp}-pr${pr}.md"
    verdict="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' <<<"$out" | tail -1 || true)"
    [[ -d "$log_dir" ]] || die "log folder missing: $log_dir — a stale checkout? The folder is part of this branch; run 'git checkout' from your terminal and never from the agent"
    {
        printf '# Review of PR #%s\n\n' "$pr"
        printf -- '- **Run:** %s (UTC), %s\n' "$stamp" "$([[ "$dry" -eq 1 ]] && echo 'dry run — nothing merged' || echo 'real run — may merge')"
        printf -- '- **Commit:** %s\n' "$(git -C "$REPO_ROOT" rev-parse HEAD)"
        printf -- '- **Branch:** %s\n' "$(git -C "$REPO_ROOT" symbolic-ref --short HEAD 2>/dev/null || echo detached)"
        printf -- '- **Base:** %s\n' "${base:-unknown}"
        printf -- '- **Exit code:** %s\n' "$rc"
        printf -- '- **Duration:** %ss\n' "$secs"
        printf -- '- **Verdict:** %s\n\n' "${verdict:-none}"
        printf '## Task handed to the reviewer\n\n```\n%s\n```\n\n' "$task"
        printf '## Transcript\n\n```\n%s\n```\n' "$out"
        if [[ -n "$events" && -f "$events" ]]; then
            printf '\n## Event stream (--json)\n\n```jsonl\n%s\n```\n' "$(cat "$events")"
        fi
    } >"$log"
    say "log: ${log#"$REPO_ROOT"/}" >&2
}

notify() {
    local on="$1" title="$2" body="$3" urgency="${4:-normal}"
    if [[ "$on" -eq 1 ]] && command -v notify-send >/dev/null 2>&1; then
        notify-send -u "$urgency" "$title" "$body" || true
    fi
}

# The base is the PR's own base branch, not a guess: a stacked PR (#8 on
# feat/sandbox-git-doors) was reviewed against main and the reviewer would
# have called the stack's own commits "unrelated edits". gh works from inside
# the cage (hosts.yml is bound read-only), so this needs no key.
pr_base() {
    local pr="$1" base
    base="$(gh pr view "$pr" --json baseRefName -q .baseRefName 2>/dev/null || true)"
    [[ -n "$base" ]] || die "cannot read the base branch of PR #$pr (gh pr view) — is the PR open?"
    printf '%s\n' "$base"
}

# One task text for both ways to run: the direct `dsh` call here, and the
# request file a subagent (or the terminal's Zed sibling) picks up. If these
# ever differ, the two paths review different things. The transcript path is in
# the task itself: the reviewer must write its answer, not print it.
build_task() {
    local pr="$1" base="$2" dry="$3" transcript="${4:-}" task
    task="$(cat "$PROMPT")

PR number: ${pr}
Repository: ${REPO_ROOT} (origin: $(git -C "$REPO_ROOT" remote get-url origin))
Base branch: ${base}"
    [[ -n "$transcript" ]] && task+=$'\n'"Write your whole answer (all three blocks) to: ${transcript}"
    if [[ "$dry" -eq 1 ]]; then
        task+=$'\n\nDRY RUN: inspect only. Answer STATUS: APPROVED or STATUS: REJECTED.'
    fi
    printf '%s\n' "$task"
}

# The hand-off folder lives INSIDE the repo (tmp/ is gitignored): every layer
# can see it — the agent's bash, the agent's read tool, and the uncaged sibling
# on the host. Measured 2026-12-11: $XDG_RUNTIME_DIR was writable by bash but
# invisible to the agent's own file tools, so a shared /tmp lost half the loop.
request_dir() {
    local d="${CARDINE_REVIEW_DIR:-${REPO_ROOT}/tmp/review}"
    mkdir -p "$d" 2>/dev/null || die "cannot create $d — set CARDINE_REVIEW_DIR to a writable folder"
    printf '%s\n' "$d"
}

# The protocol, one file per request, no IPC and no steering:
#   <dir>/pr<n>.request    the exact task text (what a headless run would get)
#   <dir>/pr<n>.transcript the reviewer's answer — written, not printed
#   <dir>/pr<n>.phase      the caller's step, so the caller can be pointed at it
# Nothing in the files is secret: no side ever holds a key.
cmd_request() {
    local pr="${1:?PR number required}" dry=0 phase="reviewer"
    shift
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=1 ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    [[ "$pr" =~ ^[0-9]+$ ]] || die "PR number must be numeric, got '$pr'"
    local base task dir transcript
    base="$(pr_base "$pr")"
    dir="$(request_dir)"
    transcript="$dir/pr${pr}.transcript"
    task="$(build_task "$pr" "$base" "$dry" "$transcript")"
    printf '%s\n' "$task" >"$dir/pr${pr}.request"
    printf '%s\n' "$phase" >"$dir/pr${pr}.phase"
    rm -f "$dir/pr${pr}.transcript"
    say "request: $dir/pr${pr}.request"
    if [[ "$phase" == reviewer ]]; then
        say "next: hand that file to a reviewer subagent — subagent(prompt: \"Read $dir/pr${pr}.request and do exactly what it says. Write your entire answer to $transcript.\") — then run: bash $0 wait $pr"
    else
        say "next: the caller is waiting on $transcript; it judges and acts when the file lands"
    fi
}

# Wait for the sibling to write its answer. Polling a file is all there is to
# it: no IPC, no steering, no state beyond the two files. The timeout exists so
# a forgotten thread does not hang the caller forever; re-running `wait` picks
# the answer up whenever it lands.
cmd_wait() {
    local pr="${1:?PR number required}" phase=""
    shift
    local timeout=900
    if [[ "${1:-}" =~ ^[0-9]+$ ]]; then timeout="$1"; shift; fi
    local dry=0
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=1 ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    [[ "$pr" =~ ^[0-9]+$ ]] || die "PR number must be numeric, got '$pr'"
    installed_ready
    local dir t
    dir="$(request_dir)"
    # The phase says whose turn it is, for anyone who finds the files later.
    if [[ -f "$dir/pr${pr}.phase" ]]; then
        phase="$(head -1 "$dir/pr${pr}.phase")"
    fi
    [[ -n "$phase" ]] || phase="reviewer"
    [[ -s "$dir/pr${pr}.request" ]] || die "no request for PR #$pr — run: $0 start $pr"
    if [[ ! -s "$dir/pr${pr}.transcript" ]]; then
        local prompt="it has not started yet — hand $dir/pr${pr}.request to a reviewer subagent"
        if [[ "$phase" != reviewer ]]; then
            prompt="the reviewer subagent is writing ${dir}/pr${pr}.transcript; wait for that message"
        fi
        [[ "$timeout" -eq 0 ]] && die "not judging yet: $prompt"
        say "waiting up to ${timeout}s for $dir/pr${pr}.transcript …"
        for ((t = 0; t < timeout; t += 3)); do
            [[ -s "$dir/pr${pr}.transcript" ]] && break
            sleep 3
        done
    fi
    [[ -s "$dir/pr${pr}.transcript" ]] || die "no answer after ${timeout}s — $prompt, then re-run: $0 wait $pr"
    if [[ "$dry" -eq 1 ]]; then
        cmd_from_transcript "$pr" --dry-run
    else
        cmd_from_transcript "$pr"
    fi
}

# The agent's one command: write the request, wait, judge, act. Prints the
# Decision block. It runs as a background job because it waits; the empty
# transcript right after start means "start a reviewer subagent now".
cmd_start() {
    local pr="${1:?PR number required}"
    shift
    local timeout="${CARDINE_REVIEW_TIMEOUT:-900}" dry=()
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=(--dry-run) ;;
            --wait=*) timeout="${arg#--wait=}" ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    cmd_request "$pr" "${dry[@]}" --phase=reviewer
    cmd_wait "$pr" "$timeout" "${dry[@]}"
}

# Judge a transcript produced anywhere (normally by the sibling) and act on it.
cmd_from_transcript() {
    local pr="${1:?PR number required}" dry=0
    shift
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=1 ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    [[ "$pr" =~ ^[0-9]+$ ]] || die "PR number must be numeric, got '$pr'"
    local dir out rc=0
    dir="$(request_dir)"
    [[ -s "$dir/pr${pr}.request" ]] || die "no request for PR #$pr — run: $0 request $pr first"
    [[ -f "$dir/pr${pr}.transcript" ]] || die "no transcript yet at $dir/pr${pr}.transcript — the reviewer has not written its answer"
    out="$(cat "$dir/pr${pr}.transcript")"
    ( write_log "$pr" "$dry" "$(cat "$dir/pr${pr}.request")" "$out" "$rc" 0 "" "$(pr_base "$pr")" )
    local log_path
    log_path="$REPO_ROOT/docs/work/reviews/$(ls -t "$REPO_ROOT/docs/work/reviews" | grep -- "-pr${pr}.md$" | head -1)"
    local gate_rc=0 final_status line
    bash "$SELF_DIR/cardine-review-gate.sh" 0 "$log_path" - "$log_path" || gate_rc=$?
    final_status="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' <<<"$out" | tail -1 | sed 's/^STATUS: \([A-Z]*\).*/\1/' || true)"
    line="$(bash "$SELF_DIR/review-decision.sh" "${final_status:-none}" "$gate_rc" "$([[ "$dry" -eq 1 ]] && echo dry || true)")"
    {
        printf '\n## Decision (host)\n\n'
        printf -- '- **Reviewer verdict:** %s\n' "${final_status:-none}"
        printf -- '- **Host gate:** exit %s\n' "$gate_rc"
        printf -- '- **Action:** %s\n' "$line"
    } >>"$log_path"
    say "${final_status:-STATUS: (none)}"
    say "decision: $line"
    # The runner decides: merge real (APPROVED + host gate green + not
    # --dry-run) is the only line this script acts on, and the reviewer's
    # caller — the agent, a user of its subagent — is what runs it.
    if [[ "$line" == merge\ real\ * ]]; then
        local merge_rc=0
        gh pr merge "$pr" --squash --delete-branch >/dev/null 2>&1 || merge_rc=$?
        printf -- '- **Merge:** %s\n' "$([[ "$merge_rc" -eq 0 ]] && echo 'done (--squash --delete-branch)' || echo "FAILED, exit $merge_rc")" >>"$log_path"
        if [[ "$merge_rc" -ne 0 ]]; then
            say "merge: FAILED, exit $merge_rc — see the Decision block"
            return 2
        fi
        say "merged: PR #$pr (--squash --delete-branch)"
        return 0
    fi
    if [[ "$final_status" == REJECTED ]]; then
        local body
        body="$(sed -n '/^## Findings/,/^## Evidence/p' <<<"$out" | sed '${/^## Evidence$/d;}')"
        [[ -n "$body" ]] || body="$(sed -n '/^## Findings/,/^STATUS:/p' <<<"$out")"
        gh pr comment "$pr" --body "${body:-Reviewer rejected without a findings block; see docs/work/reviews.}" >/dev/null 2>&1 || true
        printf -- '- **PR comment:** %s\n' 'posted (findings)' >>"$log_path"
        return 1
    fi
    # Approved but held: dry run, or a gate red for reasons the reviewer did not
    # name. Neither is a rejection, so neither exits 1.
    return 3
}

case "${1:-}" in
    setup) setup ;;
    request) shift; cmd_request "$@" ;;
    wait) shift; cmd_wait "$@" ;;
    start) shift; cmd_start "$@" ;;
    review) shift; cmd_start "$@" ;;
    from-transcript) shift; cmd_from_transcript "$@" ;;
    ""|-h|--help|help)
        sed -n '2,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    *) run_review "$@" ;;
esac
