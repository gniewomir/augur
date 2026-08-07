#!/bin/zsh
set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

AVD_NAME="${1:-Pixel_6_API_35}"

if ! emulator -list-avds | grep -qx "$AVD_NAME"; then
  echo "AVD '$AVD_NAME' not found. Available:"
  emulator -list-avds
  exit 1
fi

if adb devices | grep -q "emulator-"; then
  echo "An emulator is already running:"
  adb devices -l
  exit 0
fi

echo "Starting $AVD_NAME..."
exec emulator -avd "$AVD_NAME" -netdelay none -netspeed full
