#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bash Mac/build.sh
echo "Look for the leaf in the menu bar. Choose Try Motion for 30 Seconds on external power."
echo "For the screen saver, open Stillwick.saver and follow the macOS installer."
open -R "$PWD/Build/Stillwick.saver"
open "$PWD/Build/Stillwick.app"
