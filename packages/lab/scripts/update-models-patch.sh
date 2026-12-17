#!/usr/bin/env bash
# update-models-patch.sh — regenerate ~/.dsh/shared/models.patch.yml from models.yml
#
# Usage:
#   bash packages/lab/scripts/update-models-patch.sh
#
# Reads:
#   packages/lab/models.yml           ← source of truth
#   ~/.dsh/shared/models.patch.yml    ← existing patch (preserves manual extras)
# Writes:
#   ~/.dsh/shared/models.patch.yml
set -euo pipefail

SELF="$(readlink -f "${BASH_SOURCE[0]}")"
LAB_DIR="$(cd "$(dirname "${SELF}")/.." && pwd)"
MODELS_YML="${LAB_DIR}/models.yml"
PY_SCRIPT="${LAB_DIR}/scripts/update-models-patch.py"
SHARED_MODELS="${HOME}/.dsh/shared/models.patch.yml"

if [ ! -f "$MODELS_YML" ]; then
  echo "update-models-patch: $MODELS_YML not found" >&2
  exit 1
fi

mkdir -p "${HOME}/.dsh/shared"

# 0: the patch was written. 2: the target is read-only and the script wrote
# a temp file instead. Any other status is a failure. set -e must not swallow 2.
python3 "$PY_SCRIPT" "$MODELS_YML" "$SHARED_MODELS" && rc=0 || rc=$?
if [[ "$rc" -eq 2 ]]; then
  echo "update-models-patch: $SHARED_MODELS was not written (read-only). Use the cp above." >&2
  exit 2
fi
exit "$rc"