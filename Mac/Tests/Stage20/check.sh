#!/bin/bash
# Isolated simulations. Only a verified, explicitly named backup may be
# read for migration. An offline model and MLX are optional.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5
       -parse-as-library -whole-module-optimization -num-threads 2)
engine=(Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift)
core=("${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift
      Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift)
if [[ "${1:-}" == --long ]]; then swift+=(-O); fi
"${swift[@]}" "${engine[@]}" Mac/Tests/Stage20/CollectiveTests.swift -o "$tmp/collective"
"$tmp/collective" "$@"
"${swift[@]}" "${core[@]}" Mac/Tests/Stage20/CivicTests.swift -o "$tmp/relay"
"$tmp/relay" "$@"
if [[ -n "${STILLWICK_STAGE19_SNAPSHOT:-}" ]]; then
    bash Mac/Recovery/village.sh verify "$STILLWICK_STAGE19_SNAPSHOT"
    "${swift[@]}" "${engine[@]}" Mac/Tests/Stage17/MigrationTests.swift -o "$tmp/migration"
    "$tmp/migration" "$STILLWICK_STAGE19_SNAPSHOT"
fi
if [[ "${STILLWICK_TEST_GPU:-}" == 1 || -n "${STILLWICK_TEST_LLM:-}" ]]; then
    python="$HOME/Library/Application Support/StillwickModels/mlx/bin/python"
    if [[ -x "$python" ]]; then
        [[ "$(pmset -g batt)" == *"AC Power"* ]] || { echo "Run the Metal trial on AC." >&2; exit 2; }
        "$python" -I -B Mac/Tests/Stage20/civic_test.py
    elif [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
        echo "Follow Mac/Language/README.md for the local model first." >&2; exit 2
    else
        echo "Optional MLX comparison skipped. No MLX runtime."
    fi
fi
if [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
    [[ "$STILLWICK_TEST_LLM" == 8 || "$STILLWICK_TEST_LLM" == 14 ]] || exit 2
    "${swift[@]}" "${core[@]}" Mac/Tests/Stage20/CivicTrial.swift -o "$tmp/trial"
    "$tmp/trial"
fi
