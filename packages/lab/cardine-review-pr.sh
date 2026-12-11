#!/usr/bin/env bash
# cardine-review-pr.sh — one independent reviewer for one pull request.
#
#   bash packages/lab/cardine-review-pr.sh <pr-number> [--dry-run] [--no-notify]
#
# The reviewer is a FRESH headless dsh profile (its own session, no chat
# history): it gets the PR number and packages/lab/prompts/pr-reviewer.md, and
# nothing from the agent that opened the PR. It either merges
# (`gh pr merge --squash --delete-branch`) or rejects and comments.
#
# This script needs a writable ~/.dsh: the dsh boot writes cordis.yml into the
# profile dir on every start. That is why it runs from your terminal, and why
# the agent cannot start the reviewer from inside its cage. It has two jobs:
#   setup    create the headless profile + reviewer overlay (idempotent)
#   review   run the reviewer and report the STATUS line
#
# Design notes:
#   - The reviewer runs under dsh, not under cardine-bwrap. headless mounts its
#     own sandbox provider; the cardine cage runner cannot nest a second PTY.
#   - The reviewer inherits DEEPSEEK_API_KEY from the caller and nothing else:
#     a cage strips .env, so the key can only come from the parent process.
#   - `--dry-run` never merges: the prompt says so and the merge line is
#     removed from the task.
#   - Exit status: 0 merged/approved, 1 rejected, 2 setup or run failure.
set -euo pipefail

SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_NAME="${CARDINE_REVIEWER_PROFILE:-cardine-reviewer}"
PROMPT="${SELF_DIR}/prompts/pr-reviewer.md"
OVERLAY="${SELF_DIR}/prompts/pr-reviewer-profile.patch.yml"
# Installed as the profile's AGENTS.md: a user-global file wins the instruction
# chain by being broader, so the repo root AGENTS.md no longer reaches the
# reviewer. This is the "own box, own rules" half of the reviewer.
PROFILE_INSTRUCTIONS="${SELF_DIR}/prompts/cardine-reviewer.AGENTS.md"
REPO_ROOT="$(git -C "$SELF_DIR" rev-parse --show-toplevel 2>/dev/null || pwd)"

say() { printf '%s\n' "$*"; }
die() { printf 'cardine-review-pr: %s\n' "$*" >&2; exit 2; }

# Two different things, do not merge them:
#   - the REVIEWER must run inside cardine-bwrap (read-only), so it has no more
#     reach than the agent it judges;
#   - the RUNNER must be able to start it, which needs a writable ~/.dsh (the
#     dsh boot writes cordis.yml there). A cage cannot do that, so `review`
#     starts from your terminal and `request` hands the work to a sibling
#     started by Zed.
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

# The reviewer must be caged. The overlay is the only thing that decides that,
# and it was open once (danger-full-access) without anyone noticing. A static
# check of the installed overlay: cheap, and it fails at review time, not in
# production.
check_reviewer_cage() {
    local overlay="$1"
    grep -qE '^\s+mode:\s*danger-full-access' "$overlay" \
        && die "the reviewer overlay sets danger-full-access — the reviewer must run in cardine-bwrap (see prompts/pr-reviewer-profile.patch.yml)"
    grep -q 'cardine-bwrap' "$overlay" \
        || die "the reviewer overlay has no cardine-bwrap runner — the reviewer must run in the cage"
    return 0
}

