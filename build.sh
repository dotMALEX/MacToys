#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="MacToys"
BIN_NAME="MacToys"
APP_DIR="$APP_NAME.app"

echo "Building release binary..."
swift build -c release

echo "Assembling $APP_DIR..."
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp ".build/release/$BIN_NAME" "$APP_DIR/Contents/MacOS/$BIN_NAME"
cp "Info.plist" "$APP_DIR/Contents/Info.plist"
if [ -f "AppIcon.icns" ]; then
    cp "AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
fi

echo "Code signing with local dev identity..."
# Ad-hoc signing ("--sign -") has no stable designated requirement, so TCC
# (Accessibility/Input Monitoring grants) can fail to persist across
# launches even when the toggle shows enabled. "MacToys Local Dev" is a
# self-signed code-signing certificate in the login keychain that gives the
# app a stable identity instead.
codesign --force --deep --sign "MacToys Local Dev" --identifier com.mactoys.app "$APP_DIR"

echo "Done. Run with: open \"$APP_DIR\""

if [ "${1:-}" == "--dmg" ]; then
    DMG_NAME="MacToys.dmg"
    STAGING_DIR=$(mktemp -d)
    echo "Building installer DMG..."
    cp -R "$APP_DIR" "$STAGING_DIR/"
    ln -s /Applications "$STAGING_DIR/Applications"
    rm -f "$DMG_NAME"
    hdiutil create -volname "$APP_NAME" -srcfolder "$STAGING_DIR" -ov -format UDZO "$DMG_NAME"
    rm -rf "$STAGING_DIR"
    echo "Done. Installer at: $DMG_NAME"
fi
