#!/bin/bash
# Builds ~/Applications/Stay Awake.app
set -e; cd "$(dirname "$0")"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
A="$T/Stay Awake.app"; mkdir -p "$A/Contents/MacOS"
swiftc -O -swift-version 5 -target "$(uname -m)-apple-macos14.0" main.swift -o "$A/Contents/MacOS/StayAwake"
cat > "$A/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.stayawake</string>
<key>CFBundleName</key><string>Stay Awake</string>
<key>CFBundleExecutable</key><string>StayAwake</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign -s - --force "$A"
mkdir -p ~/Applications; rm -rf ~/Applications/"Stay Awake.app"; mv "$A" ~/Applications/
