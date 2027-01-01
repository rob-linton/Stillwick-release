#!/bin/bash
# Local development build using the Apple toolchain. No dependency downloads.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "$(uname -s)" != Darwin ]]; then
    echo "Stillwick needs macOS 15 or later on Apple silicon." >&2
    exit 1
fi
if [[ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" != 1 ]]; then
    echo "This prototype targets Apple silicon only." >&2
    exit 1
fi
if [[ "$(sw_vers -productVersion | cut -d. -f1)" -lt 15 ]]; then
    echo "This prototype needs macOS 15 or later." >&2
    exit 1
fi
if ! xcode-select -p >/dev/null 2>&1 || ! xcrun --find swiftc >/dev/null 2>&1; then
    echo "Run xcode-select --install in Terminal, finish installation, then run this again." >&2
    exit 1
fi
media=(Motion/{sky.jpg,Skygarden.mp4,East.jpg,East.mp4,West.jpg,West.mp4}
       Motion/seasons/plates/Season-{Skygarden,West,East}-{spring,summer,autumn,winter}.png
       Motion/seasons/Night{Crickets,Cicadas,Water}.wav Motion/foley/PostOffice.wav
       Motion/neighbours/Neighbour-{baker,fruit,post,fisher,elder,child,merchant,tea}-{road,shop}.{png,json}
       Motion/families/Neck.json
       Motion/cart/{Family-mender,Cart}.{json,png}
       Motion/post/Family-post-*.{json,png}
       Motion/places/Family-place-*.{json,png}
       Motion/stories/Hall.png Motion/stories/Family-story-*.{json,png}
       Motion/production/Family-{sower,reaper,miller,tailor,embroiderer,apron,joiner}.{json,png}
       Motion/families/Successor-baker-{road,shop,prepare,action,finish,social,salon}.{json,png}
       Motion/families/Family-{child,youth,successor,elder,adult,retired,girl,maiden,woman,grandad,florist,carpenter,doctor,teacher,clockmaker,musician,parent,father,bride,groom}.{json,png}
       Motion/neighbours/Neighbour-fisher-river.{png,json}
       Motion/neighbours/Neighbour-{baker,fruit,post,fisher,elder,child,merchant,tea}-social.{png,json}
       Motion/neighbours/Neighbour-{baker,fruit,post,fisher,elder,tea}-salon.{png,json}
       Motion/neighbours/Neighbour-{baker,fruit,post,elder,child,merchant,tea}-{prepare,action,finish}.{png,json}
       Motion/neighbours/Neighbour-{baker,fruit,post,merchant,tea}-station.{png,json}
       Motion/villagers/{smith/Smith,calico/Calico}.{png,json}
       Motion/residents/{Apprentice.png,Hair.png,Head.png,Steps.png,StepsStone.png,Delivery.json,MarketMask.png,BridgeMask.png,Loaves.png})
for file in "${media[@]}"; do
    if [[ ! -s "$file" || ( "$file" != *.json && $(wc -c < "$file") -lt 512 ) ]]; then
        echo "Missing artwork or video at $file. Extract the full Stillwick package." >&2
        exit 1
    fi
done
mkdir -p Build
work="$(mktemp -d "$PWD/Build/.stillwick.XXXXXX")"
trap 'rm -rf "$work"' EXIT
sdk="$(xcrun --sdk macosx --show-sdk-path)"
compiler=(xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -O
          -target arm64-apple-macosx15.0 -sdk "$sdk" -framework AppKit
          -framework QuartzCore -framework AVFoundation -framework IOKit
          -framework CoreMedia -framework CoreGraphics)
echo "Preparing resting poses…"
"${compiler[@]}" Mac/Resident/Delivery.swift Mac/Scenes/PoseBook.swift Mac/Tools/PackPoses.swift -o "$work/PackPoses"
"${compiler[@]}" Mac/Shared/StreetPanel.swift Mac/Resident/Delivery{,Animation}.swift \
    Mac/{Routes,Village,Village/Generations}/*.swift Mac/Scenes/{WalkingPath,GesturePage,SmithPage,CalicoPage,MotionLayout}.swift Mac/Tools/{PackMotion,MotionBorders}.swift -o "$work/PackMotion"
package() {
    local name="$1" module="$2"
    shift 2
    local bundle="$work/$name"
    mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
    cp "Mac/Resources/$module.plist" "$bundle/Contents/Info.plist"
    plutil -lint "$bundle/Contents/Info.plist"
    if [[ "$module" == StillwickSaver ]]; then
        "${compiler[@]}" Mac/Tools/{ScrollText,PackScroll}.swift -o "$work/PackScroll"
        "$work/PackScroll" Mac/Resources/ScrollPaper.png "$bundle/Contents/Resources/VillageScroll.png"
    fi
    cp "${media[@]}" "$bundle/Contents/Resources/"
    if [[ ! -e "$work/Resting.poses" ]]; then
        "$work/PackPoses" "$bundle/Contents/Resources" "$work/Resting.poses"
    fi
    cp "$work"/Resting.{poses,cells} "$bundle/Contents/Resources/"
    if [[ ! -d "$work/MotionPages" ]]; then
        "$work/PackMotion" "$bundle/Contents/Resources" "$work/MotionPages"
    fi
    cp -R "$work/MotionPages" "$bundle/Contents/Resources/"
    "${compiler[@]}" -module-name "$module" Mac/{Shared,Resident,Village,Village/Generations,Routes,Scenes,Transport,Playback}/*.swift "$@" \
        -o "$bundle/Contents/MacOS/$module"
    if [[ "$module" == Stillwick ]]; then
        mkdir -p "$bundle/Contents/Resources/Language"
        cp Mac/Language/{infer,dialogue,forecast,civic,policy,policy_stress,research_grid,review}.py "$bundle/Contents/Resources/Language/"
    fi
    codesign --force --sign - --timestamp=none "$bundle"
    codesign --verify --strict "$bundle"
}
echo "Building the Stillwick menu bar app…"
package Stillwick.app Stillwick Mac/App/*.swift Mac/Desktop/*.swift
echo "Building the separate macOS screen saver…"
package Stillwick.saver StillwickSaver -Xlinker -bundle -framework ScreenSaver Mac/Saver/*.swift

# Publish only complete builds. Leave anything unrelated in Build alone.
for name in Stillwick.app Stillwick.saver; do
    if [[ -e "Build/$name" ]]; then
        cmp -s "Build/$name/Contents/Info.plist" "$work/$name/Contents/Info.plist" ||
            { echo "Move the previous Build/$name aside first." >&2; exit 1; }
    fi
done
for name in Stillwick.app Stillwick.saver; do
    if [[ -e "Build/$name" ]]; then mv "Build/$name" "$work/old-$name"; fi
    mv "$work/$name" Build/
done
echo "Built $PWD/Build/Stillwick.app and Stillwick.saver."
