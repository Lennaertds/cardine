#!/usr/bin/env bash
# cardine-review-gate.sh — the deterministic half of a review.
#
#   bash packages/lab/cardine-review-gate.sh <seconds> <log-file> <event-file> <transcript-file>
#
# Reads the headless `--json` event stream of a reviewer run and appends a
# verdict that a merge decision can trust, instead of trusting the model:
#
#   1. **Tool calls.** A review whose stream shows no `tool_call` events did
#      not execute `gh pr diff` or a gate; its evidence lines are claims about
#      files it never opened (measured on PR #6: 0 tool calls, line ranges
#      quoted with no read, gate "not run").
#   2. **The gate on the host.** `make check` runs here. A nested sandbox can
#      forbid it inside the reviewer, so the result comes from this run and is
#      stated as such; the reviewer's own claim stays beside it, never merged.
#   3. **Duration and counts**, so a suspiciously fast APPROVED is visible.
#
# Exit 0 when the evidence supports an automatic merge, 1 when it does not.
# It never merges anything; the caller does, as a separate explicit step.
set -euo pipefail

[[ $# -eq 4 ]] || {
    echo "usage: cardine-review-gate.sh <seconds> <log-file> <event-file> <transcript-file>" >&2
    exit 2
}
secs="$1"
log="$2"
events="$3"
transcript="$4"
[[ -r "$events" ]] || { echo "cardine-review-gate: no event stream at $events" >&2; exit 2; }

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

# One JSON object per line, every one carrying "type"; a grep is enough here
# and keeps the script dependency-free.
count() { grep -cF "\"type\":\"$1\"" "$events" 2>/dev/null || true; }
tool_calls="$(count tool_call)"
tool_results="$(count tool_result)"
errors="$(count error)"

# The verdict: the final event of the JSON stream is authoritative (the
# transcript is the same text plus dsh's stderr, where a prose "STATUS:" could
# sit). Fall back to the transcript only when the stream has no final event.
final_text="$(grep -F '"type":"final"' "$events" | tail -1 \
    | python3 -c 'import json,sys
line = sys.stdin.read().strip()
try:
    print(json.loads(line).get("text", ""))
except Exception:
    pass' 2>/dev/null || true)"
status_line="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' <<<"$final_text" | tail -1 || true)"
[[ -n "$status_line" ]] || status_line="$(grep -E '^STATUS: (MERGED|REJECTED|APPROVED)' "$transcript" | tail -1 || true)"
verdict_kind="$(sed -n 's/^STATUS: \([A-Z]*\).*/\1/p' <<<"$status_line")"

# 2. The gate, run here.
gate_rc=0
gate_out="$(make check 2>&1)" || gate_rc=$?
gate_tail="$(tail -n 4 <<<"$gate_out")"

reviewer_gate="$(grep -E '^gate: ' "$transcript" | tail -1 || true)"
[[ -n "$reviewer_gate" ]] || reviewer_gate="gate: (not stated)"

reasons=()
[[ "${tool_calls:-0}" -ge 3 ]] || reasons+=("only ${tool_calls:-0} tool calls — the reviewer ran neither diff nor gate")
[[ "$gate_rc" -eq 0 ]] || reasons+=("make check on the host exited ${gate_rc}")
[[ "${errors:-0}" -eq 0 ]] || reasons+=("${errors} error event(s) in the run")
[[ -n "$status_line" ]] || reasons+=("no STATUS line")
{ [[ -z "$status_line" ]] || [[ "$verdict_kind" == MERGED || "$verdict_kind" == APPROVED ]]; } \
    || reasons+=("verdict is ${verdict_kind}")

auto="no"
[[ ${#reasons[@]} -eq 0 ]] && auto="yes"

{
    printf '\n## Gate (host, deterministic)\n\n'
    printf -- '- **Tool calls:** %s (%s results, %s errors)\n' "${tool_calls:-0}" "${tool_results:-0}" "${errors:-0}"
    printf -- '- **Duration:** %ss\n' "$secs"
    printf -- '- **Reviewer gate claim:** %s\n' "$reviewer_gate"
    printf -- '- **Host `make check`:** exit %s\n' "$gate_rc"
    printf -- '- **Reviewer verdict:** %s\n' "${status_line:-none}"
    printf -- '- **Auto-merge allowed:** %s\n' "$auto"
    if [[ ${#reasons[@]} -gt 0 ]]; then
        printf '\nBlocking:\n'
        for r in "${reasons[@]}"; do printf -- '- %s\n' "$r"; done
    fi
    printf '\n```\n%s\n```\n' "$gate_tail"
} >>"$log"

[[ "$auto" == "yes" ]] && exit 0 || exit 1
