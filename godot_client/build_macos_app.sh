#!/usr/bin/env bash
set -euo pipefail

# Build a self-contained, double-clickable macOS universal .app bundle for Metin2 Prodomo 5.3.
# The bundle ships ONLY converted modern assets (glTF/PNG/JSON/WAV+MP3 in Contents/Resources/assets);
# legacy *.pd2/*.data packs are NEVER read at runtime and are NOT embedded.
# Usage:
#   ./godot_client/build_macos_app.sh [output_app_path]
# Default output: "./Metin2 Prodomo 5.3.app"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
APP_OUT="${1:-$REPO_ROOT/Metin2 Prodomo 5.3.app}"
MODERN_ASSETS="$SCRIPT_DIR/assets"

if [[ ! -x "$GODOT_BIN" ]]; then
  echo "ERROR: Godot binary not found at $GODOT_BIN" >&2
  exit 1
fi
if [[ ! -f "$MODERN_ASSETS/manifest.json" ]]; then
  echo "ERROR: modern assets not found at $MODERN_ASSETS (missing manifest.json)" >&2
  echo "Run ./godot_client/convert_assets.sh first." >&2
  exit 1
fi

echo "==> [1/5] Building Release universal (arm64+x86_64) C++20 GDExtension"
cmake -S "$SCRIPT_DIR/native" -B "$SCRIPT_DIR/native/build" -DCMAKE_BUILD_TYPE=Release "-DCMAKE_OSX_ARCHITECTURES=arm64;x86_64" >/dev/null
cmake --build "$SCRIPT_DIR/native/build" -j"$(sysctl -n hw.ncpu)"
ls -lh "$SCRIPT_DIR/bin/libmetin2_native.macos.dylib"

echo "==> [2/5] Refreshing Godot resource cache (--import)"
touch "$MODERN_ASSETS/.gdignore" "$SCRIPT_DIR/native/.gdignore"
"$GODOT_BIN" --headless --path "$SCRIPT_DIR" --import >/dev/null 2>&1 || true

echo "==> [3/5] Exporting Release macOS .app via Godot 4.7.2"
rm -rf "$APP_OUT"
"$GODOT_BIN" --headless --path "$SCRIPT_DIR" --export-release "macOS" "$APP_OUT"

if [[ ! -d "$APP_OUT/Contents/MacOS" ]]; then
  echo "ERROR: Godot export did not create $APP_OUT" >&2
  exit 1
fi

# Verify GDExtension dylib is present inside Contents/Frameworks
if [[ ! -f "$APP_OUT/Contents/Frameworks/libmetin2_native.macos.dylib" ]]; then
  mkdir -p "$APP_OUT/Contents/Frameworks"
  cp "$SCRIPT_DIR/bin/libmetin2_native.macos.dylib" "$APP_OUT/Contents/Frameworks/"
fi

echo "==> [4/5] Embedding modern assets/ into Contents/Resources (APFS clone when supported)"
RES_DIR="$APP_OUT/Contents/Resources"
mkdir -p "$RES_DIR"
rm -rf "$RES_DIR/assets"
cp -cR "$MODERN_ASSETS" "$RES_DIR/assets" 2>/dev/null || cp -R "$MODERN_ASSETS" "$RES_DIR/assets"
if [[ -e "$RES_DIR/pack" ]]; then
  echo "ERROR: stale pack/ dir inside bundle resources — refusing to ship legacy packs" >&2
  exit 1
fi

echo "==> [5/5] Ad-hoc signing & verifying macOS bundle"
xattr -cr "$APP_OUT" 2>/dev/null || true
codesign --force --sign - "$APP_OUT/Contents/Frameworks/libmetin2_native.macos.dylib"
codesign --force --deep --sign - "$APP_OUT"
codesign --verify --deep --strict "$APP_OUT"

echo ""
echo "DONE: Built self-contained macOS bundle (modern assets only, no .pd2/.data):"
echo "  $APP_OUT"
du -sh "$APP_OUT"
echo "Launch via Finder double-click or:"
echo "  open \"$APP_OUT\""
