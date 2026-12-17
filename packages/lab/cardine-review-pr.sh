#!/usr/bin/env bash
# cardine-review-pr.sh — one independent reviewer for one pull request.
#
#   bash packages/lab/cardine-review-pr.sh start <n> [--dry-run]   # request + wait + decide
#   bash packages/lab/cardine-review-pr.sh auto <n> [--dry-run]    # automated: calls LLM gateway daemon
#   bash packages/lab/cardine-review-pr.sh wait <n> [--dry-run]    # wait again
#   bash packages/lab/cardine-review-pr.sh <n> [--dry-run]         # run it inline
#   bash packages/lab/cardine-review-pr.sh setup                   # install the rules once
#
# THERE IS NO SEPARATE REVIEWER HARNESS. The reviewer is the normal `cardine`
# profile — same cage, same tools, same writes — plus one file installed as its
# AGENTS.md (prompts/cardine-reviewer.AGENTS.md): reviewer rules instead of dev
# rules. Everything else is the repo's, not a second profile to keep in sync.
#
# How it starts: a sibling, not a child. The API key is in ~/.dsh/.env and dsh
# reads it at boot; the cage masks that file, so nothing the agent spawns can
# have it. So Zed starts the reviewer (agent_servers entry "DeepSeek Harness
# (cardine-reviewer)" -> --profile cardine-reviewer + this repo's AGENTS.md),
# and it boots like the agent's own server. No key is ever forwarded.
#
# How they talk: two files in tmp/review/ (in the repo, gitignored, visible to
# bash AND the read tool). `start` writes pr<n>.request and waits for
# pr<n>.transcript, then gates and decides. Nothing else crosses.
#
# The reviewer never merges. review-decision.sh merges only on APPROVED + a
# green host gate + no --dry-run.
#
# Exit status: 0 approved, 1 rejected, 2 setup or run failure.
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

