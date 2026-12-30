#!/bin/bash
# Offline review of the native compositor. Never joins the user's village.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "${1:-}" == --fishing ]]; then fishing=1; shift; else fishing=0; fi
bundle="${1:-$PWD/Build/Stillwick.app}"
out="$PWD/Build/Stage06"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library Mac/Shared/StreetPanel.swift \
    Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift Mac/Playback/MarketAmbience.swift \
    Mac/Tests/Stage06/Review*.swift -o "$tmp/render"
render="$tmp/render"
if (( fishing )); then
    # Actual street pixels. Only the preview camera crops in on the bank.
    "$render" "$bundle" Skygarden 2600 1 "$out/MarketFishing.jpg" --bank
    "$render" "$bundle" West 11732 1 "$out/QuayFishing.jpg" --bank
    "$render" "$bundle" East 2732 1 "$out/MorningCatch.jpg" --bank
    ffmpeg -v error -ss 36 -i Motion/East.mp4 -an -vf fps=30 -frames:v 420 -pix_fmt bgra -f rawvideo - |
        "$render" "$bundle" East 2160 420 --bank |
        ffmpeg -v error -f rawvideo -pixel_format bgra -video_size 3440x1440 -framerate 30 -i - \
            -stream_loop -1 -ss 36 -t 14 -i Motion/Skygarden.mp4 -map 0:v -map 1:a \
            -vf 'crop=1280:720:1080:680' -af 'volume=0.42,afade=t=in:d=0.15,afade=t=out:st=13.8:d=0.2' \
            -c:v libx264 -threads 4 -pix_fmt yuv420p -preset veryfast -crf 15 -c:a aac -b:a 192k \
            -movflags +faststart -y "$out/Fishing.mp4"
    echo "Preview at $out/Fishing.mp4"
    exit
fi
"$render" "$bundle" Skygarden 900 1 "$out/Flour.jpg"
"$render" "$bundle" Skygarden 2700 1 "$out/Post.jpg"
"$render" "$bundle" West 11700 1 "$out/Visit.jpg"
"$render" "$bundle" East 24300 1 "$out/Evening.jpg"
"$render" "$bundle" Skygarden 32400 1 "$out/Midnight.jpg"

# The sound on each cut is the single market stream at the same point
# of the loop. Short edge fades are for this edited preview only.
clip() {
    local panel="$1" start="$2" length="$3" level="$4"
    local size=2580:1080 phase=$((start % 45))
    if [[ $panel == Skygarden ]]; then size=1920:1202; fi
    if [[ $panel == East ]]; then phase=$((start % 90)); fi
    echo "Reviewing $panel at $start seconds"
    ffmpeg -v error -stream_loop -1 -ss "$phase" -i "Motion/$panel.mp4" -an \
        -vf "fps=30,scale=$size:flags=lanczos" -frames:v "$((length * 30))" -pix_fmt bgra -f rawvideo - |
        "$render" "$bundle" "$panel" "$((start * 60))" "$((length * 30))" |
        ffmpeg -v error -f rawvideo -pixel_format bgra -video_size 1920x1080 -framerate 30 -i - \
            -stream_loop -1 -ss "$((start % 45))" -t "$length" -i Motion/Skygarden.mp4 \
            -map 0:v -map 1:a -af "volume=$level,afade=t=in:d=0.15,afade=t=out:st=$((length-1)).8:d=0.2" \
            -c:v libx264 -threads 4 -pix_fmt yuv420p -preset veryfast -crf 15 -c:a aac -b:a 192k "$tmp/$start.mp4"
    echo "file '$start.mp4'" >> "$tmp/list"
}
clip West 4 5 0.42
clip Skygarden 10 8 0.42
clip Skygarden 42 6 0.42
clip East 184 6 0.33
clip West 192 5 0.33
clip Skygarden 372 5 0.24
clip East 402 5 0.13
clip Skygarden 502 5 0.045
ffmpeg -v error -f concat -safe 0 -i "$tmp/list" -c copy -movflags +faststart -y "$out/Neighbourhood.mp4"
echo "Preview at $out/Neighbourhood.mp4"
