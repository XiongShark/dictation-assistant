#!/bin/bash
set -euo pipefail

project=$(cd "$(dirname "$0")/.." && pwd)
output=${1:-"$project/dist"}
sdk=${DICTATION_MACOS_SDK:-$(xcrun --sdk macosx --show-sdk-path)}
stage=$(mktemp -d "${TMPDIR:-/tmp}/dictation-macos.XXXXXX")
trap 'rm -rf "$stage"' EXIT

app="$stage/默写助手.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$stage/modules" "$output"
cp "$project/macos/Info.plist" "$app/Contents/Info.plist"
cp "$project/examples/"*.txt "$app/Contents/Resources/"

for architecture in arm64 x86_64; do
    xcrun swiftc -swift-version 5 -O -whole-module-optimization \
        -sdk "$sdk" -target "$architecture-apple-macosx13.0" \
        -module-cache-path "$stage/modules/$architecture" -module-name DictationAssistant \
        "$project/macos/DictationApp.swift" "$project/macos/Practice.swift" \
        -o "$stage/DictationAssistant-$architecture"
done

xcrun lipo -create "$stage/DictationAssistant-arm64" "$stage/DictationAssistant-x86_64" \
    -output "$app/Contents/MacOS/DictationAssistant"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ditto -c -k --keepParent "$app" "$stage/dictation-assistant-macos.zip"
mv -f "$stage/dictation-assistant-macos.zip" "$output/dictation-assistant-macos.zip"
printf '%s\n' "$output/dictation-assistant-macos.zip"
