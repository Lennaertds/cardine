#!/usr/bin/env bash
# cardine-review-gate.sh — the deterministic half of a review.
#
#   bash packages/lab/cardine-review-gate.sh <seconds> <log-file> <event-file> <transcript-file> [--mode auto]
#
# --mode auto: skip the tool-call count (API calls produce none) and validate
#   transcript structure instead. Used by the LLM gateway automated review path.
#
# Reads the headless `--json` event stream of a reviewer run and appends a
# verdict that a merge decision can trust, instead of trusting the model:
#
#   1. **Tool calls (or transcript structure in auto mode).** A review whose
#      stream shows no `tool_call` events did
#      not execute `gh pr diff` or a gate; its evidence lines are claims about
#      files it never opened (measured on PR #6: 0 tool calls, line ranges
#      quoted with no read, gate "not run"). In auto mode, the API model reads
#      the diff from the prompt — there are no tool calls — so instead the gate
#      checks for proper three-block transcript structure.
#   2. **The gate on the host.** `make check` runs here. A nested sandbox can
#      forbid it inside the reviewer, so the result comes from this run and is
#      stated as such; the reviewer's own claim stays beside it, never merged.
#   3. **Duration and counts**, so a suspiciously fast APPROVED is visible.
#
# Exit 0 when the evidence supports an automatic merge, 1 when it does not.
# It never merges anything; the caller does, as a separate explicit step.
set -euo pipefail

mode="normal"
args=()
while (($#)); do
    case "$1" in
        --mode)
            shift
            [[ $# -ge 1 ]] || { echo "cardine-review-gate: --mode needs auto or normal" >&2; exit 2; }
            case "$1" in
                auto|normal) mode="$1" ;;
                *) echo "cardine-review-gate: unknown mode '$1'" >&2; exit 2 ;;
            esac
            ;;
        *) args+=("$1") ;;
    esac
    shift
done
set -- "${args[@]}"

