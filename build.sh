#!/bin/bash
# Builds 一键译 (OneKeyTranslate.app).
#
#   ./build.sh            build for this Mac, sign it and install it into ~/Applications
#   ./build.sh --package  build a universal app (Apple silicon + Intel), sign it ad hoc and zip it into dist/
#                         for a GitHub release; nothing is installed
#
# When an Apple Development certificate is in the keychain, the installed app is signed with it, which keeps
# the Accessibility permission across rebuilds. Without one it is signed ad hoc and the permission has to be
# granted again after each rebuild.
set -euo pipefail
cd "$(dirname "$0")"

VERSION="1.2.0"
PACKAGE=false
[ "${1:-}" = "--package" ] && PACKAGE=true

if $PACKAGE; then
    swift build -c release --arch arm64 --arch x86_64
    BINARY="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)/OneKeyTranslate"
    APP="dist/OneKeyTranslate.app"
else
    swift build -c release
    BINARY=".build/release/OneKeyTranslate"
    APP="$HOME/Applications/OneKeyTranslate.app"
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BINARY" "$APP/Contents/MacOS/OneKeyTranslate"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns" # drawn by make-icon.swift
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>com.panteng.onekeytranslate</string>
    <key>CFBundleName</key><string>OneKeyTranslate</string>
    <key>CFBundleDisplayName</key><string>一键译</string>
    <key>CFBundleExecutable</key><string>OneKeyTranslate</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
    <!-- A local model (Ollama, LM Studio) is served over plain http on localhost. -->
    <key>NSAppTransportSecurity</key>
    <dict><key>NSAllowsLocalNetworking</key><true/></dict>
</dict>
</plist>
PLIST

if $PACKAGE; then
    codesign --force --sign - "$APP"
    ZIP="dist/OneKeyTranslate-$VERSION.zip"
    rm -f "$ZIP"
    ditto -c -k --keepParent "$APP" "$ZIP"
    echo "packaged $ZIP"
    exit 0
fi

IDENTITY=$(security find-identity -v -p codesigning | awk -F'"' '/Apple Development/ {print $2; exit}')
if [ -n "$IDENTITY" ] && codesign --force --sign "$IDENTITY" "$APP" 2>/dev/null; then
    echo "signed with your Apple Development certificate"
else
    codesign --force --sign - "$APP"
    echo "signed ad hoc (Accessibility must be re-granted after each rebuild)"
fi
# Let Finder and System Settings pick up the new icon instead of a cached one.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"
echo "built $APP"
