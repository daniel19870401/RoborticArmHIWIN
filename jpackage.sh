#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="RoborticArm"
APP_VERSION="1.0.0"

PROCESSING_APP="/Applications/Processing.app"
PROCESSING_LIB_DIR="$PROCESSING_APP/Contents/Java"
PROCESSING_CORE_DIR="$PROCESSING_LIB_DIR/core/library"
PROCESSING_NET_JAR="$PROCESSING_LIB_DIR/modes/java/libraries/net/library/net.jar"
USER_LIB_DIR="$HOME/Documents/Processing/libraries"

BUILD_SCRIPT="$ROOT_DIR/build.sh"
BUILD_DIR="$ROOT_DIR/.build"
CLASS_FILE="$BUILD_DIR/${APP_NAME}.class"

JPKG_ROOT="$ROOT_DIR/.jpackage"
MAC_STAGE="$JPKG_ROOT/stage-macos-aarch64"
WIN_STAGE="$JPKG_ROOT/stage-windows-amd64"
MAC_DEST="$ROOT_DIR/.jpackage-macos-aarch64"

usage() {
  cat <<'EOF'
Usage: ./jpackage.sh <command>

Commands:
  stage-mac    Build .class, create jar, and stage macOS ARM jpackage input
  mac-app      Build macOS ARM app-image using jpackage
  mac-dmg      Build macOS ARM dmg using jpackage (after mac-app or stage-mac)
  stage-win    Build .class, create jar, and stage Windows x64 jpackage input
  win-cmd      Print example Windows jpackage command (run on Windows host)
  all-mac      stage-mac + mac-app
  clean        Remove jpackage staging/output directories
  help         Show this help

Notes:
  - macOS packaging is executed locally on this Mac.
  - Windows packaging must be executed on Windows (jpackage is not cross-platform).
EOF
}

require_files() {
  [[ -f "$ROOT_DIR/RoborticArm.pde" ]] || { echo "Missing sketch: $ROOT_DIR/RoborticArm.pde"; exit 1; }
  [[ -x "$BUILD_SCRIPT" ]] || { echo "Missing executable build script: $BUILD_SCRIPT"; exit 1; }
  [[ -d "$PROCESSING_APP" ]] || { echo "Missing Processing.app at $PROCESSING_APP"; exit 1; }
  command -v jpackage >/dev/null || { echo "jpackage not found in PATH"; exit 1; }
}

ensure_build() {
  "$BUILD_SCRIPT" build
  [[ -f "$CLASS_FILE" ]] || { echo "Build failed: missing $CLASS_FILE"; exit 1; }
}

copy_common_jars() {
  local dest="$1"
  cp "$PROCESSING_LIB_DIR/core.jar" "$dest/"
  cp "$PROCESSING_CORE_DIR/jogl-all.jar" "$dest/"
  cp "$PROCESSING_CORE_DIR/gluegen-rt.jar" "$dest/"
  cp "$PROCESSING_NET_JAR" "$dest/"
  cp "$USER_LIB_DIR/controlP5/library/controlP5.jar" "$dest/"
  cp "$USER_LIB_DIR/oscP5/library/oscP5.jar" "$dest/"
  cp "$USER_LIB_DIR/peasycam/library/peasycam.jar" "$dest/"
  cp "$USER_LIB_DIR/peasycam/library/peasy-math.jar" "$dest/"
}

copy_data_dir() {
  local dest="$1"
  rm -rf "$dest/data"
  cp -R "$ROOT_DIR/data" "$dest/data"
}

build_main_jar() {
  local dest="$1"
  rm -f "$dest/${APP_NAME}.jar"
  jar --create --file "$dest/${APP_NAME}.jar" --main-class "$APP_NAME" -C "$BUILD_DIR" "${APP_NAME}.class"
}

stage_macos() {
  echo "[jpackage] Stage macOS ARM input"
  ensure_build
  rm -rf "$MAC_STAGE"
  mkdir -p "$MAC_STAGE"

  build_main_jar "$MAC_STAGE"
  copy_common_jars "$MAC_STAGE"
  cp "$PROCESSING_CORE_DIR/macos-aarch64/"*.dylib "$MAC_STAGE/"
  copy_data_dir "$MAC_STAGE"
}

stage_windows() {
  echo "[jpackage] Stage Windows x64 input"
  ensure_build
  rm -rf "$WIN_STAGE"
  mkdir -p "$WIN_STAGE"

  build_main_jar "$WIN_STAGE"
  copy_common_jars "$WIN_STAGE"
  cp "$PROCESSING_CORE_DIR/windows-amd64/"*.dll "$WIN_STAGE/"
  cp "$PROCESSING_CORE_DIR/windows-amd64/fenster.exe" "$WIN_STAGE/"
  copy_data_dir "$WIN_STAGE"
}

mac_app() {
  stage_macos
  mkdir -p "$MAC_DEST"
  echo "[jpackage] Build macOS app-image -> $MAC_DEST"
  jpackage \
    --type app-image \
    --name "$APP_NAME" \
    --app-version "$APP_VERSION" \
    --vendor "Daniel" \
    --dest "$MAC_DEST" \
    --input "$MAC_STAGE" \
    --main-jar "${APP_NAME}.jar" \
    --main-class "$APP_NAME" \
    --mac-package-name "$APP_NAME" \
    --mac-package-identifier "com.daniel.roborticarm" \
    --java-options "-XstartOnFirstThread" \
    --java-options '-Djava.library.path=$APPDIR'
}

mac_dmg() {
  if [[ ! -d "$MAC_DEST/${APP_NAME}.app" ]]; then
    mac_app
  fi
  echo "[jpackage] Build macOS dmg -> $MAC_DEST"
  jpackage \
    --type dmg \
    --name "$APP_NAME" \
    --app-version "$APP_VERSION" \
    --vendor "Daniel" \
    --dest "$MAC_DEST" \
    --app-image "$MAC_DEST/${APP_NAME}.app"
}

print_windows_command() {
  cat <<'EOF'
Run the following on a Windows x64 machine (PowerShell/CMD) after copying this repo:

1) Stage files on this Mac first:
   ./jpackage.sh stage-win

2) On Windows, run jpackage using the staged input folder:
   jpackage --type app-image ^
     --name RoborticArm ^
     --app-version 1.0.0 ^
     --vendor Daniel ^
     --dest .jpackage-windows-amd64 ^
     --input .jpackage\stage-windows-amd64 ^
     --main-jar RoborticArm.jar ^
     --main-class RoborticArm ^
     --java-options "-Djava.library.path=$APPDIR"

Optional installer (on Windows):
   jpackage --type exe --name RoborticArm --dest .jpackage-windows-amd64 --app-image .jpackage-windows-amd64\RoborticArm
EOF
}

clean_all() {
  echo "[jpackage] Cleaning staged/package outputs"
  rm -rf "$JPKG_ROOT" "$MAC_DEST"
}

main() {
  require_files
  local cmd="${1:-help}"
  case "$cmd" in
    stage-mac) stage_macos ;;
    mac-app) mac_app ;;
    mac-dmg) mac_dmg ;;
    stage-win) stage_windows ;;
    win-cmd) print_windows_command ;;
    all-mac) mac_app ;;
    clean) clean_all ;;
    help|-h|--help) usage ;;
    *)
      echo "Unknown command: $cmd"
      usage
      exit 1
      ;;
  esac
}

main "$@"
