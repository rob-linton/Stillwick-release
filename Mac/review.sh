#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/Build/Stage05"
mkdir -p "$out"
tmp="$(mktemp -d "$out/review.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -O -swift-version 5 -parse-as-library Mac/Shared/StreetPanel.swift \
    Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift Mac/Tests/Stage05/Review.swift -o "$tmp/review"
"$tmp/review" "${1:-$PWD/Build/Stillwick.app}" "$out"
node Motion/villagers/preview.cjs "$out/Exchange.json" "$out/Exchange.png"
node Motion/villagers/preview.cjs "$out/Village.json" "$tmp/Village.mp4"
mv "$tmp/Village.mp4" "$out/Village.mp4"
echo "Wrote $out/Exchange.png and $out/Village.mp4"
