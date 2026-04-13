#!/bin/bash
set -euo pipefail

# Build HRM from source and install to /Applications. Signs with a local
# Apple Development identity (not notarized — Gatekeeper will warn on first
# launch; right-click -> Open to bypass). For personal use on this machine.
#
# Override the identity with SIGNING_IDENTITY env var; otherwise the first
# "Apple Development" identity in the keychain is used.

APP_NAME="HRM"
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL_PATH="/Applications/${APP_NAME}.app"

cd "$PROJECT_ROOT"

if [ -z "${SIGNING_IDENTITY:-}" ]; then
    SIGNING_IDENTITY=$(security find-identity -v -p codesigning \
        | awk -F'"' '/Apple Development:/ {print $2; exit}')
    if [ -z "$SIGNING_IDENTITY" ]; then
        echo "error: no Apple Development identity in keychain" >&2
        echo "hint: add one via Xcode > Settings > Accounts, or set SIGNING_IDENTITY" >&2
        exit 1
    fi
fi
echo "==> Signing identity: $SIGNING_IDENTITY"

echo "==> Building universal binary..."
swift build -c release --arch arm64 --arch x86_64

echo "==> Creating app bundle..."
rm -rf "${APP_NAME}.app"
mkdir -p "${APP_NAME}.app/Contents/MacOS"
mkdir -p "${APP_NAME}.app/Contents/Resources"
cp ".build/apple/Products/Release/${APP_NAME}" "${APP_NAME}.app/Contents/MacOS/${APP_NAME}"
cp Info.plist "${APP_NAME}.app/Contents/Info.plist"
cp Resources/AppIcon.icns "${APP_NAME}.app/Contents/Resources/AppIcon.icns"

echo "==> Signing..."
codesign --force --options runtime \
    --entitlements "${APP_NAME}.entitlements" \
    --sign "$SIGNING_IDENTITY" \
    "${APP_NAME}.app"

echo "==> Stopping running instance (if any)..."
killall "$APP_NAME" 2>/dev/null || true

echo "==> Installing to ${INSTALL_PATH}..."
rm -rf "$INSTALL_PATH"
cp -R "${APP_NAME}.app" "$INSTALL_PATH"

echo ""
echo "Done. Launch with:"
echo "  open '$INSTALL_PATH'"
