#!/usr/bin/env bash
# Launch the already-installed app, no rebuild. Use after an install whose launch failed because the
# phone was locked. The phone must be unlocked.
#
# Usage: scripts/relaunch.sh [device-id]
set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/device-id.sh
UDID="$(resolve_phone_device_id "${1:-}")"

if [[ -f scripts/local.env ]]; then
    # shellcheck source=/dev/null
    source scripts/local.env
fi
if [[ -z "${BUNDLE_ID:-}" ]]; then
    echo "error: BUNDLE_ID is not set. Add it to scripts/local.env." >&2
    exit 64
fi

xcrun devicectl device process launch --device "$UDID" "$BUNDLE_ID"
