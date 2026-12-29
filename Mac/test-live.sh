#!/bin/bash
# Opt in on an unlocked Mac, with power connected and the desktops exposed.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for bundle in Build/Stillwick.app Build/Stillwick.saver; do
    codesign --verify --strict "$bundle"
done

# Exercise the desktop sources without launching the menu or saving preferences.
for media in "$PWD"/Build/Stillwick.app/Contents/Resources/*; do
    ln -s "$media" "$tmp/"
done
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library \
    -framework AppKit -framework AVFoundation -framework ScreenSaver -framework IOKit \
    Mac/Shared/*.swift Mac/Resident/*.swift Mac/Desktop/*.swift Mac/Tests/Live*.swift -o "$tmp/StillwickLive"
case "$*" in
    "") echo "Expose the desktops and avoid input during the short saver check." ;;
    --queues|--remote) ;;
    "--remote --sound") echo "The market soundscape will play briefly." ;;
    *) echo "Usage: bash Mac/test-live.sh [--queues | --remote [--sound]]" >&2; exit 2 ;;
esac
"$tmp/StillwickLive" "$PWD/Build/Stillwick.saver" "$@"
