#!/bin/bash
# Private helper for setup.sh. Only the online path can populate Installers.
set -euo pipefail
umask 077
source_dir=$(cd "$(dirname "$0")" && pwd -P)
root="$HOME/Library/Application Support/StillwickModels"
inputs="$root/Installers"
offline=0
if [[ $# == 1 ]]; then
    inputs="$1/Installers"
    offline=1
else
    mkdir -p "$inputs/wheels"
fi
mkdir -p "$root"
work=$(/usr/bin/mktemp -d "$root/.setup.XXXXXXXX")
trap 'rm -rf "$work"' EXIT

# Pin both tool archives before executing anything from either. Each wheel
# gets the same check here, and a second check from uv during installation.
require_archive() {
    local url=$1 path=$2 expected=$3 actual file=$2
    if [[ ! -f "$path" ]]; then
        if (( offline )); then
            echo "Offline kit is missing $path" >&2
            exit 1
        fi
        echo "Fetching ${path##*/}"
        file="$work/download"
        /usr/bin/curl --disable --fail --silent --show-error --location --max-redirs 8 \
            --proto '=https' --proto-redir '=https' --connect-timeout 30 --retry 3 \
            --speed-time 120 --speed-limit 1024 --output "$file" "$url"
    fi
    actual=$(/usr/bin/shasum -a 256 <"$file")
    if [[ -L "$path" || ${actual%% *} != "$expected" ]]; then
        echo "Archive failed SHA-256 or symlink check at $path" >&2
        exit 1
    fi
    if [[ "$file" != "$path" ]]; then mv "$file" "$path"; fi
}

uv_tar=uv-aarch64-apple-darwin.tar.gz
python_tar=cpython-3.12.11+20250723-aarch64-apple-darwin-install_only_stripped.tar.gz
require_archive "https://github.com/astral-sh/uv/releases/download/0.8.3/$uv_tar" \
    "$inputs/$uv_tar" 9ebfe9f3b51187932ef97270b689da48261acacadd6ea7018d2cc62719c86ffe
require_archive "https://github.com/astral-sh/python-build-standalone/releases/download/20250723/${python_tar/+/%2B}" \
    "$inputs/$python_tar" ba814d8d611898aee3c6daed53a535a93345a6b4984ebe62f9aa38646255a5bf

# Pairs of URL comments and version/hash pins make the same requirements
# file usable as both an archive inventory and uv's install specification.
while IFS= read -r source; do
    IFS= read -r requirement
    wheel=${source#\# }
    [[ "$wheel" == https://files.pythonhosted.org/packages/*.whl ]]
    require_archive "$wheel" "$inputs/wheels/${wheel##*/}" "${requirement##*sha256:}"
done < "$source_dir/requirements.txt"

/usr/bin/tar -xzf "$inputs/$uv_tar" -C "$work" uv-aarch64-apple-darwin/uv
run_uv() {
    /usr/bin/env -i HOME="$HOME" PATH=/usr/bin:/bin TMPDIR="$work" \
        "$work/uv-aarch64-apple-darwin/uv" --no-config --no-cache --offline "$@"
}

base="$root/cpython-3.12.11-20250723"
runtime="$root/mlx"
python="$runtime/bin/python"
if [[ ! -e "$runtime" ]]; then
    if [[ ! -e "$base" ]]; then
        /usr/bin/tar -xzf "$inputs/$python_tar" -C "$work"
        mv "$work/python" "$base"
    fi
    run_uv venv --no-project --no-python-downloads --python "$base/bin/python3.12" "$runtime"
fi
if [[ ! -x "$python" ]] || ! "$python" -I -B -c '
import platform, sys
from pathlib import Path
valid = (sys.version_info[:3] == (3, 12, 11) and platform.machine() == "arm64"
         and sys.prefix != sys.base_prefix and Path(sys.prefix).samefile(sys.argv[1]))
sys.exit(0 if valid else 1)
' "$runtime"; then
    echo "Expected a dedicated arm64 Python 3.12.11 environment at $runtime" >&2
    exit 1
fi
run_uv pip install --python "$python" --python-platform aarch64-apple-darwin \
    --no-index --find-links "$inputs/wheels" --require-hashes --no-deps --no-build \
    --requirements "$source_dir/requirements.txt"
run_uv pip check --python "$python"
