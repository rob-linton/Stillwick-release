#!/bin/bash
# Local replay and optional offscreen gallery with the existing art.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
if [[ $# -gt 2 ]]; then echo "Usage: bash Mac/Tests/Stage23/Journal.sh [SAVER [TRIAL.json]]" >&2; exit 1; fi
d="$PWD/Build/Stage23/Journal"
mkdir -p "$d"
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -whole-module-optimization -num-threads 2 -parse-as-library \
    Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes,Transport}/*.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift \
    Mac/App/Journal*.swift Mac/Saver/{VillageScroll,Feed*}.swift \
    Mac/Tests/Stage22/Community{Fixtures,Meter}.swift Mac/Tests/Stage23/Journal*.swift -o "$d/Check"
"$d/Check" "$d" "$@"
