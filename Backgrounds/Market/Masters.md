# Stillwick background masters

The [source paintings](../../Masters/Street/Paint) and four assembled PNGs live in Git LFS. The Mac bundles contain the movies, posters and resident resources. The original sound-study illustrations under ASSETS remain visual references.

| View | Master | Export | Separate artwork |
| --- | --- | --- | --- |
| [Skygarden](../../Masters/Street/Skygarden.png) | 6336 × 3968 | 3168 × 1984 at 24 fps | Floating shrine, orrery, bridge, tram bend, wheel and forge |
| [East](../../Masters/Street/East.png) | 6880 × 2880 | 3440 × 1440 at 25 fps | Empty mountain railway, boiler house, bathhouse entrance and quay |
| [West](../../Masters/Street/West.png) | 6880 × 2880 | 3440 × 1440 at 24 fps | Empty station, postal airship, post office and flower steps |
| [Morning](../../Masters/Street/Morning.png) | 6336 × 3968 | Daylight study, still only | Mill, glasshouse with lift and original bridge |

## Painting and registration

On 29 December 2026 the built-in ImageGen tool redrew sections of Stillwick’s own [East and West paintings](Street/Prompts.md) and the assembled [Skygarden](Skygarden/README.md) and [Morning](../README.md) guides. The resulting fine detail is newly painted. The originals remain available. Each source keeps surrounding paint so its silhouette can be adjusted later. No third-party reference files or additional credits were introduced in this pass.

The tool returned 1939 × 811 for a whole street. To obtain finer detail, we generated overlapping sections from small crops of the original paintings. Side streets have three rows of five 418 × 295 guides and market variations have four rows of five 349 × 275 guides. Numbering starts at zero and runs left to right. Both market variations use Skygarden 15–19 for the paving and foreground stalls. The project retains 65 numbered sections and 17 additional object paintings. The generated widths and heights vary slightly. The build reads each file’s actual dimensions.

The common brief was to trace the same framing, placement, light, palette and edge crossings, resolve each material with delicate high-definition ink and brushwork, retain atmospheric depth and leave the village empty. Whole-object passes preserve the surrounding scenery for masking. The Pass and Station inputs came from crops of the assembled streets with an additional instruction to remove the parked tram and reveal the unoccupied railway. They replace those areas before a moving carriage enters.

1. [Layout](../../Motion/build/street/layout.cjs) maps each guide to the master. Each wing includes its original 16-master-pixel side trim. The central route uses 1584 × 992 drawing units with four master pixels per unit.
2. [Registration](../../Motion/build/street/register.cjs) measures local displacement and broad colour differences against the guide. [Paving](../../Motion/build/street/market-paving.cjs) follows a common plane to keep repeated stones and leaf shadows from pulling the drawing out of shape. [Placement](../../Motion/build/street/place.cjs) limits compression near borders.
3. [Joining](../../Motion/build/street/join.cjs) finds paths through similar paint. [Street objects](../../Motion/build/street/layers.cjs) and [market objects](../../Motion/build/street/market-layers.cjs) cover important crossings with continuous drawings. Assembly writes each object as a transparent PNG beside the review master. The registration guides beneath some objects also contain those objects. Moving an entire building would require painting the newly exposed area.
4. [Movie preparation](../../Motion/build/painting.cjs) reduces the master to half size in RGB with a two-lobe Lanczos filter, then adds the animated layers in the original coordinates. A [separate set of silhouettes](../../Motion/effects/village/street-depth.cjs) tests which part of each stair rail should be in front of a visitor. These placement studies do not change the apprentice’s market route.

## Rebuild and review

Install the [Motion tools](../../Motion/README.md#build-locally) and fetch Git LFS. Use a fresh directory under Build from the repository root. An ordinary movie export uses the assembled master directly. Reassembly needs no image generation or API key.

The optional `--layers` switch writes an [OpenRaster project](../../Motion/build/street/openraster.cjs) for each painting. Each project contains the registered background, transparent architectural layers at their master coordinates, a thumbnail and the merged view. The numbered source paintings remain individually editable in the Paint directory. Use macOS zip and unzip for the layered export and [independent composition check](../../Motion/test/layers.cjs).

```sh
mkdir -p Build
review="$(mktemp -d "$PWD/Build/Review.XXXXXX")"
for panel in Skygarden East West Morning; do
  node Motion/build/street/assemble.cjs "$panel" "$review" --layers
  cmp "$review/$panel.png" "Masters/Street/$panel.png"
  node Motion/test/layers.cjs "$review/$panel.ora"
done
ffmpeg -nostdin -n -i "$review/Morning.png" -vf 'scale=3168:1984:flags=lanczos+accurate_rnd:param0=2' -frames:v 1 "$review/Morning-preview.png"
node Motion/build/street/depth-preview.cjs "$review"
npm --prefix Motion test
```

For a deliberate change, generate the guides with the same assembly command and a final `--guides` argument. The two clean railway paintings use the assembled streets as their guides. Edit the affected paintings or paths, rebuild into the review directory and inspect changed areas before replacing a master. The comparison above expects identical files for unchanged artwork and the same renderer version.

Inspect joins and all four outer edges at actual size. Check the empty and occupied railway, lamp and chimney centres, bridge openings, stair posts and shoe contacts. Inspect the encoded movies at display size because the video colour conversion and compression can change small details.
