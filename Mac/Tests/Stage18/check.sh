#!/bin/bash
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -parse-as-library -whole-module-optimization)
engine=(Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift)
"${swift[@]}" "${engine[@]}" Mac/Transport/*.swift Mac/Tests/Stage18/DialogueTests.swift -o "$tmp/turns"
"$tmp/turns"
"${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage18/SocialTests.swift -o "$tmp/society"
"$tmp/society" "$@"
if [[ -n "${STILLWICK_STAGE17_SNAPSHOT:-}" ]]; then
    "${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage17/MigrationTests.swift -o "$tmp/migration"
    "$tmp/migration" "$STILLWICK_STAGE17_SNAPSHOT"
fi
if [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
    [[ "$STILLWICK_TEST_LLM" == 8 || "$STILLWICK_TEST_LLM" == 14 ]] || exit 2
    "${swift[@]}" -O "${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift \
        Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift \
        Mac/Tests/Stage18/SocietyTrial.swift -o "$tmp/trial"
    "$tmp/trial"
fi
