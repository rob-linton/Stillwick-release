#!/bin/bash
# Seeded review through the production layers, rendered offscreen.
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage10/Review"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Tests/Stage06/Review{Target,Clip}.swift Mac/Tests/Stage10/{ProvisionVisual,TradeReview}.swift -o "$tmp/render"
"$tmp/render" "$bundle" "$out"
"$tmp/render" "$bundle" |
    ffmpeg -v error -f rawvideo -video_size 960x540 -pixel_format bgra -framerate 30 -i - \
        -stream_loop -1 -i "$bundle/Contents/Resources/Skygarden.mp4" \
        -map 0:v:0 -map 1:a:0 -c:a aac -b:a 192k -af "afade=in:st=0:d=0.4" -shortest \
        -c:v libx264 -preset veryfast -crf 16 -threads 3 -pix_fmt yuv420p -movflags +faststart \
        -y "$tmp/Market.mp4"
mv "$tmp/Market.mp4" "$out/Market.mp4"
echo "Stillwick • market and repair film in $out"
