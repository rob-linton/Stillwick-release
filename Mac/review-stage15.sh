#!/bin/bash
# Offline research only. The time-compressed trial skips idle and rolling admission.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if ! pmset -g batt | grep -q "AC Power"; then
    echo "Connect power before running an accelerated planning experiment."
    exit 1
fi
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage15/Research*.swift -o "$tmp/replay"
days="${1:-30}"
seed="${2:-71}"
if [[ "${3:-paired}" == paired ]]; then
    "$tmp/replay" "$days" "$seed" collective
    "$tmp/replay" "$days" "$seed" individual
else
    "$tmp/replay" "$days" "$seed" "$3"
fi
