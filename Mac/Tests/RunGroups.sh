# Sourced after the signed playback checks in Mac/test.sh. Keep one Mac
# runner and split the long, independent offline replays across its cores.
if [[ ${1:-} == --parallel ]]; then
    if [[ -n ${STILLWICK_TEST_LLM:-} || -n ${STILLWICK_TEST_GPU:-} ]]; then
        echo "Run live model or GPU checks sequentially." >&2
        exit 2
    fi
    run_group() (
        set -euo pipefail
        tmp="$tmp/$1"
        mkdir "$tmp"
        for group in "$@"; do
            echo "Starting $group"
            "$group"
            echo "Passed $group"
        done
    )
    run_group test_early_village test_planning &
    early=$!
    run_group test_generations test_later_stages &
    generations=$!
    run_group test_seasons_to_post &
    seasons=$!
    result=0
    for pid in "$early" "$generations" "$seasons"; do
        wait "$pid" || result=1
    done
    exit "$result"
fi

test_early_village
test_generations
test_seasons_to_post
test_planning
test_later_stages
