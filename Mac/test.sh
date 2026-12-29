#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for name in Stillwick.app Stillwick.saver; do
    codesign --verify --strict "Build/$name"
    for media in sky.jpg Skygarden.mp4; do
        cmp "Motion/$media" "Build/$name/Contents/Resources/$media"
    done
done
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library)
"${swift[@]}" Mac/Desktop/DesktopPolicy.swift Mac/Tests/DesktopPolicyTests.swift -o "$tmp/policy"
"$tmp/policy"
"${swift[@]}" -framework ScreenSaver -framework AppKit -framework AVFoundation \
    Mac/Tests/SaverSmoke.swift -o "$tmp/smoke"
"$tmp/smoke" "$PWD/Build/Stillwick.saver"
