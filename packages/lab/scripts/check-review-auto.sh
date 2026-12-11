#!/usr/bin/env bash
# Offline checks for the automated reviewer. Part of `make check`.
# Does not call the model and does not run `make check` again.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
bash "$root/packages/lab/llm-gateway-daemon" --self-test
bash "$root/packages/lab/cardine-review-gate.sh" --self-test
echo "check-review-auto: green"
