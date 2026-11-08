#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Flutter SDK
if ! command -v flutter >/dev/null 2>&1; then
  if [ -d "$HOME/sdk/flutter/bin" ]; then
    export PATH="$HOME/sdk/flutter/bin:$PATH"
  elif [ -d "$HOME/projetos/bin/flutter/flutter/bin" ]; then
    export PATH="$HOME/projetos/bin/flutter/flutter/bin:$PATH"
  fi
fi

# Android SDK
if [ -z "${ANDROID_HOME:-}" ] || [ ! -d "$ANDROID_HOME" ]; then
  if [ -d "$HOME/.local/share/android" ]; then
    export ANDROID_HOME="$HOME/.local/share/android"
  elif [ -d "$HOME/Android/Sdk" ]; then
    export ANDROID_HOME="$HOME/Android/Sdk"
  fi
fi

# Java 17
if [ -z "${JAVA_HOME:-}" ] || [ ! -d "$JAVA_HOME" ]; then
  if [ -d "/usr/lib/jvm/java-17-openjdk" ]; then
    export JAVA_HOME="/usr/lib/jvm/java-17-openjdk"
  elif [ -d "/usr/lib/jvm/java-17-openjdk-amd64" ]; then
    export JAVA_HOME="/usr/lib/jvm/java-17-openjdk-amd64"
  elif [ -d "$HOME/.sdkman/candidates/java/17.0.17-tem" ]; then
    export JAVA_HOME="$HOME/.sdkman/candidates/java/17.0.17-tem"
  elif [ -d "$HOME/.sdkman/candidates/java/current" ]; then
    export JAVA_HOME="$HOME/.sdkman/candidates/java/current"
  fi
fi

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