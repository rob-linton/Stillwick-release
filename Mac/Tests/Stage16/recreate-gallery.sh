#!/bin/bash
# Recreate the journal, saver and measured dial from the current sources.
set -euo pipefail
umask 077
ulimit -c 0

fail() { printf '%s\n' "$*" >&2; exit 1; }
usage() {
    echo "Usage: bash Mac/Tests/Stage16/recreate-gallery.sh BUNDLE_DIR Build/NEW_DIR [--mlx 8|14 | --recording FILE] [--reflect] [--movie]"
}
if [[ ${1:-} == --help ]]; then usage; exit 0; fi
if (( $# < 2 )); then usage >&2; exit 1; fi
root="$(cd "$(dirname "$0")/../../.." && pwd -P)"
bundles="$(cd "$1" && pwd -P)" || fail "Supply a directory containing both built bundles."
destination=$2
shift 2
size=off
recording=
movie=no
export STILLWICK_REFLECT=no
while (( $# )); do
    case "$1" in
        --mlx)
            [[ $size == off && -z $recording && ( ${2:-} == 8 || ${2:-} == 14 ) ]] || fail "Choose one model size or supply an existing recording."
            size=$2
            shift 2 ;;
        --recording)
            [[ $size == off && -z $recording && -f ${2:-} && -s ${2:-} ]] || fail "Supply one existing recording or choose an MLX model."
            recording="$(cd "$(dirname "$2")" && pwd -P)/$(basename "$2")"
            shift 2 ;;
        --reflect) export STILLWICK_REFLECT=yes; shift ;;
        --movie) movie=yes; shift ;;
        *) usage >&2; exit 1 ;;
    esac
done

[[ $STILLWICK_REFLECT == no || $size != off ]] || fail "Use --reflect with --mlx 8 or --mlx 14."
cd "$root"
saver="$bundles/Stillwick.saver"
app="$bundles/Stillwick.app"
script="$app/Contents/Resources/Language/infer.py"
[[ -f "$saver/Contents/Resources/VillageScroll.png" && -x "$app/Contents/MacOS/Stillwick" ]] ||
    fail "Expected Stillwick.saver and Stillwick.app in $bundles. Run bash Mac/build.sh first."
[[ $(sysctl -n hw.optional.arm64) == 1 ]] || fail "Use an Apple silicon Mac."
if [[ "$movie" == yes ]]; then
    command -v ffmpeg >/dev/null || fail "Install FFmpeg or omit --movie."
fi
if [[ $size != off ]]; then
    [[ -r "$script" ]] || fail "This companion has no bundled language worker."
    cmp -s Mac/Language/policy.py "${script%/*}/policy.py" || fail "Rebuild the companion with the current policy module."
    cmp -s Mac/Language/civic.py "${script%/*}/civic.py" || fail "Rebuild the companion with the current civic module."
    cmp -s Mac/Language/forecast.py "${script%/*}/forecast.py" || fail "Rebuild the companion with the current forecast module."
    cmp -s Mac/Language/dialogue.py "${script%/*}/dialogue.py" || fail "Rebuild the companion with the current dialogue module."
    cmp -s Mac/Language/infer.py "$script" || fail "Rebuild the companion to match the checked-out inference worker."
fi
require_power() {
    [[ $(pmset -g batt) == *"AC Power"* ]] || fail "Connect external power for the accelerated gallery checks."
}
require_power
# Keep the output private, separate from both the build and previous runs.
case "$destination" in
    "$root"/Build/*) relative=${destination#"$root"/Build/} ;;
    Build/*) relative=${destination#Build/} ;;
    *) fail "Choose a new directory under this checkout's Build/." ;;
esac
[[ -n "$relative" && ! -L Build ]] || fail "Use a local Build directory."
mkdir -p Build
out="$root/Build"
IFS=/ read -r -a names <<<"$relative"
for name in "${names[@]}"; do
    [[ -n "$name" && "$name" != . && "$name" != .. && ! -L "$out/$name" ]] || fail "Invalid output path."
    case "$name" in
        *.[aA][pP][pP]|*.[sS][aA][vV][eE][rR]) fail "Choose a directory outside the bundles." ;;
    esac
    out="$out/$name"
done
[[ ! -e "$out" ]] || fail "Choose a fresh output directory."
mkdir -p "$(dirname "$out")"
mkdir "$out"
tmp="$(mktemp -d "$out/.gallery.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
unset STILLWICK_TEST_LLM STILLWICK_TEST_GPU STILLWICK_SCRIPT STILLWICK_LANGUAGE_PROOF STILLWICK_TRIAL_COPY STILLWICK_STAGE15_SNAPSHOT
export NSUnbufferedIO=YES

swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization -O)
core=(Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift Mac/Village/{,Generations/}*.swift
      Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Transport/*.swift
      Mac/Saver/{VillageScroll,Feed*}.swift)

echo "Building the private relay and dial renderer"
"${swift[@]}" "${core[@]}" Mac/Routes/StreetTimes.swift Mac/Tests/Stage16/Gallery{Relay,Dial}.swift -o "$tmp/Relay"
require_power
if [[ -n "$recording" ]]; then
    cp "$recording" "$out/recording.json"
else
    "$tmp/Relay" capture "$out/recording.json" "$size" "$script" 2>&1 | tee "$out/relay.log"
fi
if [[ $movie == yes ]]; then mkdir "$out/Frames"; fi
"$tmp/Relay" render "$out/recording.json" "$out" "$movie" 2>&1 | tee "$out/dial.log"
if [[ $movie == yes ]]; then
    video=(ffmpeg -hide_banner -loglevel error -nostdin -framerate 30 -i "$out/Frames/%04d.png")
    "${video[@]}" -vf 'split[a][b];[a]palettegen[pal];[b][pal]paletteuse=dither=bayer' -loop 0 "$out/Relay.gif"
    "${video[@]}" -pix_fmt yuv420p -c:v libx264 -crf 14 -movflags +faststart "$out/Relay.mp4"
fi
if plutil -extract sample.model raw -o - "$out/recording.json" >/dev/null 2>&1; then
    export STILLWICK_LANGUAGE_PROOF="$out/recording.json"
elif [[ $size != off ]]; then
    fail "Could not read the recorded model name."
fi

echo "Building the journal and saver preview"
"${swift[@]}" "${core[@]}" Mac/{Resident,Routes,Scenes}/*.swift Mac/App/Journal*.swift \
    Mac/Tests/Stage13/Feed*.swift -o "$tmp/Gallery"
require_power
"$tmp/Gallery" "$saver" "$out/Proof" 2>&1 | tee "$out/gallery.log"
cmp "$out/Proof/Compact.png" "$out/Proof/CatchUp.png"
if [[ -n ${STILLWICK_LANGUAGE_PROOF:-} ]]; then
    page=Plans
    if plutil -extract village.reflections.0 xml1 -o - "$out/recording.json" >/dev/null 2>&1; then page=Reflections; fi
    for image in Language "$page" Skygarden1470Language; do
        [[ -s "$out/Proof/$image.png" ]] || fail "Missing model preview $image."
    done
fi
echo "Gallery passed. Open $out/Proof and $out/Meter.png"
