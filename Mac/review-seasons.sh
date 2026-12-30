#!/bin/bash
# Review the actual panel films and the native village compositor offline.
# Usage: bash Mac/review-seasons.sh [bundle] [--panel market|west|east|all]
set -euo pipefail
cd "$(dirname "$0")/.."
usage="Usage: $0 [bundle] [--panel market|west|east|all]"
if [[ "${1:-}" == --help ]]; then echo "$usage"; exit 0; fi
bundle="$PWD/Build/Stillwick.app"
if [[ $# -gt 0 && "$1" != -* ]]; then bundle="$1"; shift; fi
case "$*" in
    ""|"--panel market") panels=(Skygarden) ;;
    "--panel west") panels=(West) ;;
    "--panel east") panels=(East) ;;
    "--panel all") panels=(Skygarden West East) ;;
    *) echo "$usage" >&2; exit 2 ;;
esac
if [[ ! -f "$bundle/Contents/Resources/Skygarden.mp4" ]]; then
    echo "Build Stillwick or pass the path to a built bundle." >&2
    exit 2
fi

out="$PWD/Build/Stage09/Review"
mkdir -p "$out"
tmp="$(mktemp -d "$out/render.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
# Always review the current plates, including before a signed rebuild.
cp -cR "$bundle" "$tmp/Stillwick.app"
media="$tmp/Stillwick.app/Contents/Resources"
cp Motion/seasons/plates/Season-{Skygarden,West,East}-{spring,summer,autumn,winter}.png "$media/"
cp Motion/seasons/Night{Crickets,Cicadas,Water}.wav "$media/"

xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization \
    -target arm64-apple-macosx15.0 -D NIGHT_TEST \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/{MarketAmbience,NightLoops,NightMix}.swift Mac/Tests/Stage06/ReviewTarget.swift \
    Mac/Tests/Stage09/SeasonReview*.swift -o "$tmp/render"

# One continuous soundtrack from the market, as on a multi-display Mac.
# Keep the film rolling through all five scenes, including the quiet night.
fps=30
seconds=6
duration=$((5 * seconds))
# Six decibels of review gain only. Compensate for the limiter's lookahead
# so river splashes still land on the corresponding frames.
pcm=(-f f32le -ar 48000 -ac 2)
# Audition one unbroken market loop. 21:00 is on a film boundary.
# Raise the quiet mix for headphones without changing either host's level.
ffmpeg -v error -nostdin -i "$media/Skygarden.mp4" -map 0:a -t 45 "${pcm[@]}" - |
    "$tmp/render" --night "$media" 45 |
    ffmpeg -v error "${pcm[@]}" -i - -c:a pcm_s16le \
        -af "volume=26dB,alimiter=limit=0.89:level=0:latency=1,afade=in:d=0.35,afade=out:st=43:d=2" \
        "$tmp/Summer-Night.wav"
mv "$tmp/Summer-Night.wav" "$out/"
ffmpeg -v error -nostdin -i "$media/Skygarden.mp4" -map 0:a -t "$duration" "${pcm[@]}" - |
    "$tmp/render" --audio "$media" "$seconds" |
    ffmpeg -v error "${pcm[@]}" -i - -c:a aac -b:a 192k \
        -af "volume=6dB,alimiter=limit=0.89:level=0:latency=1,afade=in:d=0.08,afade=out:st=$((duration-1)):d=1" \
        "$tmp/ambience.m4a"

for panel in "${panels[@]}"; do
    width=1584 height=992
    if [[ "$panel" != Skygarden ]]; then width=2236 height=936; fi
    movie="Seasons-$panel.mp4"
    ffmpeg -v error -nostdin -threads 2 -i "$media/$panel.mp4" -an -filter_threads 2 \
        -vf "fps=$fps,scale=$width:$height:flags=lanczos" -frames:v "$((fps * duration))" -pix_fmt bgra -f rawvideo - |
        "$tmp/render" "$tmp/Stillwick.app" "$panel" "$width" "$height" "$fps" "$seconds" "$tmp" |
        ffmpeg -v error -f rawvideo -video_size "$width"x"$height" -pixel_format bgra -framerate "$fps" -i - \
            -i "$tmp/ambience.m4a" -map 0:v -map 1:a -t "$duration" -c:a copy \
            -filter_threads 2 -vf scale=out_color_matrix=bt709 -colorspace bt709 \
            -c:v libx264 -preset veryfast -crf 15 -threads 3 -pix_fmt yuv420p -movflags +faststart "$tmp/$movie"
    mv "$tmp/$movie" "$tmp/$panel"-*.jpg "$out/"
    echo "Seasonal reel at $out/$movie with five stills alongside"
done
