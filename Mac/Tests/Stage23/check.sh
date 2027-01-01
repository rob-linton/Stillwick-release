#!/bin/bash
# Default trials are offline, synthetic and never open the installation.
set -euo pipefail
umask 077
ulimit -c 0
cd "$(dirname "$0")/../../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swift=(xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5
       -parse-as-library -whole-module-optimization -num-threads 3)
engine=(Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift)
core=("${engine[@]}" Mac/Transport/*.swift Mac/Shared/{PowerPolicy,InputAge}.swift
      Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift)
case "${1:-}" in
  --long) swift+=(-O) ;;
  --model-only|--tokenizer-only) [[ -n "${STILLWICK_TEST_LLM:-}" ]] || { echo "Choose model size 8 or 14." >&2; exit 2; } ;;
  "") ;;
  *) echo "Usage: bash Mac/Tests/Stage23/check.sh [--long|--model-only|--tokenizer-only]" >&2; exit 2 ;;
esac
if [[ "${1:-}" != --model-only && "${1:-}" != --tokenizer-only ]]; then
    "${swift[@]}" "${engine[@]}" Mac/Tests/Stage23/Inquiry*.swift -o "$tmp/council"
    "$tmp/council" "$@"
    "${swift[@]}" "${core[@]}" Mac/Tests/Stage23/Review*.swift -o "$tmp/decisions"
    "$tmp/decisions" "$@"
    if [[ -n "${STILLWICK_STAGE22_SNAPSHOT:-}" ]]; then
        bash Mac/Recovery/village.sh verify "$STILLWICK_STAGE22_SNAPSHOT"
        "${swift[@]}" "${engine[@]}" Mac/Tests/Stage17/MigrationTests.swift -o "$tmp/migration"
        "$tmp/migration" "$STILLWICK_STAGE22_SNAPSHOT"
    fi
fi
if [[ "${STILLWICK_TEST_GPU:-}" == 1 || -n "${STILLWICK_TEST_LLM:-}" ]]; then
    [[ "$(pmset -g batt)" == *"AC Power"* ]] || { echo "Connect AC power first." >&2; exit 2; }
    python="$HOME/Library/Application Support/StillwickModels/mlx/bin/python"
    [[ -x "$python" ]] || { echo "Follow Mac/Language/README.md for MLX setup." >&2; exit 2; }
    "$python" -I -B Mac/Tests/Stage23/grid_test.py
fi
if [[ -n "${STILLWICK_TEST_LLM:-}" ]]; then
    [[ "$STILLWICK_TEST_LLM" == 8 || "$STILLWICK_TEST_LLM" == 14 ]] || exit 2
    "${swift[@]}" -D STILLWICK_REVIEW -O "${core[@]}" Mac/Tests/Stage21/PolicyTrial.swift -o "$tmp/trial"
    if [[ "${1:-}" == --tokenizer-only ]]; then
        cp Mac/Language/*.py Mac/Tests/Stage23/token_probe.py "$tmp/"
        unset STILLWICK_COUNCIL_PROOF
        echo "Scripted logits. Checking only the tokenizer, Metal and transport."
        STILLWICK_SCRIPT="$tmp/token_probe.py" STILLWICK_INQUIRIES=1 "$tmp/trial" > "$tmp/probe.log"
        grep -E '^Compared |^6 applied choices' "$tmp/probe.log" | sed -E 's/, owner\+worker.*wire/, wire/; s/, [0-9]+ input,.*$//'
    else
        if pgrep -f 'Stillwick[.]app/Contents/Resources/Language/infer[.]py' >/dev/null; then
            echo "A Stillwick model is already active. Run the isolated trial when it has stopped." >&2
            exit 2
        fi
        STILLWICK_INQUIRIES="${STILLWICK_INQUIRIES:-1}" "$tmp/trial"
    fi
fi
