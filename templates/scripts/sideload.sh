#!/usr/bin/env bash
# Clean Release build + install + launch on a connected iPhone. For native Xcode projects.
# (Flutter: `flutter run --release -d <device-id>` does the same job.)
#
# Usage: scripts/sideload.sh [device-id]
# Settings come from scripts/local.env (see local.env.example).
#
# Choices, each one learned the hard way:
#  - Release: launches standalone, no debugger attach.
#  - generic/platform=iOS: an id= destination waits minutes on a locked or flapping phone, then
#    reports a destination timeout instead of "locked".
#  - clean: an incremental build once copied a new profile into a nested watch app without
#    re-signing it, and the watch rejected it with no on-screen error.
#  - A timestamp build number, so the device can show which build it is running.
#  - The NESTED watch app's signature is checked; checking the outer app does not catch it.
set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/device-id.sh
UDID="$(resolve_phone_device_id "${1:-}")"

if [[ -f scripts/local.env ]]; then
    # shellcheck source=/dev/null
    source scripts/local.env
fi
for var in PROJECT SCHEME BUNDLE_ID APP_NAME; do
    if [[ -z "${!var:-}" ]]; then
        echo "error: $var is not set. Add it to scripts/local.env (see local.env.example)." >&2
        exit 64
    fi
done
if [[ ! -e "$PROJECT" ]]; then
    echo "error: project '$PROJECT' not found in $(pwd)." >&2
    exit 66
fi

DERIVED="./build"
APP="$DERIVED/Build/Products/Release-iphoneos/$APP_NAME.app"
BUILD_NUMBER="$(date +%Y%m%d%H%M)"

echo "==> Building Release, clean, build number $BUILD_NUMBER"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$DERIVED" \
  -allowProvisioningUpdates CURRENT_PROJECT_VERSION="$BUILD_NUMBER" clean build

if [[ ! -d "$APP" ]]; then
    echo "error: the build reported success but $APP does not exist." >&2
    echo "       Check APP_NAME in scripts/local.env against build/Build/Products/Release-iphoneos/." >&2
    exit 1
fi

built_version="$(plutil -extract CFBundleVersion raw -o - "$APP/Info.plist")"
if [[ "$built_version" != "$BUILD_NUMBER" ]]; then
    echo "error: built app has CFBundleVersion '$built_version', expected '$BUILD_NUMBER'." >&2
    echo "       Is CFBundleVersion set to \$(CURRENT_PROJECT_VERSION)?" >&2
    exit 1
fi

if [[ -n "${WATCH_APP_NAME:-}" ]]; then
    WATCH_APP="$APP/Watch/$WATCH_APP_NAME.app"
    if [[ ! -d "$WATCH_APP" ]]; then
        echo "error: WATCH_APP_NAME is set but $WATCH_APP does not exist." >&2
        exit 1
    fi
    echo "==> Verifying the nested watch app's signature"
    codesign --verify --strict "$WATCH_APP"
fi

echo "==> Installing $APP"
xcrun devicectl device install app --device "$UDID" "$APP"

echo "==> Launching $BUNDLE_ID (the phone must be UNLOCKED)"
xcrun devicectl device process launch --device "$UDID" "$BUNDLE_ID"

echo "==> Launched build $BUILD_NUMBER. Check the app shows this number before testing."
