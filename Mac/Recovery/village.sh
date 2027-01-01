#!/bin/bash
# A separate SQLite snapshot and two optional preference exports. No live
# files are replaced. Only "backup" reads the current user's village.
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin

fail() { printf '%s\n' "$*" >&2; exit 1; }
usage() { fail "Usage: bash Mac/Recovery/village.sh backup | verify BACKUP | extract BACKUP NEW_DIRECTORY"; }

check_database() {
    local file=$1
    [[ -s "$file" && ! -L "$file" ]] || fail "Missing village database"
    [[ $(sqlite3 -readonly "$file" 'PRAGMA integrity_check;') == ok ]] || fail "SQLite integrity check failed"
    [[ $(sqlite3 -readonly "$file" 'SELECT count(*) FROM village WHERE id=1 AND length(state)>0;') == 1 ]] ||
        fail "No saved village checkpoint"
    sqlite3 -readonly "$file" "SELECT 'Save format ' || json_extract(CAST(state AS TEXT), '$.schema') ||
        ', watched tick ' || json_extract(CAST(state AS TEXT), '$.elapsed') FROM village WHERE id=1;"
}

# Never ask shasum to open paths supplied by a manifest. Match against
# the known names in our own order, including the older Stage 15 layout.
hashes() {
    local files=(Stillwick/Village.sqlite) item
    for item in Preferences.plist SaverPreferences.plist Revision.txt; do
        if [[ -e "$item" || -L "$item" ]]; then
            [[ -f "$item" && ! -L "$item" ]] || fail "Invalid $item"
            files+=("$item")
        fi
    done
    shasum -a 256 "${files[@]}"
}

verify_backup() (
    cd -- "$1"
    [[ ! -L Stillwick && ! -L Stillwick/Village.sqlite && -f Village.sha256 && ! -L Village.sha256 ]] ||
        fail "Incomplete backup"
    hashes | cmp -s - Village.sha256 || fail "Backup contents do not match Village.sha256"
    check_database Stillwick/Village.sqlite
    for item in Preferences.plist SaverPreferences.plist; do
        if [[ -e "$item" ]]; then plutil -lint "$item"; fi
    done
)

save_preferences() {
    local file=$1
    shift
    if defaults "$@" - > "$file.tmp" 2>/dev/null && plutil -lint "$file.tmp" >/dev/null; then
        mv "$file.tmp" "$file"
    else
        rm -f "$file.tmp"
        printf 'No export available for %s. Reapply these settings in the UI.\n' "$file" >&2
    fi
}

case "${1:-}" in
    backup)
        [[ $# == 1 ]] || usage
        source_db="$HOME/Library/Application Support/Stillwick/Village.sqlite"
        [[ -s "$source_db" && ! -L "$source_db" ]] || fail "No saved Stillwick village in this account"
        repo=$(cd "$(dirname "$0")/../.." && pwd -P)
        parent="$HOME/Stillwick Backups"
        mkdir -p "$parent"
        destination=$(mktemp -d "$parent/Stillwick-$(date +%Y%m%d-%H%M%S).XXXXXX")
        cd "$destination"
        mkdir Stillwick
        sqlite3 -readonly "$source_db" '.timeout 5000' '.backup Stillwick/Village.sqlite'
        save_preferences Preferences.plist export com.rob-linton.stillwick.desktop
        save_preferences SaverPreferences.plist -currentHost export com.rob-linton.stillwick.saver
        if git -C "$repo" rev-parse --verify HEAD >/dev/null 2>&1; then
            git -C "$repo" rev-parse --verify HEAD > Revision.txt
        fi
        hashes > Village.sha256
        verify_backup . >&2
        printf '%s\n' "$destination"
        ;;
    verify)
        [[ $# == 2 ]] || usage
        verify_backup "$2"
        ;;
    extract)
        [[ $# == 3 ]] || usage
        verify_backup "$2"
        mkdir -- "$3" || fail "Use a new, absent directory. Existing data stays in place."
        cp "$2/Stillwick/Village.sqlite" "$3/Village.sqlite"
        chmod 600 "$3/Village.sqlite"
        cmp "$2/Stillwick/Village.sqlite" "$3/Village.sqlite"
        check_database "$3/Village.sqlite"
        ;;
    *) usage ;;
esac
