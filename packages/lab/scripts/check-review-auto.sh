#!/usr/bin/env bash
# Offline checks for the automated reviewer. Part of `make check`.
# Does not call the model and does not run `make check` again.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
bash "$root/packages/lab/llm-gateway-daemon" --self-test
bash "$root/packages/lab/cardine-review-gate.sh" --self-test
bash "$root/packages/lab/cardine-review-pr.sh" --self-test
line="$(bash "$root/packages/lab/review-decision.sh" REJECTED 0)"
[[ "$line" == "hold real reviewer rejected" ]] || {
    echo "check-review-auto: REJECTED + green gate printed '$line'" >&2
    exit 1
}
[[ "$line" == hold* ]] || {
    echo "check-review-auto: decision line does not match hold*" >&2
    exit 1
}
echo "check-review-auto: green"
