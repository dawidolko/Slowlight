#!/bin/bash
# Writes the icon and the Info.plist into Slowlight.app, whose programs are there already. Runs on macOS only.
# Usage: .tools/window/bundle.sh pack/Slowlight.app
set -euo pipefail
cd "$(dirname "$0")/../.."
app=$1
version=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
icons=$(mktemp -d)/slowlight.iconset
mkdir -p "$icons"
for size in 16 32 128 256; do
  sips -z $size $size crates/window/icons/app.png --out "$icons/icon_${size}x$size.png" > /dev/null
  sips -z $((size * 2)) $((size * 2)) crates/window/icons/app.png --out "$icons/icon_${size}x$size@2x.png" > /dev/null
done
iconutil --convert icns --output "$app/Contents/Resources/slowlight.icns" "$icons"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Slowlight</string>
  <key>CFBundleIdentifier</key><string>pl.dawidolko.slowlight</string>
  <key>CFBundleExecutable</key><string>slowlight-window</string>
  <key>CFBundleIconFile</key><string>slowlight</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
plutil -lint "$app/Contents/Info.plist"
