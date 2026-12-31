#!/bin/bash
# Builds Hemoglobin.app next to this script. Pass "install" to copy it to /Applications as well.
set -euo pipefail
cd "$(dirname "$0")"
BLOOD="${BLOOD:-blood}"
command -v "$BLOOD" >/dev/null || { echo "Blood is not installed. See README.md."; exit 1; }

app="Hemoglobin.app"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
"$BLOOD" build --release -o "$work/Hemoglobin"

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$work/Hemoglobin.iconset"
cp "$work/Hemoglobin" "$app/Contents/MacOS/Hemoglobin"
cp THIRD-PARTY.txt "$app/Contents/Resources/"

"$work/Hemoglobin" --icon --headless-render "$work/icon.png" --frames 2 >/dev/null
for size in 16 32 128 256 512; do
  sips -z $size $size "$work/icon.png" --out "$work/Hemoglobin.iconset/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) "$work/icon.png" --out "$work/Hemoglobin.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$work/Hemoglobin.iconset" -o "$app/Contents/Resources/Hemoglobin.icns"

cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>Hemoglobin</string>
  <key>CFBundleIdentifier</key><string>local.hemoglobin</string>
  <key>CFBundleName</key><string>Hemoglobin</string>
  <key>CFBundleIconFile</key><string>Hemoglobin</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0.2</string>
  <key>CFBundleVersion</key><string>3</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSAppleEventsUsageDescription</key><string>Hemoglobin controls other apps when you ask it to.</string>
</dict></plist>
PLIST

# A steady signature lets macOS remember the permissions you give Hemoglobin across rebuilds.
id="${HEMOGLOBIN_SIGN_ID:-$(security find-identity -v -p codesigning | awk '/Apple Development:/ {print $2; exit}')}"
# The hardened runtime keeps other programs from loading code into the app to reach its keys.
cat > "$work/entitlements.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>com.apple.security.automation.apple-events</key><true/></dict></plist>
PLIST
codesign --force --sign "${id:--}" --options runtime --entitlements "$work/entitlements.plist" --identifier local.hemoglobin "$app"
codesign --verify --strict "$app"
echo "Built $PWD/$app"

if [ "${1:-}" = install ]; then
  ditto "$app" "/Applications/$app"
  echo "Installed /Applications/$app"
fi
