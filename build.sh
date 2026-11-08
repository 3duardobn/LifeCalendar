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

# Keystore signing environment
KEYSTORES_DIR="$SCRIPT_DIR/../keystores"
if [ -f "$KEYSTORES_DIR/signing.env" ]; then
  source "$KEYSTORES_DIR/signing.env"
elif [ -f "$HOME/projetos/personal/keystores/signing.env" ]; then
  source "$HOME/projetos/personal/keystores/signing.env"
fi

if [ -n "${LIFECAL_KEYSTORE:-}" ]; then
  if [ ! -f "$LIFECAL_KEYSTORE" ] && [ -f "$KEYSTORES_DIR/lifecalendar.jks" ]; then
    export KEYSTORE_PATH="$KEYSTORES_DIR/lifecalendar.jks"
  else
    export KEYSTORE_PATH="$LIFECAL_KEYSTORE"
  fi
  export KEYSTORE_PASSWORD="${LIFECAL_PASSWORD:-}"
  export KEY_ALIAS="${LIFECAL_ALIAS:-lifecalendar}"
  export KEY_PASSWORD="${LIFECAL_PASSWORD:-}"
  echo "==> Usando keystore de release: $KEYSTORE_PATH"
else
  echo "==> Assinatura release não configurada; o Gradle usará debug key para compilar localmente."
fi

# O Flutter usa o JDK do Android Studio por padrão (Java 25) que quebra o
# Gradle/AGP desta versão. Força o JDK 17:
flutter config --jdk-dir="$JAVA_HOME" >/dev/null

echo "==> flutter doctor"
flutter doctor >/dev/null 2>&1 || true

echo "==> pub get"
flutter pub get

echo "==> analyze"
flutter analyze

echo "==> test"
flutter test

echo "==> build APK (release)"
flutter build apk --release

echo "==> build AAB (release)"
flutter build appbundle --release

echo ""
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
echo "AAB: build/app/outputs/bundle/release/app-release.aab"