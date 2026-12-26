#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAPTURE_URL="${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
CAPTURE_DIR="${CAPTURE_DIR:?Set CAPTURE_DIR for capture evidence}"

cd "$PROJECT_DIR"
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"

# Runtime capture owns and closes its browser; strict mode treats page/render errors as defects.
export CAPTURE_STRICT=1
export CAPTURE_AUTO_START=true
export CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-canvas}"
export CAPTURE_START_SELECTOR="${CAPTURE_START_SELECTOR:-#play}"
/usr/bin/time -p node "$PROJECT_DIR/.omgithub/scripts/default-capture.mjs"
