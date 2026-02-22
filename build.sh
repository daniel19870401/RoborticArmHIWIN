#!/usr/bin/env bash
set -euo pipefail

SKETCH_DIR="$(cd "$(dirname "$0")" && pwd)"
PROCESSING_APP="/Applications/Processing.app"
PDE_JAR="$PROCESSING_APP/Contents/Java/pde.jar"
JAVA_MODE_GLOB="$PROCESSING_APP/Contents/Java/modes/java/mode/*"
JAVA_GLOB="$PROCESSING_APP/Contents/Java/*"
COMMANDER_CLASS="processing.mode.java.Commander"

CP="$JAVA_GLOB:$JAVA_MODE_GLOB"

BUILD_OUT="$SKETCH_DIR/.build"
MAC_OUT="$SKETCH_DIR/.export-macos-aarch64"
WIN_OUT="$SKETCH_DIR/.export-windows-amd64"

usage() {
  cat <<'EOF'
Usage: ./build.sh <command>

Commands:
  build        Compile sketch to .class files
  mac          Export macOS Apple Silicon app bundle
  win          Export Windows x64 executable
  all          Run build + mac + win
  clean        Remove generated output folders
  help         Show this help

Notes:
  - Requires Processing.app installed at /Applications/Processing.app
  - Processing currently does not support windows-aarch64 export for this sketch/core
EOF
}

require_env() {
  if [[ ! -f "$SKETCH_DIR/RoborticArm.pde" ]]; then
    echo "Error: $SKETCH_DIR/RoborticArm.pde not found"
    exit 1
  fi

  if [[ ! -f "$PDE_JAR" ]]; then
    echo "Error: Processing pde.jar not found at $PDE_JAR"
    exit 1
  fi
}

run_commander() {
  java -cp "$CP" "$COMMANDER_CLASS" "$@"
}

do_build() {
  echo "[build] Compiling sketch -> $BUILD_OUT"
  run_commander \
    --sketch="$SKETCH_DIR" \
    --output="$BUILD_OUT" \
    --force --build
}

do_export_mac() {
  echo "[export] macos-aarch64 -> $MAC_OUT"
  run_commander \
    --sketch="$SKETCH_DIR" \
    --output="$MAC_OUT" \
    --variant=macos-aarch64 \
    --force --export
}

do_export_win() {
  echo "[export] windows-amd64 -> $WIN_OUT"
  run_commander \
    --sketch="$SKETCH_DIR" \
    --output="$WIN_OUT" \
    --variant=windows-amd64 \
    --force --export
}

do_clean() {
  echo "[clean] Removing generated outputs"
  rm -rf "$BUILD_OUT" "$MAC_OUT" "$WIN_OUT"
}

main() {
  local cmd="${1:-help}"
  require_env

  case "$cmd" in
    build)
      do_build
      ;;
    mac)
      do_export_mac
      ;;
    win)
      do_export_win
      ;;
    all)
      do_build
      do_export_mac
      do_export_win
      ;;
    clean)
      do_clean
      ;;
    help|-h|--help)
      usage
      ;;
    *)
      echo "Unknown command: $cmd"
      usage
      exit 1
      ;;
  esac
}

main "$@"
