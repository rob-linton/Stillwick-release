#!/bin/bash
# Run on generated villages by default. Never open an installed writer.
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
"${swift[@]}" -O "${core[@]}" Mac/Tests/Stage19/{AdaptationTests,LearningTests}.swift -o "$tmp/adaptation"
"$tmp/adaptation"
"${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage19/Negotiation*.swift -o "$tmp/negotiation"
"$tmp/negotiation" "$@"
if [[ -n "${STILLWICK_STAGE18_SNAPSHOT:-}" ]]; then
    bash Mac/Recovery/village.sh verify "$STILLWICK_STAGE18_SNAPSHOT"
    "${swift[@]}" -O "${engine[@]}" Mac/Tests/Stage17/MigrationTests.swift -o "$tmp/migration"
    "$tmp/migration" "$STILLWICK_STAGE18_SNAPSHOT"
fi
if [[ "${STILLWICK_TEST_GPU:-}" == 1 || -n "${STILLWICK_TEST_LLM:-}" ]]; then
    python="$HOME/Library/Application Support/StillwickModels/mlx/bin/python"
    if [[ -x "$python" ]]; then
        [[ "$(pmset -g batt)" == *"AC Power"* ]] || { echo "Use AC for the GPU trial." >&2; exit 2; }
        "$python" -I -B Mac/Tests/Stage19/forecast_test.py
    elif [[ -z "${STILLWICK_TEST_LLM:-}" ]]; then
        echo "Skipping optional MLX comparison. No local MLX installation."
    else
        echo "Run Mac/Language/setup.sh for the selected size first." >&2; exit 2
    fi
fi
if [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
    [[ "$STILLWICK_TEST_LLM" == 8 || "$STILLWICK_TEST_LLM" == 14 ]] || exit 2
    "${swift[@]}" -O "${core[@]}" Mac/Tests/Stage19/AgreementTrial.swift -o "$tmp/agreements"
    "$tmp/agreements"
fi