setup() {
    command -v dsh >/dev/null 2>&1 || die "dsh not on PATH"
    mkdir -p "${DSH_HOME:-$HOME/.dsh}/profiles" 2>/dev/null \
        || die "cannot create the profile directory — run setup from the host"
    local dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    # The CLI cannot create a profile in this release (it fails closed on the
    # mkdir of the profile dir), so the manifest is written here; initProfile
    # leaves an existing manifest alone.
    mkdir -p "$dir"
    if [[ ! -f "$dir/package.json" ]]; then
        cat >"$dir/package.json" <<EOF
{
  "name": "dsh-profile-${PROFILE_NAME}",
  "private": true,
  "dependencies": {},
  "dsh": { "profile": { "bundles": ["@deepseek-ai/dsh-base", "@deepseek-ai/dsh-headless"] } }
}
EOF
        say "created $dir/package.json"
    fi
    # The overlay is installed with the repo path filled in, so a moved repo
    # only needs `setup` again.
    # A stale overlay is the likely cause of a reviewer that "cannot check
    # anything"; overwrite unconditionally and copy every time.
    rm -f "$dir/reviewer.patch.yml"
    # Escape the replacement: '&' (and a backslash) would otherwise expand to
    # the matched text, so a repo path containing them broke the overlay.
    local repo_esc
    repo_esc="$(printf '%s\n' "$REPO_ROOT" | sed 's/[&\\]/\\&/g')"
    sed "s#\${REPO_ROOT}#${repo_esc}#g" "$OVERLAY" >"$dir/reviewer.patch.yml"
    say "wrote $dir/reviewer.patch.yml (repo: $REPO_ROOT)"
    check_reviewer_cage "$dir/reviewer.patch.yml"
    say "reviewer cage: cardine-bwrap, workspace read-only, no ssh-agent"
    say "the launcher must pass the cage knobs as env (a nested cage inherits nothing):"
    say '  "CARDINE_BWRAP_PROFILE": "cardine", "CARDINE_BWRAP_READONLY": "1", "CARDINE_BWRAP_NO_AGENT": "1"'
    [[ -f "$PROFILE_INSTRUCTIONS" ]] || die "reviewer instructions missing: $PROFILE_INSTRUCTIONS"
    cp "$PROFILE_INSTRUCTIONS" "$dir/AGENTS.md"
    say "wrote $dir/AGENTS.md (reviewer rules instead of the repo's)"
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
    reviewer_ready
    local dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    [[ -f "$dir/reviewer.patch.yml" ]] || die "reviewer profile missing — run: $0 setup"
    # A stale install is the silent failure: the reviewer silently falls back
    # to the dev AGENTS.md. Compare, do not guess.
    cmp -s "$PROFILE_INSTRUCTIONS" "$dir/AGENTS.md" 2>/dev/null \
        || die "reviewer AGENTS.md missing or stale — run: $0 setup"
    check_reviewer_cage "$dir/reviewer.patch.yml"

    # The base is the PR's own base branch, not a guess: a stacked PR (#8 on
    # feat/sandbox-git-doors) was reviewed against main and the reviewer would
    # have called the stack's own commits "unrelated edits".
    local base
    base="$(gh pr view "$pr" --json baseRefName -q .baseRefName 2>/dev/null || true)"
    [[ -n "$base" ]] || die "cannot read the base branch of PR #$pr (gh pr view) — is the PR open?"

    local task
    task="$(cat "$PROMPT")

PR number: ${pr}
Repository: ${REPO_ROOT} (origin: $(git -C "$REPO_ROOT" remote get-url origin))
Base branch: ${base}"
    if [[ "$dry" -eq 1 ]]; then
        task+=$'\n\nDRY RUN: inspect only. Answer STATUS: APPROVED or STATUS: REJECTED.'
    fi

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
    # The key: a cage strips .env, so the reviewer cannot find the API key by
    # itself — it can only inherit it from the process that starts it. The
    # agent's cage DOES have it in its environment (that is how the agent
    # thinks), so exactly that one variable is handed over; everything else
    # (SSH_AUTH_SOCK, the rest of the env) stays with the caller.
    # Not "you started it wrong": the key normally lives only inside the agent's
    # cage (the dsh process that the Zed agent server started), so a plain
    # terminal has no way to see it. Say where it can come from, in order.
    [[ -n "${DEEPSEEK_API_KEY:-}" ]] || die "no DEEPSEEK_API_KEY in this environment — the reviewer cannot reach the model without it. Give this shell one of:
  - ask the agent: 'run the reviewer for PR $pr' (its cage has the key);
  - key file:  printf 'DEEPSEEK_API_KEY=%s\\n' '<key>' > ${DSH_HOME:-$HOME/.dsh}/.env && chmod 600 ${DSH_HOME:-$HOME/.dsh}/.env   (dsh reads it at boot; also fixes every other headless run);
  - one shot:  DEEPSEEK_API_KEY=<key> bash $0 $pr"
    out="$(cd "$REPO_ROOT" && DEEPSEEK_API_KEY="$DEEPSEEK_API_KEY" \
        dsh --profile "$PROFILE_NAME" \
        --patch "$shared" \
        --patch "$dir/reviewer.patch.yml" - <<<"$task" 2>&1)" || rc=$?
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
            if [[ "$line" == merge\ real\ * ]]; then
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

case "${1:-}" in
    setup) setup ;;
    ""|-h|--help|help)
        sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    *) run_review "$@" ;;
esac
