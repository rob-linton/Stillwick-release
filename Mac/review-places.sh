#!/bin/bash
# Build a short review from private replay states. Never open the user's ledger.
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage13/Review"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization -O)
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage13/Craft*.swift -o "$tmp/craft"
"$tmp/craft" "$bundle"
"$tmp/craft" "$bundle" --preview "$out"
"$tmp/craft" "$bundle" --reel |
    ffmpeg -v error -f rawvideo -video_size 960x540 -pixel_format bgra -framerate 30 -i - \
        -an -c:v libx264 -preset veryfast -threads 2 -crf 16 -pix_fmt yuv420p -y "$tmp/Work.mp4"
"${swift[@]}" Mac/Shared/{StreetPanel,PostAmbience}.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift \
    Mac/Playback/Night*.swift Mac/Tests/OfflineTap.swift Mac/Tests/Stage13/{CraftShots,Sound*}.swift -o "$tmp/sound"
"$tmp/sound" "$bundle/Contents/Resources" "$tmp/Work.f32"
ffmpeg -v error -i "$tmp/Work.mp4" -f f32le -ar 48000 -ac 2 -i "$tmp/Work.f32" \
    -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -movflags +faststart -y "$out/Workshop.mp4"
echo "Landmark work, visits and sounds in $out"
