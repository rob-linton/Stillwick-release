#!/bin/bash
# Offline fixtures for the release gates. Never open a personal database,
# launch an application, edit preferences or consult a remote here.
set -euo pipefail
umask 077
unset STILLWICK_TEST_LLM STILLWICK_TEST_GPU
scratch=$(mktemp -d)
tmp=$scratch
trap 'rm -rf "$scratch"' EXIT
fail() { echo "$*" >&2; exit 1; }
. Mac/Recovery/StageChecks.sh
live="$tmp/current"
backup="$tmp/prior"
mkdir -p "$live" "$backup/Stillwick"
sqlite3 "$backup/Stillwick/Village.sqlite" <<'SQL'
CREATE TABLE village(id INTEGER PRIMARY KEY, state BLOB);
INSERT INTO village VALUES (1, CAST('{"village":"fixture","seed":18446744073709551615,"life":{"pace":"Generations"},"elapsed":88}' AS BLOB));
SQL
cp "$backup/Stillwick/Village.sqlite" "$live/"
continuity verified
sqlite3 "$live/Village.sqlite" "UPDATE village SET state = json_set(CAST(state AS TEXT), '$.elapsed', 89)"
continuity verified
for change in '"village":"other"' '"seed":18446744073709551614' '"elapsed":87' '"life":{"pace":"Village Life"}'; do
    cp "$backup/Stillwick/Village.sqlite" "$live/"
    sqlite3 "$live/Village.sqlite" "UPDATE village SET state = json_patch(CAST(state AS TEXT), '{$change}')"
    if (continuity verified) >/dev/null 2>&1; then fail "Unexpectedly accepted a changed village"; fi
done

# Confirm the shell propagates failures before the final command of each
# group and waits for all successful children.
step() { echo "$1" >> "$trace"; [[ "$1" != "$inject" ]]; }
test_early_village() { step 1; echo first; }
test_generations() { step 2; echo second; }
test_seasons_to_post() { step 3; echo third; }
test_planning() { step 4; echo fourth; }
test_later_stages() { step 5; echo fifth; }
export -f step test_early_village test_generations test_seasons_to_post test_planning test_later_stages
export trace="$tmp/trace" inject
for flag in '' '--parallel'; do
    for inject in 0 1 2 3 4 5; do
        export tmp="${trace%/*}/run-$inject-$flag"
        mkdir "$tmp"
        : > "$trace"
        if bash -eu Mac/Tests/RunGroups.sh $flag >/dev/null; then
            [[ $inject == 0 && $(sort "$trace" | paste -sd, -) == 1,2,3,4,5 ]] || fail "A test was lost"
        else
            [[ $inject != 0 ]] || fail "Unexpected dispatcher failure"
            grep -Fxq "$inject" "$trace" || fail "Missing injected failure"
        fi
    done
done
echo "Private release checkpoints and both test schedules passed"
