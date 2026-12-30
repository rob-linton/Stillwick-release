# Growing places

Each panel gets a `PlaceStage`. A single display can show all eight
landmarks. A street's recorded address stays put across display changes.
The marks in [PlaceSite](PlaceSite.swift) double as the worker's counter
and as the visitor's destination. They use the same top-left pavement
grid and masks as [NeighbourSite](NeighbourSite.swift). The cutouts
themselves start at ground level and face up. A standing adult measures
200 drawing units. The bench seat is at 52, and the low and high work
points are at 53 and 110. A change to a mark moves the work with it.

## Artwork

[PlaceInk](PlaceInk.swift) selects a paint recipe by kind, building
progress, wear and, for the garden and tree, age and season. At each
settled work session the materials, frame, fittings or finished article
appear from the saved record. Salt-green brass and weathered wood give
way to fresh paint after repair. Garden blossoms and the tree canopy
grow over three watched days. The drawing modules share StoryInk's
enamel, wood and paper palette.

- [Joinery](PlaceJoinery.swift) draws the bench, landing, library and
  bakery sign. [Garden](PlaceGarden.swift) paints leaves, flowers, snow
  and the planted memorial.
- [Clock](PlaceClock.swift) pivots the two hands and pendulum separately.
  The hands read the village hour and minute. [Lights](PlaceLights.swift)
  suspends five lanterns on independent cords. After a celebration, a
  small glow remains above the dusk wash until midnight.
- [Visitor](PlaceVisitor.swift) schedules at most one wildlife detail per
  street in an hour. A pier brings ducks and, in warm weather, ducklings
  and dragonflies. A bench attracts a robin. Gardens host butterflies
  and summer fireflies. Spring petals and autumn leaves drift from
  the memorial. [Ducks](PlaceDucks.swift) uses the open water in each
  painting. [Wings](PlaceWings.swift) works in the site's local grid.

## Playback and review

No extra alarms or movie players run. A street keeps one current stamp
per record. [PostalMotion](PostalMotion.swift) builds finite Core
Animation tracks only for the parts in motion. A paused desktop or a
newly attached panel samples the curves at the saved tick. Clock and
lantern images in the journal use the same drawing and an explicit
snapshot of the moving parts. Empty streets drop their stamps and
tracks.

[LandmarkTests](../Tests/Stage13/LandmarkTests.swift) checks the fallback
layout on all three streets, construction, wear, journal stills, clock
timing, night lighting and held layers. It also follows appointments in
a disposable Generations village. To inspect the art separately, build
from the repository root and provide an output directory. The three
PNGs deliberately crowd all eight finished landmarks on each street.

```sh
out=Build/Stage13/Landmarks
mkdir -p "$out"
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage13/Landmark*.swift -o "$out/proof"
"$out/proof"
"$out/proof" "$out"
"$out/proof" --wildlife | ffmpeg -f rawvideo -pix_fmt bgra -s 1280x720 -r 30 -i - \
    -c:v libx264 -crf 15 -pix_fmt yuv420p -movflags +faststart "$out/landmarks.mp4"
```

The silent film selects four-second details from seed 71. It uses the
poster, seasonal painting, day lighting and landmark layers. People and
the background movie are left out of this camera to keep the details
visible.
