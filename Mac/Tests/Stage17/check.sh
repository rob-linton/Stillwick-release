#!/bin/bash
# Only synthetic villages by default. Opt in separately to a read-only
# backup check and a timed offline MLX trial. Run from any directory.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization)
engine=(Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift)
core=("${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift
      Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift)
for suite in ResidentTests ReflectionRelay SchedulerTests OwnerRelay; do
    "${swift[@]}" "${core[@]}" "Mac/Tests/Stage17/$suite.swift" -o "$tmp/$suite"
    "$tmp/$suite"
done
if [[ -n "${STILLWICK_STAGE16_SNAPSHOT:-}" ]]; then
    "${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage17/MigrationTests.swift -o "$tmp/migration"
    "$tmp/migration" "$STILLWICK_STAGE16_SNAPSHOT"
fi
if [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
    [[ "$STILLWICK_TEST_LLM" == 8 || "$STILLWICK_TEST_LLM" == 14 ]] || exit 2
    "${swift[@]}" -O "${core[@]}" Mac/Tests/Stage17/ReflectionTrial.swift -o "$tmp/trial"
    "$tmp/trial"
fi
