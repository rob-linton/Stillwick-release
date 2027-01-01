#!/bin/bash
# No visible window or change to the village. The optional inputs are a
# signed saver for existing art and the JSON from a disposable model trial.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
if [[ $# -gt 2 ]]; then echo "Usage: bash Mac/Tests/Stage22/Community.sh [SAVER [TRIAL.json]]" >&2; exit 1; fi
d="$PWD/Build/Stage22/Community"
mkdir -p "$d"
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -whole-module-optimization -num-threads 3 -parse-as-library \
    Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes,Transport}/*.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift \
    Mac/App/Journal*.swift Mac/Saver/{VillageScroll,Feed*}.swift \
    Mac/Tests/Stage21/Community{Gallery,Trial}.swift Mac/Tests/Stage22/Community*.swift -o "$d/Check"
"$d/Check" "$d" "$@"