# A fence longer than any opening backtick run in the text, including a
# line like ```bash. The review log quotes the task and the transcript; a
# short fence that a line inside can close makes `make links` fail.
md_fence() {
    local text="$1" n=3 line ticks
    while IFS= read -r line; do
        if [[ "$line" =~ ^(\`+) ]]; then
            ticks="${#BASH_REMATCH[1]}"
            (( ticks >= n )) && n=$(( ticks + 1 ))
        fi
    done <<<"$text"
    printf '%*s' "$n" '' | tr ' ' '`'
}

# Shared readiness checks for automated and sibling paths.
runner_ready() {
    [[ -f "$PROMPT" ]] || die "reviewer prompt missing: $PROMPT"
    command -v gh >/dev/null 2>&1 || die "gh not on PATH — the runner could not read or act on the PR"
    [[ -d "$REPO_ROOT/docs/work/reviews" ]] || die "log folder missing: $REPO_ROOT/docs/work/reviews — run from the main checkout, not a worktree"
}

# Two different things, do not merge them:
#   - the REVIEWER runs inside cardine-bwrap, like the dev agent: same tools,
#     same writes. It is a role, not a cage.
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
    reviewer_ready
    local dir="${DSH_HOME:-$HOME/.dsh}/profiles/${PROFILE_NAME}"
    # A stale install is the silent failure: the reviewer silently falls back
    # to the dev AGENTS.md. Compare, do not guess.
    cmp -s "$PROFILE_INSTRUCTIONS" "$dir/AGENTS.md" 2>/dev/null \
        || die "reviewer AGENTS.md missing or stale — run: $0 setup"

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
    # The key is NOT forwarded, deliberately. The reviewer is a *sibling*:
    # `dsh --profile cardine-reviewer` started by Zed boots once, the same
    # way the agent's own server did, and reads ~/.dsh/.env itself. Nothing
    # in this script ever holds or passes the key, and the cage never needs to.
    # A caller that has no key (a plain terminal) uses the sibling instead:
    #   `request` writes the task file, the Zed entry runs the reviewer, and
    #   `from-transcript` judges what it wrote. See the "Two ways to run" note.
    out="$(cd "$REPO_ROOT" && dsh --profile "$PROFILE_NAME" \
        --patch "$shared" - <<<"$task" 2>&1)" || rc=$?
    ended="$(date +%s)"
    printf '%s\n' "$out" >"$events"
    [[ "${VERBOSE:-0}" == 1 ]] && say "$out"
    # Not a subshell: write_log sets REVIEW_LOG and REVIEW_LOG_REL for this shell.
    write_log "$pr" "$dry" "$task" "$out" "$rc" "$((ended - started))" "$events" "$base"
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
    local head_branch body
    head_branch="$(pr_head "$pr")"
    case "$line" in
        merge\ real\ *)
            gh pr merge "$pr" --squash --delete-branch >/dev/null 2>&1 || merge_rc=$?
            printf -- '- **Merge:** %s\n' "$([[ "$merge_rc" -eq 0 ]] && echo 'done (--squash --delete-branch)' || echo "FAILED, exit $merge_rc")" >>"$log_path"
            if [[ "$dry" -eq 0 && "$merge_rc" -eq 0 ]]; then
                cleanup_merged_branch "$head_branch"
            fi
            ;;
        hold*)
            # The author reads the PR, not the log: the findings go there,
            # and onto the spec when the diff contains one.
            if [[ "${final_status:-none}" == REJECTED ]]; then
                body="$(sed -n '/^## Findings/,/^## Evidence/p' <<<"$out" | sed '${/^## Evidence$/d;}')"
                [[ -n "$body" ]] || body="$(sed -n '/^## Findings/,/^STATUS:/p' <<<"$out")"
                body="${body:-Reviewer rejected without a findings block; see docs/work/reviews.}"
                gh pr comment "$pr" --body "$body" >/dev/null 2>&1 || true
                printf -- '- **PR comment:** %s\n' 'posted (findings)' >>"$log_path"
                # log_path is write_log's review record, not a temp file.
                if [[ "$dry" -eq 0 ]]; then
                    if [[ -n "${REVIEW_LOG_REL:-}" ]]; then
                        note_rejection_on_pr "$pr" "$REVIEW_LOG_REL" "$body"
                    else
                        say "no review record path; Review block not written"
                    fi
                fi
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
    verdict="$(grep -v '^[[:space:]]*$' <<<"$out" | tail -1 | sed 's/^[[:space:]]*//' || true)"
    [[ "$verdict" =~ ^STATUS:\ (APPROVED|REJECTED|MERGED) ]] || verdict="none"
    [[ -d "$log_dir" ]] || die "log folder missing: $log_dir — a stale checkout? The folder is part of this branch; run 'git checkout' from your terminal and never from the agent"
    local task_fence out_fence
    task_fence="$(md_fence "$task")"
    out_fence="$(md_fence "$out")"
    {
        printf '# Review of PR #%s\n\n' "$pr"
        printf -- '- **Run:** %s (UTC), %s\n' "$stamp" "$([[ "$dry" -eq 1 ]] && echo 'dry run — nothing merged' || echo 'real run — may merge')"
        printf -- '- **Commit:** %s\n' "$(git -C "$REPO_ROOT" rev-parse HEAD)"
        printf -- '- **Branch:** %s\n' "$(git -C "$REPO_ROOT" symbolic-ref --short HEAD 2>/dev/null || echo detached)"
        printf -- '- **Base:** %s\n' "${base:-unknown}"
        if [[ "$rc" == "-" ]]; then
            printf -- '- **Exit code:** see the Decision block\n'
        else
            printf -- '- **Exit code:** %s\n' "$rc"
        fi
        printf -- '- **Duration:** %ss\n' "$secs"
        printf -- '- **Verdict:** %s\n\n' "${verdict:-none}"
        printf '## Task handed to the reviewer\n\n%s\n%s\n%s\n\n' "$task_fence" "$task" "$task_fence"
        printf '## Transcript\n\n%s\n%s\n%s\n' "$out_fence" "$out" "$out_fence"
        if [[ -n "$events" && -f "$events" ]]; then
            printf '\n## Event stream (--json)\n\n```jsonl\n%s\n```\n' "$(cat "$events")"
        fi
    } >"$log"
    # REVIEW_LOG is this file. It is the transcript, the gate and the decision.
    # REVIEW_LOG_REL is the repo-relative path the spec's Review block stores.
    REVIEW_LOG="$log"
    REVIEW_LOG_REL="${log#"$REPO_ROOT"/}"
    say "log: $REVIEW_LOG_REL" >&2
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

pr_head() {
    local pr="$1" head
    head="$(gh pr view "$pr" --json headRefName -q .headRefName 2>/dev/null || true)"
    printf '%s\n' "$head"
}

# The review record is the file write_log writes: docs/work/reviews/<stamp>-pr<n>.md.
# Accept that path relative to the repo, or absolute under $REPO_ROOT.
# Anything else is refused, so a temp path never lands in the spec.
review_record_rel() {
    local path="$1" rel="$1"
    if [[ "$path" == "$REPO_ROOT"/* ]]; then
        rel="${path#"$REPO_ROOT"/}"
    fi
    [[ "$rel" == docs/work/reviews/*-pr*.md ]] || return 1
    printf '%s\n' "$rel"
}

# One current Review block, between markers. A later rejection replaces
# that span only, so ## Acceptance or ## Changed after it stays. A
# "## Review" inside a code fence has no markers and is left alone.
append_review_block() {
    local file="$1" pr="$2" transcript="$3" findings="$4"
    [[ -f "$file" ]] || return 1
    if ! awk '
        /<!-- cardine-review-start -->/ { skip = 1; next }
        /<!-- cardine-review-end -->/ { skip = 0; next }
        skip != 1 { print }
    ' "$file" >"$file.keep"; then
        rm -f "$file.keep"
        return 1
    fi
    [[ -s "$file.keep" ]] || { rm -f "$file.keep"; return 1; }
    mv "$file.keep" "$file"
    {
        printf '\n<!-- cardine-review-start -->\n## Review\n\n'
        printf -- '- **PR:** #%s\n' "$pr"
        printf -- '- **Verdict:** REJECTED\n'
        printf -- '- **Transcript:** %s\n' "$transcript"
        printf -- '- **Blocking:**\n\n'
        printf '%s\n' "$findings"
        printf '<!-- cardine-review-end -->\n'
    } >>"$file"
}

# REJECTED: append the Review block to every spec in the PR diff and push
# that one commit to the PR branch. A worktree, so the caller's checkout
# is not switched. Goal and Scope are not rewritten.
note_rejection_on_pr() {
    local pr="$1" transcript_path="$2" findings="$3"
    local branch specs wt rel spec changed=0 failed=0
    branch="$(pr_head "$pr")"
    [[ -n "$branch" ]] || { say "cannot read the head of PR #$pr; Review block not written"; return 0; }
    specs="$(gh pr diff "$pr" --name-only 2>/dev/null | grep -E '^docs/work/specs/.+\.md$' | grep -v '_template\.md$' || true)"
    if [[ -z "$specs" ]]; then
        say "no spec in PR #$pr; findings stay on the PR comment"
        return 0
    fi
    rel="$(review_record_rel "$transcript_path")" || {
        say "review record is not docs/work/reviews/<file>-pr<n>.md; Review block not written"
        return 0
    }
    git fetch origin "$branch" || { say "fetch of $branch failed; Review block not written"; return 0; }
    wt="$(mktemp -d /tmp/cardine-review-wt.XXXXXX)"
    if ! git worktree add --detach "$wt" "origin/${branch}"; then
        say "worktree for $branch failed; Review block not written"
        rm -rf "$wt"
        return 0
    fi
    while IFS= read -r spec; do
        [[ -n "$spec" ]] || continue
        if [[ ! -f "$wt/$spec" ]]; then
            say "spec not in the worktree: $spec"
            failed=1
            continue
        fi
        if ! append_review_block "$wt/$spec" "$pr" "$rel" "$findings"; then
            say "could not update $spec; Review block not pushed"
            failed=1
            continue
        fi
        if ! git -C "$wt" diff --quiet -- "$spec"; then
            git -C "$wt" add -- "$spec"
            changed=1
        fi
    done <<<"$specs"
    if [[ "$failed" -eq 1 ]]; then
        say "Review block not pushed: a spec could not be updated"
    elif [[ "$changed" -eq 1 ]]; then
        if git -C "$wt" commit -m "docs(spec): record the rejection of PR #${pr}"; then
            # Fast-forward only. If the branch moved after the fetch, replay
            # this one commit onto the new tip and push once more. No force.
            if ! git -C "$wt" push origin "HEAD:refs/heads/${branch}"; then
                local tip
                tip="$(git -C "$wt" rev-parse HEAD)"
                say "push of the Review block for PR #$pr was not a fast-forward; fetching once more"
                if git fetch origin "$branch" \
                    && git -C "$wt" reset --hard "origin/${branch}" \
                    && git -C "$wt" cherry-pick "$tip" \
                    && git -C "$wt" push origin "HEAD:refs/heads/${branch}"; then
                    say "Review block pushed after the branch moved"
                else
                    git -C "$wt" cherry-pick --abort >/dev/null 2>&1 || true
                    say "Review block not pushed for PR #$pr"
                    failed=1
                fi
            fi
        else
            say "commit of the Review block for PR #$pr failed"
            failed=1
        fi
    fi
    git worktree remove --force "$wt" || true
}

# After a merge the remote branch is already deleted (--delete-branch).
# Delete the local branch while its upstream ref still exists: git then
# treats a fully pushed branch as merged. Prune after that. Never switch
# the caller's branch, and never use -D.
cleanup_merged_branch() {
    local branch="$1" cur
    [[ -n "$branch" ]] || return 0
    cur="$(git rev-parse --abbrev-ref HEAD)"
    if [[ "$cur" == "$branch" ]]; then
        say "local branch $branch not deleted: this checkout is on it. Not switching branches. Not using -D."
    elif git show-ref --verify --quiet "refs/heads/${branch}"; then
        if git branch -d "$branch"; then
            say "deleted local branch $branch"
        else
            say "local branch $branch not deleted: git branch -d refused. Not using -D."
        fi
    fi
    git fetch --prune origin || say "fetch --prune failed"
}

cmd_self_test() {
    local dir file rel n
    dir="$(mktemp -d)"
    file="$dir/spec.md"
    printf '# Spec\n\n## Goal\n\nkeep\n\n```markdown\n## Review\n\nexample\n```\n\n<!-- cardine-review-start -->\n## Review\n\nold\n<!-- cardine-review-end -->\n\n## Acceptance\n\n- [ ] item\n' >"$file"
    append_review_block "$file" 9 "docs/work/reviews/x.md" $'1. packages/lab/x: broken\n'
    grep -q '## Goal' "$file" || { echo "cardine-review-pr: self-test rewrote the spec" >&2; exit 1; }
    grep -q '## Acceptance' "$file" || { echo "cardine-review-pr: self-test dropped Acceptance" >&2; exit 1; }
    grep -q 'example' "$file" || { echo "cardine-review-pr: self-test ate the fenced example" >&2; exit 1; }
    grep -q 'keep' "$file" || { echo "cardine-review-pr: self-test dropped the goal" >&2; exit 1; }
    grep -q -- '- \*\*PR:\*\* #9' "$file" || { echo "cardine-review-pr: self-test wrote no PR line" >&2; exit 1; }
    grep -q 'docs/work/reviews/x.md' "$file" || { echo "cardine-review-pr: self-test wrote no transcript" >&2; exit 1; }
    append_review_block "$file" 9 "docs/work/reviews/y.md" "again"
    n="$(awk 'BEGIN { fence = 0; n = 0 } /^```/ { fence = !fence } fence == 0 && /^## Review$/ { n++ } END { print n }' "$file")"
    [[ "$n" -eq 1 ]] || { echo "cardine-review-pr: self-test left $n Review blocks outside fences" >&2; exit 1; }
    grep -q 'example' "$file" || { echo "cardine-review-pr: self-test ate the fenced example on replace" >&2; exit 1; }
    grep -q '## Acceptance' "$file" || { echo "cardine-review-pr: self-test dropped Acceptance on replace" >&2; exit 1; }
    grep -q 'docs/work/reviews/y.md' "$file" || { echo "cardine-review-pr: self-test did not replace the Review block" >&2; exit 1; }
    grep -q 'docs/work/reviews/x.md' "$file" && { echo "cardine-review-pr: self-test kept the old Review block" >&2; exit 1; }
    rel="$(review_record_rel "$REPO_ROOT/docs/work/reviews/2026-12-13T00-00-00Z-pr1.md")" \
        || { echo "cardine-review-pr: self-test rejected a review record" >&2; exit 1; }
    [[ "$rel" == "docs/work/reviews/2026-12-13T00-00-00Z-pr1.md" ]] \
        || { echo "cardine-review-pr: self-test kept a bad relative path: $rel" >&2; exit 1; }
    rel="$(review_record_rel "docs/work/reviews/2026-12-13T00-00-00Z-pr1.md")" \
        || { echo "cardine-review-pr: self-test rejected a relative review record" >&2; exit 1; }
    [[ "$rel" == "docs/work/reviews/2026-12-13T00-00-00Z-pr1.md" ]] \
        || { echo "cardine-review-pr: self-test rewrote a relative path: $rel" >&2; exit 1; }
    if review_record_rel "/tmp/pr1.md"; then
        echo "cardine-review-pr: self-test accepted a path outside the repo" >&2
        exit 1
    fi
    # gh pr merge --delete-branch removes the branch on GitHub. The
    # remote-tracking ref in this clone still points at the same commit
    # until prune. git branch -d accepts that as merged, even when the
    # commit is not an ancestor of main (a squash).
    local root bare work
    root="$(mktemp -d)"
    bare="$root/bare.git"
    work="$root/work"
    git init -q --bare "$bare"
    git init -q "$work"
    git -C "$work" config user.email 'self-test@cardine.local'
    git -C "$work" config user.name 'self-test'
    git -C "$work" config commit.gpgsign false
    git -C "$work" remote add origin "$bare"
    printf 'a\n' >"$work/f"
    git -C "$work" add f
    git -C "$work" commit -qm init
    git -C "$work" branch -M main
    git -C "$work" push -q origin main
    git -C "$work" checkout -q -b feature
    printf 'b\n' >"$work/f"
    git -C "$work" commit -qam feature
    git -C "$work" push -q -u origin feature
    git -C "$work" checkout -q main
    # Squash, like gh pr merge --squash. feature is not an ancestor of main.
    git -C "$work" merge --squash feature
    git -C "$work" commit -qm squash
    # The branch is gone on the remote. The tracking ref in this clone remains.
    git -C "$bare" update-ref -d refs/heads/feature
    # After the squash, feature is not an ancestor of main. -d still
    # succeeds because the tracking ref names the same commit.
    if git -C "$work" merge-base --is-ancestor feature main; then
        echo "cardine-review-pr: self-test: feature is an ancestor of main; this is not a squash" >&2
        exit 1
    fi
    git -C "$work" branch -d feature >/dev/null \
        || { echo "cardine-review-pr: self-test: branch -d refused while the upstream ref still matched" >&2; exit 1; }
    git -C "$work" show-ref --verify --quiet refs/heads/feature \
        && { echo "cardine-review-pr: self-test: feature branch still exists" >&2; exit 1; }
    rm -rf "$root" "$dir"
    echo "cardine-review-pr: self-test green"
}

# One task text for both ways to run: the direct `dsh` call here, and the
# request file a sibling picks up. If these ever differ, the two paths review
# different things.
build_task() {
    local pr="$1" base="$2" dry="$3" task
    task="$(cat "$PROMPT")

PR number: ${pr}
Repository: ${REPO_ROOT} (origin: $(git -C "$REPO_ROOT" remote get-url origin))
Base branch: ${base}"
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

# The sibling protocol, one file per request, no IPC and no steering:
#   <dir>/pr<n>.request   the exact task text (what a headless run would get)
#   <dir>/pr<n>.transcript what the reviewer printed — the sibling's answer
# Neither side holds the other's key: the reviewer boots with ~/.dsh/.env, and
# this side never reads it.
cmd_request() {
    local pr="${1:?PR number required}" dry=0
    shift
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=1 ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    [[ "$pr" =~ ^[0-9]+$ ]] || die "PR number must be numeric, got '$pr'"
    local base task dir
    base="$(pr_base "$pr")"
    task="$(build_task "$pr" "$base" "$dry")"
    dir="$(request_dir)"
    printf '%s\n' "$task" >"$dir/pr${pr}.request"
    rm -f "$dir/pr${pr}.transcript"
    say "request: $dir/pr${pr}.request"
    say "next: in Zed, agent 'DeepSeek Harness (cardine-reviewer)': read that file,"
    say "      do what it says, and write your whole answer to $dir/pr${pr}.transcript"
    say "then: bash $0 wait $pr   (or $0 start $pr, which does request + wait)"
}

# Wait for the sibling to write its answer. Polling a file is all there is to
# it: no IPC, no steering, no state beyond the two files. The timeout exists so
# a forgotten thread does not hang the caller forever; re-running `wait` picks
# the answer up whenever it lands.
cmd_wait() {
    local pr="${1:?PR number required}"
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
    local dir t
    dir="$(request_dir)"
    [[ -s "$dir/pr${pr}.request" ]] || die "no request for PR #$pr — run: $0 start $pr"
    if [[ ! -s "$dir/pr${pr}.transcript" ]]; then
        say "waiting up to ${timeout}s for $dir/pr${pr}.transcript …"
        for ((t = 0; t < timeout; t += 3)); do
            [[ -s "$dir/pr${pr}.transcript" ]] && break
            sleep 3
        done
    fi
    [[ -s "$dir/pr${pr}.transcript" ]] || die "no answer after ${timeout}s — start the reviewer in Zed ('DeepSeek Harness (cardine-reviewer)') and re-run: $0 wait $pr"
    if [[ "$dry" -eq 1 ]]; then
        cmd_from_transcript "$pr" --dry-run
    else
        cmd_from_transcript "$pr"
    fi
}

# One command from the agent's side: write the request, wait, judge.
cmd_start() {
    local pr="${1:?PR number required}"
    shift
    local dry=()
    for arg in "$@"; do
        [[ "$arg" == --dry-run ]] && dry=(--dry-run)
    done
    cmd_request "$pr" "${dry[@]}"
    cmd_wait "$pr" "${CARDINE_REVIEW_TIMEOUT:-900}" "${dry[@]}"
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
    # This path judges, it does not merge: the merge is a separate, visible
    # step by someone who can see the Decision block.
    [[ "$line" == merge\ real\ * ]] && say "next: gh pr merge $pr --squash --delete-branch"
    [[ "$final_status" == REJECTED ]] && return 1
    return 0
}

# Automated reviewer via LLM gateway daemon.
# Reads the PR diff and make check output, sends them to the gateway socket,
# writes the response as the transcript, then gates and decides.
cmd_auto() {
    local pr="${1:?PR number required}"
    shift
    local dry=0
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry=1 ;;
            *) die "unknown option '$arg'" ;;
        esac
    done
    [[ "$pr" =~ ^[0-9]+$ ]] || die "PR number must be numeric, got '$pr'"
    runner_ready

    # Check that the LLM gateway socket is available
    # Inside the cage, $CARDINE_LLM_SOCKET is set by cardine-bwrap.
    # On the host, default to ~/.dsh/run/llm-gateway.sock.
    local socket="${CARDINE_LLM_SOCKET:-${HOME}/.dsh/run/llm-gateway.sock}"
    if [[ ! -S "$socket" ]]; then
        die "LLM gateway not available ($socket) — start the daemon, then open a new cage session if this one started first. Use 'start' for the sibling path."
    fi

    local base dir transcript prompt response json_text rc task
    base="$(pr_base "$pr")"
    dir="$(request_dir)"
    transcript="$dir/pr${pr}.transcript"
    rm -f "$transcript"

    # One new prompt per run. pr-reviewer.md is for the sibling, which has a
    # shell. Sending it here made every fresh call reject the PR for commands
    # it cannot run. The request file is written once, after the diff is in
    # the prompt: the gate reads that file for the diff and this run's token.
    say "reading PR diff…"
    task="$(auto_instructions "$pr" "$base" "$dry")"
    prompt="$(build_auto_prompt "$pr" "$task")"
    printf '%s\n' "$prompt" >"$dir/pr${pr}.request"
    say "request: $dir/pr${pr}.request"

    say "calling LLM gateway at ${socket}…"
    rc=0
    response="$(printf '%s' "$prompt" | python3 -c 'import json,sys; print(json.dumps({"prompt": sys.stdin.read()}))' | \
        curl -s --max-time 180 --unix-socket "$socket" http://localhost/ --data-binary @- 2>/dev/null)" || rc=$?
    if [[ "$rc" -ne 0 ]]; then
        die "LLM gateway call failed (curl exit $rc)"
    fi
    [[ -n "$response" ]] || die "LLM gateway returned an empty body"

    json_text="$(printf '%s' "$response" | python3 -c "
import json,sys
try:
    d = json.loads(sys.stdin.read())
    if 'error' in d:
        print('ERROR:' + d['error'], file=sys.stderr)
        sys.exit(1)
    print(d.get('text', ''))
except Exception as e:
    print('ERROR: failed to parse response: ' + str(e), file=sys.stderr)
    sys.exit(1)
" 2>&1)" || die "LLM gateway returned an error: $(tail -1 <<<"$json_text" || true)"

    # Write the transcript
    printf '%s\n' "$json_text" >"$transcript"
    say "transcript: $transcript ($(wc -c <"$transcript") bytes)"

    # Run the gate with --mode auto, writing the Gate block to a proper log file
    local gate_rc=0 log_path
    # Log the task, not the diff. The diff stays in the request file (gitignored).
    # write_log sets REVIEW_LOG; do not rediscover the file with ls.
    unset CARDINE_GATE_SKIP_MAKE
    write_log "$pr" "$dry" "$task" "$(cat "$transcript")" - 0 "" "$base"
    log_path="$REVIEW_LOG"
    bash "$SELF_DIR/cardine-review-gate.sh" 0 "$log_path" - "$transcript" --mode auto || gate_rc=$?

    # Run the decision and act
    local final_status line
    # Only the last non-empty line is the verdict. The diff quotes STATUS
    # lines inside the self-test, and a cut-off answer must not count as one.
    local last_line
    last_line="$(grep -v '^[[:space:]]*$' "$transcript" | tail -1 | sed 's/^[[:space:]]*//' || true)"
    final_status=""
    [[ "$last_line" =~ ^STATUS:\ (APPROVED|REJECTED|MERGED) ]] && final_status="${BASH_REMATCH[1]}"
    # A REJECTED whose bullets the model itself called "not a defect" is not
    # a rejection. The host gate still has to be green before a merge.
    if [[ "$final_status" == REJECTED ]] && ! substantive_findings "$transcript"; then
        say "no substantive finding; verdict overridden to APPROVED"
        final_status=APPROVED
    fi
    line="$(bash "$SELF_DIR/review-decision.sh" "${final_status:-none}" "$gate_rc" "$([[ "$dry" -eq 1 ]] && echo dry || true)")"
    {
        printf '\n## Decision (host)\n\n'
        printf -- '- **Reviewer verdict:** %s\n' "${final_status:-none}"
        printf -- '- **Host gate:** exit %s\n' "$gate_rc"
        printf -- '- **Action:** %s\n' "$line"
    } >>"$log_path"

    say "${final_status:-STATUS: (none)}"
    say "decision: $line"

    # Act on the decision.
    # REJECTED + gate exit 0 makes review-decision.sh print
    # "hold real reviewer rejected". That matches hold* and returns 1.
    # A line that matches nothing returns 2, never a silent 0.
    local merge_rc=0 head_branch body
    head_branch="$(pr_head "$pr")"
    case "$line" in
        merge\ real\ *)
            if [[ "$dry" -eq 0 ]]; then
                say "merging PR #${pr}…"
                gh pr merge "$pr" --squash --delete-branch >/dev/null 2>&1 || merge_rc=$?
                if [[ "$merge_rc" -eq 0 ]]; then
                    say "merged: PR #$pr (--squash --delete-branch)"
                    cleanup_merged_branch "$head_branch"
                    return 0
                fi
                say "merge FAILED, exit $merge_rc"
                return 2
            fi
            say "approved — dry run, not merging"
            return 3
            ;;
        hold*)
            if [[ "${final_status:-none}" == REJECTED ]]; then
                body="$(sed -n '/^## Findings/,/^## Evidence/p' "$transcript" | sed '${/^## Evidence$/d;}')"
                [[ -n "$body" ]] || body="$(sed -n '/^## Findings/,/^STATUS:/p' "$transcript")"
                body="${body:-Reviewer rejected without a findings block; see docs/work/reviews.}"
                if [[ "$dry" -eq 0 ]]; then
                    gh pr comment "$pr" --body "$body" >/dev/null 2>&1 || true
                    say "PR comment posted"
                    # log_path is write_log's review record, not a temp file.
                    if [[ -n "${REVIEW_LOG_REL:-}" ]]; then
                        note_rejection_on_pr "$pr" "$REVIEW_LOG_REL" "$body"
                    else
                        say "no review record path; Review block not written"
                    fi
                else
                    say "REJECTED — dry run, not commenting"
                fi
                return 1
            fi
            return 3
            ;;
    esac
    say "unhandled decision: $line"
    return 2
}

# True when Findings has a bullet the model did not itself cancel.
# Bullets that say "not a defect" were blocking merges after the real
# faults were gone. Those do not count. A real fault does not say that.
substantive_findings() {
    local file="$1" in=0 paragraph="" line keep=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        if [[ "$line" == "## Findings" ]]; then in=1; continue; fi
        if [[ "$in" -eq 1 && "$line" == "## Evidence" ]]; then break; fi
        [[ "$in" -eq 1 ]] || continue
        if [[ -z "${line// }" ]]; then
            if [[ -n "$paragraph" ]] \
                && [[ ! "$paragraph" =~ [Nn]ot\ a\ defect|[Nn]ot\ a\ clear\ defect|[Nn]o\ quotable\ defect ]] \
                && [[ ! "$paragraph" =~ ^[[:space:]]*(none|Findings)[[:space:]]*$ ]]; then
                keep=1
            fi
            paragraph=""
            continue
        fi
        paragraph+="$line "
    done <"$file"
    if [[ -n "$paragraph" ]] \
        && [[ ! "$paragraph" =~ [Nn]ot\ a\ defect|[Nn]ot\ a\ clear\ defect|[Nn]o\ quotable\ defect ]] \
        && [[ ! "$paragraph" =~ ^[[:space:]]*(none|Findings)[[:space:]]*$ ]]; then
        keep=1
    fi
    [[ "$keep" -eq 1 ]]
}

cmd_self_test() {
    local nit real
    nit="$(mktemp)"
    real="$(mktemp)"
    printf '## Findings\n\n- maybe wrong. Not a defect.\n\n## Evidence\n\nnone\n' >"$nit"
    printf '## Findings\n\n- packages/lab/x: the call deletes the file.\n\n## Evidence\n\nnone\n' >"$real"
    if substantive_findings "$nit"; then
        echo "cardine-review-pr: self-test counted a cancelled bullet" >&2
        exit 1
    fi
    if ! substantive_findings "$real"; then
        echo "cardine-review-pr: self-test dropped a real finding" >&2
        exit 1
    fi
    rm -f "$nit" "$real"
    echo "cardine-review-pr: self-test green"
}

# Instructions for one automated review. A new token every call, no earlier
# transcript, and not pr-reviewer.md. The log stores this text. The diff is
# appended by build_auto_prompt and stays out of the log.
auto_instructions() {
    local pr="$1" base="$2" dry="$3"
    local token origin text
    token="gate-$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')"
    origin="$(git -C "$REPO_ROOT" remote get-url origin)"
    # A heredoc, not a double-quoted string: a quote inside the instructions
    # would close the string and the shell would try to run the rest.
    text="$(cat <<EOF
# Automated PR review

This message is a new review. You have no earlier transcript, no shell, and no tools. Do not say you will go and read the PR. The diff below is the PR.

The host runs make check after you answer. It merges only when you answer APPROVED and that run is green. In Evidence write: gate: not run
That line is expected. It is not a finding and it is not a reason to reject.

A finding is one wrong behavior that the diff itself shows. Quote the path and the line. Then stop.
If you are unsure, it is not a finding. Leave it out.
A missing test, an untested edge, a case the diff does not contain, or an earlier review record is not a finding.
Do not end a bullet with "not a defect" or "read only". If that is your conclusion, delete the bullet.
If no bullet remains, Findings is the word none and the last line is APPROVED.
Write at most 3 findings. Do not walk the diff line by line. Do not quote a STATUS line from the code. A quoted STATUS is not your verdict. Your verdict is the last line of your answer.
A command you cannot run is not a defect. Do not claim a name is missing unless the diff shows the declaration and the name is absent from it. Do not call a value unused when the same diff prints it.

Evidence is three lines. One line is: gate: not run
One line is this exact token: ${token}
One line is a full file path copied from a diff --git line, including the filename. A directory is not enough. Example: packages/lab/cardine-slice-check/index.js
The token is in this message on purpose. Copying it binds the answer to this run. It is not a secret and not a finding.

PR number: and Base branch: below are the real task fields. If the diff shows no defect, Findings is the word none and the last line is APPROVED.

Your answer is three blocks and then stop:
## Findings
## Evidence
The last line is exactly STATUS: APPROVED | ... or STATUS: REJECTED | ...

PR number: ${pr}
Repository: ${REPO_ROOT} (origin: ${origin})
Base branch: ${base}
EOF
)"
    if [[ "$dry" -eq 1 ]]; then
        text+=$'\n\nDRY RUN: inspect only. Answer STATUS: APPROVED or STATUS: REJECTED.'
    fi
    printf '%s\n' "$text"
}

