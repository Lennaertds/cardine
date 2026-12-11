#!/usr/bin/env bash
# review-decision.sh — may this PR be merged, and who does it?
#
#   bash packages/lab/review-decision.sh <reviewer-verdict> <host-gate-exit> [dry-run]
#     reviewer-verdict   APPROVED | REJECTED | MERGED | none
#     host-gate-exit     exit status of cardine-review-gate.sh (0 = auto-merge allowed)
#     dry-run            present = never merge
#
# Prints one line: "<merge|hold> <dry|real> <why>". `<merge> real` is the only
# line a caller may act on with `gh pr merge`.
#
# The reviewer never merges. Its verdict is a *proposal*: REJECTED is taken at
# its word (it can only cost the author a round), APPROVED/MERGED is not — that
# needs the host gate too, because a reviewer that made no tool calls answered
# from its own imagination (PR #6: 0 tool calls, APPROVED). Keeping this a
# pure function means the rule is testable without a model.
set -euo pipefail

verdict="${1:?reviewer verdict required}"
gate="${2:?host gate exit required}"
dry="${3:-}"

case "$verdict" in
    APPROVED|MERGED)
        if [[ "$gate" != 0 ]]; then
            echo "hold real host gate blocked (see the Gate block)"
        elif [[ -n "$dry" ]]; then
            echo "hold dry approved — dry run never merges"
        else
            echo "merge real approved by the reviewer and the host gate"
        fi
        ;;
    REJECTED)
        # A rejection with an unusable host is not a clean rejection: the author
        # can fix nothing when the gate itself is red on the base.
        if [[ "$gate" != 0 ]]; then
            echo "hold real reviewer rejected, but the host gate also failed — gate problem, not (only) the PR"
        else
            echo "hold real reviewer rejected"
        fi
        ;;
    none|'')
        echo "hold real no verdict from the reviewer"
        ;;
    *)
        echo "hold real unknown verdict '$verdict'"
        ;;
esac
