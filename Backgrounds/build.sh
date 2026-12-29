#!/bin/bash
# Build one background from aligned PNG sections. Requires ImageMagick 7.
set -euo pipefail

scene=${1:?Usage: build.sh scene-folder output.png}
output=${2:?Choose an output PNG}
command -v magick >/dev/null || { echo "ImageMagick 7 is required." >&2; exit 1; }
[[ $output == *.png && $output != */sections/* && $output != sections/* ]] ||
    { echo "Choose a PNG outside the source sections." >&2; exit 1; }

layers=()
{
    read -r size
    [[ $size =~ ^[0-9]+x[0-9]+$ ]] || { echo "Invalid scene size" >&2; exit 1; }
    while IFS= read -r id || [[ -n $id ]]; do
        [[ $id =~ ^[a-z0-9-]+$ ]] || { echo "Invalid section name" >&2; exit 1; }
        layer="$scene/sections/$id.png"
        actual=$(magick identify -format '%wx%h' "$layer")
        [[ $actual == "$size" ]] ||
            { echo "$id has size $actual, expected $size" >&2; exit 1; }
        layers+=("$layer")
    done
} < "$scene/layout.txt"

# Each point must belong to exactly one section. A gap or duplicate breaks the build.
[[ ${#layers[@]} -gt 0 ]] || { echo "Empty scene" >&2; exit 1; }
coverage=$(magick "${layers[@]}" -alpha extract -evaluate-sequence mean \
    -format '%[fx:round(255*minima)] %[fx:round(255*maxima)]' info:)
unit=$(( (255 + ${#layers[@]}/2) / ${#layers[@]} ))
[[ "$coverage" == "$unit $unit" ]] ||
    { echo "Check masks for gaps or overlaps." >&2; exit 1; }

magick "${layers[@]}" +repage -background none -layers flatten -strip "PNG24:$output"
printf 'Built %s from %s sections at %s\n' "$output" "${#layers[@]}" "$size"
