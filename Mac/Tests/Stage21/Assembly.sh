#!/bin/bash
# Use packed costumes and media, never the installed village or settings.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage21/Assembly"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -num-threads 3 \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage21/Assembly*.swift -o "$tmp/review"
"$tmp/review" "$bundle" "$out"
if [[ "${2:-}" == "--stills" ]]; then exit 0; fi
for name in council notice petition handover; do
    "$tmp/review" "$bundle" "$out" "$name" | ffmpeg -v error -f rawvideo -video_size 960x540 \
        -pixel_format bgra -framerate 30 -i - -an -c:v libx264 -preset veryfast -threads 2 \
        -crf 16 -pix_fmt yuv420p -movflags +faststart -y "$tmp/$name.mp4"
    mv "$tmp/$name.mp4" "$out/"
done
echo "Council meeting, public notice, petition and handover in $out"
