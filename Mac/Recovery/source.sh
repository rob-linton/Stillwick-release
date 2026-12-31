#!/bin/bash
# Archive the checked-out revision with the actual LFS files. Keep the
# simulation's private data and external runtime outside this source copy.
set -euo pipefail
umask 077
export COPYFILE_DISABLE=1
[[ $# == 0 ]] || { echo "Usage: bash Mac/Recovery/source.sh" >&2; exit 2; }
cd "$(dirname "$0")/../.."
git diff --quiet HEAD -- || { echo "Commit tracked changes before exporting" >&2; exit 1; }
revision=$(git rev-parse --verify HEAD)
git lfs version >&2
git lfs ls-files --long HEAD | while read -r digest flag name; do
    if [[ "$flag" != "*" || ! -f "$name" || -L "$name" ]]; then
        echo "Missing LFS material at $name. Run git lfs pull." >&2
        exit 1
    fi
    actual=$(/usr/bin/shasum -a 256 < "$name")
    [[ ${actual%% *} == "$digest" ]] || { echo "LFS checksum mismatch at $name" >&2; exit 1; }
done

parent="$HOME/Stillwick Backups"
mkdir -p "$parent"
out=$(mktemp -d "$parent/Source-${revision:0:12}.XXXXXX")
# List committed names explicitly. No worktree extras, ignored outputs,
# previous experiments or dependency caches enter the recovery archive.
git ls-tree --name-only -rz "$revision" | /usr/bin/tar -cf "$out/Stillwick.tar" --null -T -
git diff --quiet "$revision" -- || { echo "Source changed while exporting. Retry." >&2; exit 1; }
printf '%s\n' "$revision" > "$out/Revision.txt"
(
    cd "$out"
    /usr/bin/shasum -a 256 Stillwick.tar Revision.txt > Source.sha256
)
printf '%s\n' "$out"
