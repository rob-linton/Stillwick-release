#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for name in Stillwick.app Stillwick.saver; do
    codesign --verify --strict "Build/$name"
    for media in sky.jpg Skygarden.mp4 West.jpg West.mp4 East.jpg East.mp4; do
        cmp "Motion/$media" "Build/$name/Contents/Resources/$media"
    done
    for media in Apprentice.png Hair.png Head.png Steps.png StepsStone.png Delivery.json MarketMask.png BridgeMask.png Loaves.png; do
        cmp "Motion/residents/$media" "Build/$name/Contents/Resources/$media"
    done
done
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library)
"${swift[@]}" Mac/Shared/PowerPolicy.swift Mac/Desktop/DesktopPolicy.swift \
    Mac/Tests/DesktopPolicyTests.swift -o "$tmp/policy"
"$tmp/policy"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/Tests/StreetPanelTests.swift -o "$tmp/layout"
"$tmp/layout"
"${swift[@]}" Mac/Resident/WalkClock.swift Mac/Tests/WalkClockTests.swift -o "$tmp/clock"
"$tmp/clock"
"${swift[@]}" Mac/Resident/*.swift Mac/Tests/DeliveryTests.swift -o "$tmp/delivery"
"$tmp/delivery" "$PWD/Build/Stillwick.app"
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/Tests/MediaTests.swift -o "$tmp/media"
"$tmp/media" "$PWD/Build/Stillwick.app"
"${swift[@]}" -framework ScreenSaver -framework AppKit -framework AVFoundation \
    Mac/Tests/SaverSmoke.swift -o "$tmp/smoke"
"$tmp/smoke" "$PWD/Build/Stillwick.saver"
