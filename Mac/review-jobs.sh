#!/bin/bash
# Twelve seconds at each workplace using the native compositor. No user save.
set -euo pipefail
cd "$(dirname "$0")/.."
bundle="${1:-$PWD/Build/Stillwick.app}"
district="${2:-1}"
out="$PWD/Build/Stage06/Jobs"
mkdir -p "$out"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library Mac/Shared/StreetPanel.swift \
    Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift Mac/Playback/MarketAmbience.swift \
    Mac/Tests/Stage06/Review*.swift -o "$tmp/render"
"$tmp/render" --shots "$district" > "$tmp/shots"
# Put the baker first, then follow each craft through to the return walk.
for name in baker fruit post merchant tea elder child; do
    read -r key panel first x y gain < <(grep "^$name " "$tmp/shots")
    period=45
    if [[ "$panel" == East ]]; then period=90; fi
    phase=$(awk -v t="$first" -v p="$period" 'BEGIN {printf "%.6f", (t/60)%p}')
    sound=$(awk -v t="$first" 'BEGIN {printf "%.6f", (t/60)%45}')
    echo "Reviewing $key on $panel"
    "$tmp/render" "$bundle" "$panel" "$((first+360))" 1 "$out/$key.jpg" --job "$district" "$x" "$y"
    ffmpeg -v error -nostdin -stream_loop -1 -ss "$phase" -i "Motion/$panel.mp4" -an \
        -vf "crop=960:540:$x:$y,fps=30" -frames:v 360 -pix_fmt bgra -f rawvideo - |
        "$tmp/render" "$bundle" "$panel" "$first" 360 --job "$district" "$x" "$y" |
        ffmpeg -v error -f rawvideo -pixel_format bgra -video_size 960x540 -framerate 30 -i - \
            -stream_loop -1 -ss "$sound" -t 12 -i Motion/Skygarden.mp4 -map 0:v -map 1:a \
            -af "volume=$gain,afade=t=in:d=0.15,afade=t=out:st=11.8:d=0.2" \
            -c:v libx264 -threads 4 -pix_fmt yuv420p -preset veryfast -crf 15 -c:a aac -b:a 192k "$tmp/$key.mp4"
    echo "file '$key.mp4'" >> "$tmp/list"
done
ffmpeg -v error -f concat -safe 0 -i "$tmp/list" -c copy -movflags +faststart -y "$out/VillageJobs.mp4"
echo "Review at $out/VillageJobs.mp4"
