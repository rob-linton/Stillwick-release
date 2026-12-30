#!/bin/bash
# Use the same private replay as the simulations. No installation or sound output.
set -euo pipefail
cd "$(dirname "$0")/.."
bundles="${1:-$PWD/Build}"
out="$PWD/Build/Stage13"
mkdir -p "$out/Landmarks" "$out/Feed/Proof"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization)
scenes=(Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift)
"${swift[@]}" -O "${scenes[@]}" Mac/Shared/{PowerPolicy,InputAge}.swift Mac/Transport/*.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/App/Journal*.swift \
    Mac/Saver/{VillageScroll,Feed*}.swift Mac/Tests/Stage13/Feed*.swift -o "$tmp/journal"
"$tmp/journal" "$bundles/Stillwick.saver" "$out/Feed/Proof"
"${swift[@]}" "${scenes[@]}" Mac/Playback/MarketAmbience.swift Mac/Tests/Stage13/Landmark*.swift -o "$tmp/landmarks"
"$tmp/landmarks" "$out/Landmarks"
"$tmp/landmarks" --wildlife | ffmpeg -v error -f rawvideo -pix_fmt bgra -s 1280x720 -r 30 -i - \
    -c:v libx264 -threads 2 -crf 15 -pix_fmt yuv420p -movflags +faststart -y "$out/Landmarks/landmarks.mp4"
bash Mac/review-places.sh "$bundles/Stillwick.app"
cp Mac/Tests/Stage13/Review/{Review.html,review.css,review.js} "$out/"
echo "Open $out/Review.html"
