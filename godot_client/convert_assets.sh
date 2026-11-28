#!/usr/bin/env bash
set -euo pipefail

# Convert Metin2 Prodomo 5.3 pack assets (*.pd2/*.data + loose client configs)
# into the modern runtime corpus (glTF 2.0 .glb / PNG / JPG / UTF-8 JSON /
# WAV+MP3 / PNG terrain chunks) via the parallel C++20 metin2_convert_all tool.
#
# Usage:
#   ./godot_client/convert_assets.sh [options]
#
# Options:
#   --out=<dir>           Output root (default: godot_client/assets)
#   --pack-dir=<dir>      Pack input dir (default: $METIN2_PACK_DIR, <repo>/@@client/pack,
#                         or ~/promodo54/Prodomo 5.3/@@client/pack)
#   --prefix=<vfs-path>   Only convert paths under prefix (repeatable)
#   --limit=N             Convert at most N file jobs (debug)
#   --jobs=N              Worker threads (default: hardware concurrency)
#   --dry-run             Print census only, convert nothing
#   --dump-vfs=<path> --dump-out=<file>
#                         Extract one raw pack file, then exit
#   --inspect-gr2=<vfs-path>
#                         Print parsed GR2 summary, then exit
#   --help, -h            Show this help
#
# Examples:
#   ./godot_client/convert_assets.sh
#   ./godot_client/convert_assets.sh --prefix="d:/ymir work/pc/warrior/" --limit=20
#   ./godot_client/convert_assets.sh --out=/tmp/assets_test --dry-run

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

usage() {
  sed -n '3,30p' "${BASH_SOURCE[0]}" | sed -e 's/^# //' -e 's/^#$//'
}

OUT_DIR="$SCRIPT_DIR/assets"
if [[ -n "${METIN2_PACK_DIR:-}" ]]; then
  PACK_DIR="$METIN2_PACK_DIR"
elif [[ -d "$REPO_ROOT/@@client/pack" ]]; then
  PACK_DIR="$REPO_ROOT/@@client/pack"
else
  PACK_DIR="$HOME/promodo54/Prodomo 5.3/@@client/pack"
fi
FORWARD_ARGS=()
for arg in "$@"; do
  case "$arg" in
    -h|--help)
      usage
      exit 0
      ;;
    --out=*)
      OUT_DIR="${arg#--out=}"
      ;;
    --pack-dir=*)
      PACK_DIR="${arg#--pack-dir=}"
      ;;
    --prefix=*|--limit=*|--jobs=*|--dry-run|--dump-vfs=*|--dump-out=*|--inspect-gr2=*)
      FORWARD_ARGS+=("$arg")
      ;;
    *)
      echo "ERROR: unknown argument: $arg" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ ! -f "$PACK_DIR/root.pd2" ]]; then
  echo "ERROR: pack directory not found at $PACK_DIR (missing root.pd2)" >&2
  exit 1
fi

TOOL="$SCRIPT_DIR/native/build/metin2_convert_all"
if [[ ! -x "$TOOL" ]]; then
  echo "==> Building metin2_convert_all (native converter)"
  cmake -S "$SCRIPT_DIR/native" -B "$SCRIPT_DIR/native/build" -DCMAKE_BUILD_TYPE=Release >/dev/null
  cmake --build "$SCRIPT_DIR/native/build" --target metin2_convert_all -j"$(sysctl -n hw.ncpu 2>/dev/null || nproc)"
fi

if [[ ${#FORWARD_ARGS[@]} -gt 0 ]] && printf '%s\n' "${FORWARD_ARGS[@]}" | grep -q -- "--dump-vfs=\|--inspect-gr2="; then
  exec "$TOOL" --pack-dir "$PACK_DIR" "${FORWARD_ARGS[@]}"
fi

"$TOOL" --pack-dir "$PACK_DIR" --out "$OUT_DIR" "${FORWARD_ARGS[@]}"
if [[ -d "$OUT_DIR" ]]; then
  touch "$OUT_DIR/.gdignore"
fi
