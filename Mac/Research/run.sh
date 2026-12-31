#!/bin/bash
# Runs only deterministic, disposable villages unless --mlx is requested.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -D STILLWICK_RESEARCH -whole-module-optimization -O \
    Mac/Shared/{StreetPanel,PowerPolicy}.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Research/*.swift -o "$tmp/Compare"
"$tmp/Compare" "$@"
