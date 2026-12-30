#!/bin/bash
# Run in a disposable village against the local bundle. The full reel
# includes both the correspondence and the quieter hours.
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage12/Actions/Review"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage12/{PostShots,PostVisual*}.swift -o "$tmp/post"
"$tmp/post" "$bundle"
"$tmp/post" "$bundle" --preview "$out"
"$tmp/post" "$bundle" --reel |
    ffmpeg -v error -f rawvideo -video_size 960x540 -pixel_format bgra -framerate 30 -i - \
        -an -c:v libx264 -preset veryfast -threads 2 -crf 16 -pix_fmt yuv420p \
        -movflags +faststart -y "$tmp/MorningPost.mp4"
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -O \
    Mac/Shared/{StreetPanel,PostAmbience}.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift \
    Mac/Playback/Night*.swift Mac/Tests/OfflineTap.swift Mac/Tests/Stage12/{PostShots,Foley*}.swift -o "$tmp/foley"
"$tmp/foley" "$bundle/Contents/Resources" "$tmp"
ffmpeg -v error -i "$tmp/MorningPost.mp4" -f f32le -ar 48000 -ac 2 -i "$tmp/actions.f32" \
    -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -movflags +faststart -y "$out/MorningPost.mp4"
echo "Post and everyday scenes in $out"
