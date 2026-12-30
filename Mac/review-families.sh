#!/bin/bash
# A separate, seeded world. No running saver, desktop or ledger involved.
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage08/Review"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage08/FamilyVisual*.swift -o "$tmp/families"
"$tmp/families" "$bundle" --preview "$out"
"$tmp/families" "$bundle" --reel |
    ffmpeg -v error -f rawvideo -video_size 960x540 -pixel_format bgra -framerate 30 -i - \
        -c:v libx264 -preset veryfast -crf 16 -threads 3 -pix_fmt yuv420p -movflags +faststart \
        -y "$out/Families.mp4"
echo "Family stills and silent reel in $out"
