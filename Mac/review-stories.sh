#!/bin/bash
# A disposable Generations village. The review uses the street layers
# and films in a local bundle, without launching either installed host.
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage11/Animation/Review"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage11/StoryVisual*.swift -o "$tmp/stories"
"$tmp/stories" "$bundle"
"$tmp/stories" "$bundle" --preview "$out"

render_story_review() {
    "$tmp/stories" "$bundle" "$1" |
        ffmpeg -v error -f rawvideo -video_size 960x540 -pixel_format bgra -framerate 30 -i - \
            -an -c:v libx264 -preset veryfast -threads 2 -crf 16 -pix_fmt yuv420p \
            -movflags +faststart -y "$tmp/$2.mp4"
    mv "$tmp/$2.mp4" "$out/$2.mp4"
}
render_story_review --chain ThreeGifts
render_story_review --reel Stories
echo "Social scenes, ThreeGifts.mp4 and Stories.mp4 in $out"