# The prompt is the instructions plus the diff. make check stays in the gate.
build_auto_prompt() {
    local pr="$1" task="$2"
    local diff_output fence
    # A deleted log can contain terminal escapes. gh then exits 1 unless
    # they are allowed. Strip them so the prompt stays plain text.
    diff_output="$(gh pr diff "$pr" --allow-escape-sequences 2>/dev/null | sed 's/\x1b\[[0-9;]*[[:alpha:]]//g')" \
        || die "cannot read the diff of PR #$pr (gh pr diff)"
    [[ "$diff_output" == *"diff --git "* ]] || die "PR #$pr diff has no files"
    fence="$(md_fence "$diff_output")"
    printf '%s\n\n## PR diff\n\n%s\n%s\n%s\n' "$task" "$fence" "$diff_output" "$fence"
}

case "${1:-}" in
    setup) setup ;;
    request) shift; cmd_request "$@" ;;
    wait) shift; cmd_wait "$@" ;;
    start) shift; cmd_start "$@" ;;
    auto) shift; cmd_auto "$@" ;;
    self-test|--self-test) cmd_self_test ;;
    from-transcript) shift; cmd_from_transcript "$@" ;;
    ""|-h|--help|help)
        sed -n '2,27p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    *) run_review "$@" ;;
esac
