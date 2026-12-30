# The ginkgo cart

Follow the flour sacks on a copper steam wagon. On the next trip the grain stays aboard when the rear wheel works loose. The pin falls onto the paving, the boiler stops and a red pennant goes up. Watch the forge, then look for the carpenter in the green coat. His third tap seats the new pin. The repaired wagon rolls on once the [market](../../Mac/Village/CartDispatch.swift) can book its next trip.

## Drawings and movement

- [Engine and wheels](engine.cjs) paint the glazed cab, running gear, ginkgo crests, spokes and axle collars. [Cargo](load.cjs) keeps the flour bags, cut grain, fruit and iron separate from the suspended bed. A single visible wagon uses tight stamps copied from one shared page.
- [Carpenter](mender.cjs) shares his clothes and face with the [family drawings](../families/README.md). The forward boot supports the kneel. The arm bends to keep the mallet face at the hub. The [offline renderer](bake.cjs) checks its reach and contact and every cell's clear border. The 129 drawings include a walk, turn, descent, reach, hammer stroke and final check. Rise and retraction play in reverse.
- [Route](../../Mac/Scenes/CartRoad.swift) reads the booked street and the active district for that hour. The wagon travels from right to left. A neighbouring street can show the approach or onward trip. Each street owns a disjoint interval. The stop is the same on both sides of a transfer. Wheels roll according to the changing apparent radius on the painted lane. On the market the approach runs below the forge steps and the exit passes behind the low wall.
- [Movement](../../Mac/Scenes/CartMotion.swift) places the load, pin and wheels from any admitted tick. The [carpenter's cues](../../Mac/Scenes/CartMender.swift) put the mallet at the axle on ticks 750, 820 and 900. The [stage](../../Mac/Scenes/CartStage.swift) uses the existing presenter alarm for a crossing or gesture. Core Animation interpolates between those deadlines. A pause clears the tracks and keeps one cropped carpenter pose. The cart has no separate clock, player or audio.

## Repaint and inspect

Use the [Motion dependencies](../package.json) for the offline bake. Run `node Motion/cart/bake.cjs` from the project root. This rewrites the two PNG and JSON pairs. A build uses the checked-in pairs without running Node. Rebuild a review bundle after editing the drawings.

With an updated bundle, the following commands test the route, handoff, pause and release and write 15 native stills. Omit the final directory argument to skip Metal and the stills.

~~~sh
out="$PWD/Build/Stage10/Cart"
mkdir -p "$out"
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
  -parse-as-library -whole-module-optimization Mac/Shared/StreetPanel.swift \
  Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
  Mac/Tests/Stage06/ReviewTarget.swift Mac/Tests/Stage10/Cart*.swift -o "$out/Tests"
"$out/Tests" "$PWD/Build/Stillwick.app" "$out"
~~~

Each series uses an isolated seed 71 village with one street exposed at a time. Open the stills ending in `-6`, `-10`, `-11`, `-12` and `-13` in order. The test also samples all 1,800 ticks of each of three through routes with all panels active. These are simulation and offscreen playback checks. They do not measure a physical three-display Mac.

The source pages contain 9,633,792 and 37,977,984 uncompressed RGBA bytes respectively. The [existing loader](../../Mac/Scenes/MotionLibrary.swift) requests the carpenter page only on the street booked for the fitting. The figures exclude layer backing stores, copied stamps and decoder or GPU memory.
