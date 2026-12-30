#!/bin/bash
# Opt in on an unlocked Mac, with power connected and the desktops exposed.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for bundle in Build/Stillwick.app Build/Stillwick.saver; do
    codesign --verify --strict "$bundle"
done

# Compare the same model layers on a cleared Metal target. The app and
# saver never allocate this extra comparison target during playback.
if [[ "$*" == "--motion-pixels" ]]; then
    xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -O \
        Mac/Shared/{StreetPanel,PowerPolicy}.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
        Mac/Tests/Stage05/{MotionTarget,MotionPixels,GesturePixels}.swift -o "$tmp/MotionPixels"
    "$tmp/MotionPixels" "$PWD/Build/Stillwick.app"
    exit
fi

# Measure only the resident in a fresh process, with no active movie.
if [[ "$*" == "--resident" ]]; then
    xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -O \
        Mac/Resident/*.swift Mac/Tests/Resident{Probe,Frames}.swift -o "$tmp/ResidentProbe"
    "$tmp/ResidentProbe" "$PWD/Build/Stillwick.saver"
    exit
fi

# Exercise the desktop sources without launching the menu or saving preferences.
for media in "$PWD"/Build/Stillwick.app/Contents/Resources/*; do
    ln -s "$media" "$tmp/"
done
case "$*" in
    --places|--post|--stories|--economy|--trade|--work|--families|--seasons|--social|--audio-flow|--wakeups|--pauses|--village|--rest|--cycles|--streets|--peers|--soak) opt=(-O) ;;
    *) opt=(-Onone) ;;
esac
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library "${opt[@]}" \
    -framework AppKit -framework AVFoundation -framework ScreenSaver -framework IOKit \
    Mac/{Shared,Resident,Village,Village/Generations,Routes,Scenes,Transport,Playback}/*.swift Mac/Desktop/*.swift Mac/Tests/Live*.swift -o "$tmp/StillwickLive"
case "$*" in
    "") echo "Expose the desktops and avoid input during the short saver check." ;;
    --places|--post|--stories|--economy|--trade|--work|--families|--seasons|--social|--cycles|--village|--pauses|--audio-flow|--wakeups|--rest|--streets|--peers|--soak|--continuity|--projection|--queues|--remote) ;;
    "--remote --sound") echo "The market soundscape will play briefly." ;;
    *) echo "Usage: bash Mac/test-live.sh [--resident | --motion-pixels | --cycles | --places | --post | --stories | --economy | --seasons | --trade | --work | --families | --social | --village | --pauses | --audio-flow | --wakeups | --rest | --streets | --peers | --soak | --continuity | --projection | --queues | --remote [--sound]]" >&2; exit 2 ;;
esac
saver="$PWD/Build/Stillwick.saver"
case "$*" in
    --remote|--cycles)
        # Silent probes must also work when the installed module has sound
        # enabled. Give this process a private copy with a fresh domain.
        cp -cR "$saver" "$tmp/Probe.saver"
        saver="$tmp/Probe.saver"
        plutil -replace CFBundleIdentifier -string "com.rob-linton.stillwick.probe.$(uuidgen)" "$saver/Contents/Info.plist"
        codesign --force --sign - --timestamp=none "$saver"
        codesign --verify --strict "$saver"
        ;;
esac
"$tmp/StillwickLive" "$saver" "$@"
