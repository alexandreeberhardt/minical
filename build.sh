#!/bin/zsh
set -e
cd "$(dirname "$0")"
swift build -c release
APP=build/MiniCal.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/MiniCal "$APP/Contents/MacOS/MiniCal"
cp -R Resources/*.lproj "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>MiniCal</string>
    <key>CFBundleIdentifier</key><string>local.alexandre.minical</string>
    <key>CFBundleExecutable</key><string>MiniCal</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>CFBundleLocalizations</key><array><string>en</string><string>fr</string></array>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
    <key>NSCalendarsFullAccessUsageDescription</key><string>MiniCal shows your events under the calendar. They never leave your Mac.</string>
</dict>
</plist>
PLIST
codesign --force --sign - "$APP"
echo "OK: $APP"
