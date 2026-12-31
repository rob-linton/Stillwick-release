#!/bin/bash
# Explicit, one-time installation. The companion never invokes this script.
set -euo pipefail
umask 077

if [[ $# -gt 2 || ( ${1:-} != 14 && ${1:-} != 8 ) ]]; then
    echo "Run bash Mac/Language/setup.sh 14|8 [offline-kit-directory]" >&2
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

source_dir=$(cd "$(dirname "$0")" && pwd -P)
root="$HOME/Library/Application Support/StillwickModels"
size=$1
shift
if [[ $# == 1 ]]; then
    if [[ ! -d "$1/Installers" || ! -d "$1/Qwen3-${size}B-4bit" ]]; then
        echo "Expected Installers and Qwen3-${size}B-4bit in the offline kit." >&2
        exit 1
    fi
    /bin/bash "$source_dir/runtime.sh" "$1"
    exec "$root/mlx/bin/python" -I -B "$source_dir/fetch.py" "$size" --source "$1"
fi
/bin/bash "$source_dir/runtime.sh"
exec "$root/mlx/bin/python" -I -B "$source_dir/fetch.py" "$size"
