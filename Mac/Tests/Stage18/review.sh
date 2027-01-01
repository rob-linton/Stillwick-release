#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage18/Meetings"
name=Tea
if [[ -n "${STILLWICK_SOCIAL_PROOF:-}" ]]; then name=Recorded; fi
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage18/MeetingPreview.swift -o "$tmp/meet"
"$tmp/meet" "$bundle" "$out"
"$tmp/meet" "$bundle" --movie | ffmpeg -v error -f rawvideo -video_size 960x540 -pixel_format bgra \
    -framerate 30 -i - -an -c:v libx264 -preset veryfast -threads 2 -crf 16 -pix_fmt yuv420p \
    -movflags +faststart -y "$tmp/Tea.mp4"
mv "$tmp/Tea.mp4" "$out/$name.mp4"
echo "Stills and $name.mp4 in $out"
