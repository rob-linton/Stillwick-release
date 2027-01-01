#!/bin/bash
# Accelerated, in-memory comparison on AC. No running app or saver required.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage14/ForecastReplay.swift -o "$tmp/replay"
"$tmp/replay" "${1:-3}" "${@:2}"