[[ $# -eq 4 ]] || {
    echo "usage: cardine-review-gate.sh <seconds> <log-file> <event-file> <transcript-file> [--mode auto]" >&2
    exit 2
}
secs="$1"
log="$2"
events="$3"
transcript="$4"
# "-" means the caller has no JSON stream (plain-text run); everything else
# must be a readable file.
[[ "$events" == "-" || -r "$events" ]] || { echo "cardine-review-gate: no event stream at $events" >&2; exit 2; }

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

# Two sources for the tool-call count, in order:
#   1. the JSON stream when the caller passed one (one object per line, every
#      object carrying "type"; a grep is enough and stays dependency-free);
#   2. otherwise the continuation transcript dsh prints: "Tool: <name>" lines
#      are calls, and the ellipsis-only lines ("…") are continuations, not calls.
calls_json=0
if [[ "$events" != "-" && -r "$events" ]]; then
    calls_json="$(grep -cF '\"type\":\"tool_call\"' "$events" 2>/dev/null || true)"
fi
if [[ "${calls_json:-0}" -gt 0 ]]; then
    tool_calls="$calls_json"
    source="json"
else
    tool_calls="$(grep -cE '^[[:space:]]*Tool: ' "$transcript" 2>/dev/null || true)"
    source="transcript"
fi
tool_results="$(grep -cF '\"type\":\"tool_result\"' "$events" 2>/dev/null || true)"
errors="$(grep -cF '\"type\":\"error\"' "$events" 2>/dev/null || true)"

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
status_line="$(grep -E '^[[:space:]]*STATUS: (MERGED|REJECTED|APPROVED)' <<<"$final_text" | tail -1 | sed 's/^[[:space:]]*//' || true)"
[[ -n "$status_line" ]] || status_line="$(grep -E '^[[:space:]]*STATUS: (MERGED|REJECTED|APPROVED)' "$transcript" | tail -1 | sed 's/^[[:space:]]*//' || true)"
verdict_kind="$(sed -n 's/^STATUS: \([A-Z]*\).*/\1/p' <<<"$status_line")"

# 2. The gate, run here.
# A red gate must say WHICH check is red: the last failing `[check]` line from
# the output is the answer, the rest of the log is not.
gate_rc=0
gate_out="$(make check 2>&1)" || gate_rc=$?
gate_tail="$(tail -n 4 <<<"$gate_out")"
if [[ "$gate_rc" -ne 0 ]]; then
    # The first failing make target is the answer: "make: *** [Makefile:166: lang]" -> lang.
    gate_fail="$(grep -oE '\*\*\* \[[^]]+: [a-z0-9-]+\]' <<<"$gate_out" | tail -1 | sed 's/.*: //; s/\]//')"
    [[ -n "$gate_fail" ]] || gate_fail="$(grep -E '^(FAIL|[a-z-]+: [0-9]+ failure)' <<<"$gate_out" | tail -1)"
    [[ -n "$gate_fail" ]] || gate_fail="$(grep -v '^$' <<<"$gate_out" | tail -1)"
    gate_fail="make target ${gate_fail:-failed}"
else
    gate_fail=""
fi

reviewer_gate="$(grep -iE '^[[:space:]]*gate: ' "$transcript" | tail -1 | sed 's/^[[:space:]]*//' || true)"
[[ -n "$reviewer_gate" ]] || reviewer_gate="gate: (not stated)"

reasons=()
if [[ "$mode" == "auto" ]]; then
    # Auto mode: API models read the diff from the prompt (no tool calls).
    # Instead, validate that the transcript has proper three-block structure.
    has_findings="$(grep -cE '^## Findings' "$transcript" 2>/dev/null || true)"
    has_evidence="$(grep -cE '^## Evidence' "$transcript" 2>/dev/null || true)"
    has_status="$(grep -cE '^STATUS: (APPROVED|REJECTED|MERGED)' "$transcript" 2>/dev/null || true)"
    [[ "$has_findings" -ge 1 ]] || reasons+=("transcript missing ## Findings block")
    [[ "$has_evidence" -ge 1 ]] || reasons+=("transcript missing ## Evidence block")
    [[ "$has_status" -ge 1 ]] || reasons+=("transcript missing STATUS: line")
    evidence="$(sed -n '/^## Evidence/,/^STATUS:/p' "$transcript" 2>/dev/null || true)"
    if ! grep -qE 'gh pr diff|make check|PR diff' <<<"$evidence"; then
        reasons+=("evidence block does not reference the PR diff or make check")
    fi
    # Check that the prompt (from the request file) included the diff
    request="${transcript%.transcript}.request"
    if [[ -f "$request" ]]; then
        has_diff="$(grep -cE 'PR diff|^## PR diff' "$request" 2>/dev/null || true)"
        [[ "$has_diff" -ge 1 ]] || reasons+=("request missing PR diff — the automated reviewer had no diff to judge")
    fi
elif [[ "${tool_calls:-0}" -lt 3 ]]; then
    reasons+=("only ${tool_calls:-0} tool calls — the reviewer ran neither diff nor gate")
fi
[[ "$gate_rc" -eq 0 ]] || reasons+=("make check on the host exited ${gate_rc}")
[[ "${errors:-0}" -eq 0 ]] || reasons+=("${errors} error event(s) in the run")
[[ -n "$status_line" ]] || reasons+=("no STATUS line")
{ [[ -z "$status_line" ]] || [[ "$verdict_kind" == MERGED || "$verdict_kind" == APPROVED ]]; } \
    || reasons+=("verdict is ${verdict_kind}")

auto="no"
[[ ${#reasons[@]} -eq 0 ]] && auto="yes"

{
    printf '\n## Gate (host, deterministic)\n\n'
    printf -- '- **Tool calls:** %s (from the %s; %s results, %s errors)\n' "${tool_calls:-0}" "$source" "${tool_results:-0}" "${errors:-0}"
    printf -- '- **Gate mode:** %s\n' "$mode"
    printf -- '- **Duration:** %ss\n' "$secs"
    printf -- '- **Reviewer gate claim:** %s\n' "$reviewer_gate"
    printf -- '- **Host `make check`:** exit %s\n' "$gate_rc"
    [[ -n "$gate_fail" ]] && printf -- '- **Failing check:** %s\n' "$gate_fail"
    printf -- '- **Reviewer verdict:** %s\n' "${status_line:-none}"
    printf -- '- **Auto-merge allowed:** %s\n' "$auto"
    if [[ ${#reasons[@]} -gt 0 ]]; then
        printf '\nBlocking:\n'
        for r in "${reasons[@]}"; do printf -- '- %s\n' "$r"; done
    fi
    printf '\n```\n%s\n```\n' "$gate_tail"
} >>"$log"

[[ "$auto" == "yes" ]] && exit 0 || exit 1
