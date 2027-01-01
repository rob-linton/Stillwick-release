#!/bin/bash
# Reuse packed street art. The only saves here come from the review seed.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
app="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage23/Fieldwork"
mkdir -p "$out"
tmp="$(mktemp -d "$out/review.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -num-threads 3 \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage21/AssemblyChecks.swift Mac/Tests/Stage23/Field*.swift -o "$tmp/review"
"$tmp/review" "$app" "$out" "$tmp"
if [[ "${2:-}" == "--stills" ]]; then exit 0; fi
for name in opening inspection archive assessment finding correction lesson; do
    "$tmp/review" "$app" "$out" "$tmp" "$name" | ffmpeg -v error -f rawvideo -video_size 960x540 \
        -pixel_format bgra -framerate 30 -i - -an -c:v libx264 -preset veryfast -threads 2 \
        -crf 16 -pix_fmt yuv420p -movflags +faststart -y "$tmp/$name.mp4"
    mv "$tmp/$name.mp4" "$out/"
done
echo "Seven fieldwork clips in $out"
