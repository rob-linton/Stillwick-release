#!/bin/bash
# Explicit, one-time installation. The companion never invokes this script.
set -euo pipefail
umask 077

if [[ $# != 1 || ( ${1:-} != 14 && ${1:-} != 8 ) ]]; then
    echo "Usage: bash Mac/Language/setup.sh 14|8" >&2
    exit 2
fi
if [[ $(uname -s) != Darwin || $(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null) != 1 ]]; then
    echo "Stillwick MLX requires Apple silicon." >&2
    exit 1
fi
version=$(/usr/bin/sw_vers -productVersion)
if (( ${version%%.*} < 15 )); then
    echo "Stillwick MLX requires macOS 15 or later." >&2
    exit 1
fi
minimum=16
if [[ $1 == 14 ]]; then minimum=32; fi
if (( $(/usr/sbin/sysctl -n hw.memsize) < minimum * 1024 * 1024 * 1024 )); then
    echo "Stillwick requires at least $minimum GiB unified memory to load Qwen3 ${1}B." >&2
    exit 1
fi
if ! command -v uv >/dev/null; then
    echo "Install uv to set up the local model." >&2
    exit 1
fi

source_dir=$(cd "$(dirname "$0")" && pwd -P)
root="$HOME/Library/Application Support/StillwickModels"
runtime="$root/mlx"
python="$runtime/bin/python"
if [[ ! -e "$runtime" ]]; then
    # An Intel build of uv running under Rosetta defaults to x86_64.
    target=cpython-3.12.11-macos-aarch64-none
    managed=$(uv python dir --no-config)
    interpreter="$managed/$target/bin/python3.12"
    if [[ ! -x "$interpreter" ]]; then
        uv python install --no-config --no-bin "$target"
    fi
    mkdir -p "$root"
    uv venv --no-config --no-project --no-python-downloads --python "$interpreter" "$runtime"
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

uv pip install --no-config --python "$python" --python-platform aarch64-apple-darwin \
    --no-deps --no-build --requirements "$source_dir/requirements.txt"
exec "$python" -I -B "$source_dir/fetch.py" "$1"
