#!/bin/bash
# Update an existing, selected Stillwick installation. See Stages.md for the
# build, test and publication gates. Never open a saver or restore a database.
set -euo pipefail
umask 077
ulimit -c 0
fail() { echo "$*" >&2; exit 1; }
[[ $# == 3 && $1 =~ ^(record|verify|install)$ ]] ||
    fail "Usage: bash Mac/Recovery/stage.sh record|verify|install candidate-build private-backup"
mode=$1
candidate=$(cd "$2" && pwd -P)
backup=$(cd "$3" && pwd -P)
cd "$(dirname "$0")/../.."
root=$(pwd -P)
app="$root/Build/Stillwick.app"
copy="$root/Build/Stillwick.saver"
saver="$HOME/Library/Screen Savers/Stillwick.saver"
live="$HOME/Library/Application Support/Stillwick"
desktop=com.rob-linton.stillwick.desktop
module=com.rob-linton.stillwick.saver
[[ $EUID != 0 && "$candidate" != "$root/Build" ]] || fail "Use a separate build in your own account"
tmp=$(mktemp -d)
restart=no
locked=no
lock="$root/Build/.stage-install"
cleanup() {
    if [[ $restart == yes ]]; then open -gj "$app" || echo "Reopen the previous companion" >&2; fi
    if [[ $locked == yes ]]; then rmdir "$lock"; fi
    rm -rf "$tmp"
}
trap cleanup EXIT
. Mac/Recovery/StageChecks.sh

check_backup
newApp=$(signature "$candidate/Stillwick.app" "$desktop")
newSaver=$(signature "$candidate/Stillwick.saver" "$module")
stamp="$candidate/Stage.txt"
tree=$(git rev-parse 'HEAD^{tree}')
printf '%s\n' "$tree" "$newApp" "$newSaver" > "$tmp/expected"
if [[ $mode == record ]]; then
    changes=$(git status --porcelain)
    [[ -z $changes && ! -e "$stamp" ]] || fail "Use a clean commit and a fresh build"
    diff -qr Mac "$candidate/../Mac" || fail "Build inputs differ from this commit"
    [[ "$candidate/../Motion" -ef Motion ]] || fail "Link the build to the checkout's Motion directory"
    cp "$tmp/expected" "$stamp"
    exit
fi
cmp "$tmp/expected" "$stamp" || fail "Check the tested Git tree and both signed bundles"
swift=(xcrun --sdk macosx swiftc -parse-as-library -swift-version 5 -whole-module-optimization)
"${swift[@]}" Mac/Recovery/PairHost.swift -o "$tmp/host"
if [[ $mode == install ]]; then
    mkdir "$lock" || fail "Inspect the pending installation first"
    locked=yes
fi
selected
installed
if [[ $mode == verify ]]; then verify; exit; fi
head=$(git rev-parse HEAD)
published() {
    local changes remote
    changes=$(git status --porcelain)
    remote=$(git ls-remote --exit-code origin refs/heads/main | cut -f1)
    [[ $(git branch --show-current) == main && -z $changes && $(git rev-parse HEAD) == "$head" &&
       $(git rev-parse 'HEAD^{tree}') == "$tree" && $(git rev-parse origin/main) == "$head" &&
       $remote == "$head" ]] || fail "Install only from the published main commit"
}
published
if matches && settings; then verify; exit; fi
idle
pid=$(owner)
continuity before
"${swift[@]}" Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage17/MigrationTests.swift -o "$tmp/migration"
mkdir -p Build/Releases
work=$(mktemp -d "$root/Build/Releases/Swap.XXXXXX")
echo "Private installation record $work"
mkdir "$work/Companion" "$work/Installed"
a="$work/Companion/Stillwick.app"
b="$work/Companion/Stillwick.saver"
c="$work/Installed/Stillwick.saver"
cp -cR "$candidate/Stillwick.app" "$a"
cp -cR "$candidate/Stillwick.saver" "$b"
cp -cR "$candidate/Stillwick.saver" "$c"
[[ $(signature "$a" "$desktop") == "$newApp" && $(signature "$b" "$module") == "$newSaver" &&
   $(signature "$c" "$module") == "$newSaver" ]] || fail "Check staged copies"
printf '%s\n' "$head" "$actualApp" "$actualSaver" "$newApp" "$newSaver" > "$work/Release.txt"
published
selected
idle
[[ $(owner) == "$pid" ]] || fail "Writer changed during preparation"
"$tmp/host" stop "$app" "$pid"
restart=yes
if lsof -t "$live/Village.lock" >/dev/null; then fail "Owner changed during shutdown"; fi
continuity before
backup=$(bash Mac/Recovery/village.sh backup)
echo "$backup" | tee "$work/backup.path"
check_backup
sqlite3 -readonly "$live/Village.sqlite" .dump > "$tmp/live"
sqlite3 -readonly "$backup/Stillwick/Village.sqlite" .dump > "$tmp/saved"
cmp -s "$tmp/live" "$tmp/saved" || fail "Backup differs from the stopped village"
"$tmp/migration" "$backup" | tee "$work/migration.log"
check_backup
selected
idle
if lsof -t "$live/Village.lock" >/dev/null; then fail "Another owner started"; fi
restart=no
if "$tmp/host" swap "$a" "$app" "$b" "$copy" "$c" "$saver"; then
    touch "$work/swapped"
else
    status=$?
    if [[ $status == 2 ]]; then restart=yes; fi
    exit "$status"
fi
installed
matches || fail "Inspect the exchanged bundles before launching"
defaults write "$desktop" familyCalendar -string Generations
defaults write "$desktop" sound -bool true
defaults -currentHost write "$module" sound -bool true
open -gj "$app"
for ((i=0; i<60; i++)); do
    if owner >/dev/null 2>&1; then break; fi
    sleep 0.5
done
verify
touch "$work/verified"
