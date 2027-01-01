# Sourced by stage.sh. A failed check must abort the release.
# Paths and expected code identities are set by the driver.
# shellcheck disable=SC2154
check_backup() {
    bash Mac/Recovery/village.sh verify "$backup"
    [[ -s "$backup/Preferences.plist" && -s "$backup/SaverPreferences.plist" ]] ||
        fail "Keep both preference exports with this release"
}
signature() {
    local info hash
    [[ -d "$1" && ! -L "$1" ]] || fail "Expected bundle missing or linked at $1"
    codesign --verify --strict --deep "$1" || fail "Invalid signature at $1"
    info=$(codesign -dv --verbose=4 "$1" 2>&1) || fail "Missing code identity"
    grep -Fxq "Identifier=$2" <<< "$info" || fail "Unexpected identifier at $1"
    hash=$(sed -n 's/^CDHash=//p' <<< "$info")
    [[ $hash =~ ^[0-9a-f]{40}$ ]] || fail "Missing code directory hash"
    printf '%s\n' "$hash"
}
selected() {
    local selection
    selection=$(defaults -currentHost read com.apple.screensaver moduleDict)
    if ! grep -Fq 'moduleName = Stillwick;' <<< "$selection" ||
       ! grep -Fq "path = \"$saver\";" <<< "$selection"; then
        fail "Check the selected saver in System Settings"
    fi
}
owner() {
    local pid
    pid=$(lsof -t "$live/Village.lock") || fail "Expected a running village owner"
    "$tmp/host" owner "$app" "$pid" || fail "Check the companion path and owner count"
    printf '%s\n' "$pid"
}
idle() {
    "$tmp/host" idle
    if pgrep -x 'ScreenSaverEngine|legacyScreenSaver' >/dev/null; then
        fail "Defer until the saver host exits"
    else
        [[ $? == 1 ]] || fail "Cannot check saver processes"
    fi
}
checkpoint() {
    sqlite3 -readonly "$1/Village.sqlite" '.timeout 5000' \
        "SELECT json_array(s -> 'village', s -> 'seed'), s ->> 'elapsed', s ->> '$.life.pace'
         FROM (SELECT CAST(state AS TEXT) AS s FROM village WHERE id=1)
         WHERE s ->> 'village' IS NOT NULL AND s ->> 'seed' IS NOT NULL;"
}
# Avoid competing with the running writer. Read a stable private copy only.
quiet_file() {
    local db="$live/Village.sqlite"
    [[ -s $db && ! -L $db && ! -e $db-journal && ! -e $db-wal && ! -e $db-shm ]] ||
        fail "Wait for a quiet database"
}
continuity() {
    local old tick prior current next pace
    prior=$(checkpoint "$backup/Stillwick")
    quiet_file
    cp -c "$live/Village.sqlite" "$tmp/Village.sqlite"
    cmp -s "$live/Village.sqlite" "$tmp/Village.sqlite" || fail "Checkpoint changed, retry when idle"
    quiet_file
    [[ $(sqlite3 -readonly "$tmp/Village.sqlite" 'pragma integrity_check') == ok ]] || fail "Check the checkpoint"
    current=$(checkpoint "$tmp")
    IFS='|' read -r old tick _ <<< "$prior"
    IFS='|' read -r current next pace <<< "$current"
    [[ -n "$old" && "$old" == "$current" && $tick =~ ^[0-9]+$ && $next =~ ^[0-9]+$ && $next -ge $tick ]] ||
        fail "Check village identity, seed and elapsed time"
    if [[ $1 == verified ]]; then
        [[ "$pace" == Generations ]] || fail "Check Generations at the next saved checkpoint"
        echo "Village identity and Generations verified, watched tick $tick to $next"
    fi
}
settings() {
    [[ $(defaults read "$desktop" familyCalendar) == Generations &&
       $(defaults read "$desktop" sound) == 1 &&
       $(defaults -currentHost read "$module" sound) == 1 ]]
}
installed() {
    actualApp=$(signature "$app" "$desktop")
    actualCopy=$(signature "$copy" "$module")
    actualSaver=$(signature "$saver" "$module")
    [[ $actualCopy == "$actualSaver" ]] || fail "Resolve the mixed saver versions before continuing"
}
matches() { [[ $actualApp == "$newApp" && $actualSaver == "$newSaver" ]]; }
verify() {
    matches || fail "Installed code differs from the tested build"
    selected
    settings || fail "Check Generations and both Stillwick sound settings"
    local first
    first=$(owner)
    sleep 2
    continuity verified
    [[ $first == "$(owner)" ]] || fail "Writer changed during verification"
    echo "Matched companion and both saver copies, one owner, Stillwick selected and sound enabled"
}
