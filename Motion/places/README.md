# Stage 13 · Working on the street

The [site marks](../../Mac/Scenes/PlaceSite.swift) locate each project in the three paintings. The [walk](../../Mac/Scenes/PlaceWorkerWalk.swift) mirrors the approach about that mark and sets each actor's working distance. A low stroke clears the bent knee. Tall fittings take a shorter reach. Both come from the same scale as the permanent fixture. The eyelet on the lantern and the grips of its two bearers coincide at tick 900, even when a child and a grown-up exchange it.

| Editable part | What to change |
| --- | --- |
| [Pose](pose.cjs) | Ankle support, counterbalance on descent, seated height, sleeve and wrist solution. A small child's boots hang free on the seat. |
| [Wood](wood.cjs) | Rule, marking pencil, advancing saw, mallet and rebound, sanding block and cloth. |
| [Garden](garden.cjs) | Trowel, root ball, planting, watering can, stream and droplets. |
| [Brass](brass.cjs) | Fitting the clock wheel, turning a key and painting trim. |
| [Visits](visit.cjs) | Rest, conversation, butterfly, reading, eating and passing a light. The [paper lantern](../../Mac/Scenes/PlaceWorkerLantern.swift) rides the [parcel layer](../../Mac/Scenes/StoryParcel.swift). |
| [Timing](timing.cjs) | Drawing exposures, reused returns and work cycles. Keep the middle of the hammer stroke aligned with the change in the project. |
| [Page selection](../../Mac/Scenes/PlaceWorkerPage.swift) | Select a single walking and acting book per person. Changes here must agree with the timing source. |

## Bake and check

With the [Motion dependencies](../package.json) installed, run `node Motion/places/bake.cjs` at the project root. A list of costume names limits the bake, as in `node Motion/places/bake.cjs florist grandad`. Commit each PNG and JSON pair with its source. Run `node Motion/places/check.cjs` to compare all 10,850 drawings against their packed cells. Checks include transparent margins, arm length, ankle support, seat height, mallet contacts and both hands on the lantern.

The books reuse existing walk and turn drawings. Each eight-second performance has 192 exposures including holds, with all 24 stride drawings intact. The largest texture is 3264 × 3888, about 48.4 MiB decoded as RGBA. Only visible appointments request a book, at most two people for these outings. The shared clock drives finite Core Animation cues. Held scenes copy one cell per person and release the pages. Video, masks, other actors and compositor memory are separate.

## Review

[CraftShots](../../Mac/Tests/Stage13/CraftShots.swift) finds appointments in a disposable three-street Generations village with seed 71. [CraftChecks](../../Mac/Tests/Stage13/CraftChecks.swift) verifies the native layers, midpoint, gestures, ribbon anchors, still cells and departure. For individual previews, build the Mac application and run the following from the project root.

```sh
out=Build/Stage13/Work
mkdir -p "$out/Preview"
xcrun --sdk macosx swiftc -swift-version 5 -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Routes,Scenes}/*.swift \
    Mac/Playback/MarketAmbience.swift Mac/Tests/Stage06/Review{Target,Clip}.swift \
    Mac/Tests/Stage13/Craft*.swift -o "$out/craft"
"$out/craft" "$PWD/Build/Stillwick.app"
"$out/craft" "$PWD/Build/Stillwick.app" --preview "$out/Preview"
```

With FFmpeg on the path, `--reel` writes the silent 960 × 540 BGRA frames at 30 fps to standard output. Pipe the frames directly into an encoder. The edit samples ticks 720 through 1079 of each selected hour in the order defined by CraftShots, preserving real-time speed between cuts.
