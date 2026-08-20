#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only

set -euo pipefail

export PATH="/home/eduardo/projetos/bin/flutter/flutter/bin:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-/home/eduardo/Android/Sdk}"
export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}"

ADB="$ANDROID_HOME/platform-tools/adb"
SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"

MODE="release"
for arg in "$@"; do
  case "$arg" in
    --debug) MODE="debug" ;;
    --release) MODE="release" ;;
    *) echo "usage: $0 [--debug|--release]" >&2; exit 1 ;;
  esac
done

if [ ! -x "$ADB" ]; then
  echo "==> platform-tools ausente; instalando via sdkmanager"
  "$SDKMANAGER" "platform-tools"
fi

if ! "$ADB" get-state >/dev/null 2>&1; then
  echo "==> nenhum dispositivo detectado (conecte via USB com depuração ativada)"
  exit 1
fi
"$ADB" devices

flutter config --jdk-dir="$JAVA_HOME" >/dev/null

echo "==> flutter build apk (--$MODE)"
flutter build apk "--$MODE"

if [ "$MODE" = "debug" ]; then
  APK="build/app/outputs/flutter-apk/app-debug.apk"
else
  APK="build/app/outputs/flutter-apk/app-release.apk"
fi

echo "==> adb install -r $APK"
"$ADB" install -r "$APK"

echo "==> iniciando Life Calendar"
PACKAGE="dev.edbn.lifecalendar"
ACTIVITY="$PACKAGE/.MainActivity"
"$ADB" shell am start -n "$ACTIVITY" >/dev/null