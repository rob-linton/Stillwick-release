# The first delivery

Stage 05 uses sections of this reference walk in the [village scheduler](../../Mac/Village/README.md). The timings below describe the original Stage 04 animation and the isolated `--resident` test. In live playback the smith now takes the tray and outings can extend either side of the market.

The bakery apprentice carries rolls to the forge, leaves them on a stool and takes the empty basket to the bridge. One trip takes 4,442 frames at 60 fps, about 74 seconds. The mill and river continue on the 45-second, 24 fps market loop.

This Stage 04 build sets the minimum animation quality for future memory work. Watch the full basket settle against her hip, the tray lift out at the forge, the lighter return stride and the glance down to the river. The market and resident clocks run independently, so a fish can surface at different moments in successive trips.

From a fresh start, watch the short steps on the forge tread at 12 seconds, the turn along the river at 21 seconds, the two sides of the bridge lookout at 38 and 45 seconds, the uninterrupted bend at the junction at 58 seconds and the step around the bakery post at 69 seconds. Each change of heading happens along a walking path. Stops hold the last stance while she delivers, looks or listens.

## Edit one part

| Change | Source |
| --- | --- |
| Stature and build | [proportions.cjs](apprentice/proportions.cjs) sets hip and collar height, shoulder width, coat width and arm length. The shoulder, knee and handoff calculations use those dimensions. Footprints and shop heights remain fixed |
| Head, expressions, fringe and ribbon | [head.cjs](apprentice/head.cjs), [portrait.cjs](apprentice/portrait.cjs) and [hair.cjs](apprentice/hair.cjs) |
| Hair colour | [hair-colour.cjs](apprentice/hair-colour.cjs) shares the jet-black palette and sky reflections across the crown, fringe and ponytail |
| Long hair | [tie.cjs](apprentice/tie.cjs) locates the ribbon on the turning head. [hair-motion.cjs](hair-motion.cjs) calculates the trailing locks. [ponytail.cjs](apprentice/ponytail.cjs) paints them and [hair-layer.cjs](hair-layer.cjs) lets the scarf and shoulders pass in front |
| Facial angles | [profile.cjs](apprentice/profile.cjs) places the eyes, nose, lips and jaw between the guide views. [drawings.cjs](drawings.cjs) samples the moving head to the nearest quarter degree |
| Light and shadow | [lighting.cjs](apprentice/lighting.cjs) moves the sleeves and stockings through half-light as they change sides |
| Weight and posture | [draw.cjs](apprentice/draw.cjs) locates the hip and chin. [upper.cjs](apprentice/upper.cjs) turns the shoulders |
| Coat, scarf, bag and grip | [costume.cjs](apprentice/costume.cjs), [arms.cjs](apprentice/arms.cjs) and [basket.cjs](apprentice/basket.cjs) |
| Step timing | [timing.cjs](timing.cjs) gives each step a duration in frames. The pace varies with the load, grade and destination |
| Footprints and slopes | [market.cjs](market.cjs) sets one centre point per step, apparent height and optional headings on the 1584 × 992 route grid |
| Body movement | [path.cjs](path.cjs) interpolates the hips and direction of travel between footfalls |
| Heel lift, contact and turns | [footfalls.cjs](footfalls.cjs) keeps a supporting shoe fixed on the paving as the other swings forward |
| Leg drawings | [stride.cjs](apprentice/stride.cjs) places each foot, [shoe.cjs](apprentice/shoe.cjs) turns the toe around the heel and [leg-poses.cjs](leg-poses.cjs) reuses similar bends of the knee |
| Stops and return | [delivery.cjs](delivery.cjs) joins four walks at shared stances, then places the loop seam in mid-stride |
| Glances, nods and breathing | [acting.cjs](acting.cjs) leads turns with the eyes and head and times small gestures at each stop |
| Handoff | [handoff.cjs](apprentice/handoff.cjs) guides the free hand between the basket and the stool. The tray uses the same drawing in her hand and on the stool |
| Bakery steps and railings | [stone.cjs](stone.cjs) draws the treads. [occlusion.cjs](occlusion.cjs) places the bridge railing in front only during the crossing |
| Rolls on the stool | [bread.cjs](bread.cjs) draws them and [atlas.cjs](atlas.cjs) sets their placement and timing |
| Playback drawings and standing poses | [drawings.cjs](drawings.cjs) selects poses. [atlas.cjs](atlas.cjs) packs four sheets and records each attachment point |

## Rebuild or review

Run these from the repository root with the [Motion tools](../README.md) installed. FFmpeg is needed for the optional review movie. Choose a fresh output path.

```sh
node Motion/residents/bake.cjs
npm --prefix Motion test
bash Mac/build.sh
bash Mac/test.sh
bash Mac/test-live.sh --resident
node Motion/residents/preview.cjs Build/First-Delivery.mp4
```

Keep the generated `Apprentice.png`, `Head.png`, `Hair.png`, `Steps.png`, `StepsStone.png`, `MarketMask.png`, `BridgeMask.png`, `Loaves.png` and `Delivery.json` with the sources in ordinary Git. Both Mac bundles copy those files directly. The offline review movie draws the same sprites at 3168 × 1984, twice the route grid in each direction, and includes the existing market sound. The native hosts continue to place the sprites independently of the movie.

The exporter checks process memory between drawings and stops at a sample of 4 GiB or more. This covers native canvas allocations as well as the JavaScript heap. A single allocation can exceed that threshold before the next check. When cutting a mask from a sheet, copy only the required cell into a reusable canvas.

## Native playback

The [session](../../Mac/Playback/VillageSession.swift) loads the artwork off the main thread for all active views. The [layer](../../Mac/Resident/ResidentLayer.swift) follows the market's proportional crop. [Core Animation](../../Mac/Resident/DeliveryAnimation.swift) moves the figure and changes the drawing with a 60 fps preference. Actual display cadence depends on the host. The resident adds no timer, movie player or sound source.

The head, hair, torso and both legs share a timeline. Head pitch interpolates independently of the mirrored drawing. During a turn each leg follows the same physical foot while its drawing order changes. The [footwork test](../test/footwork.cjs) checks contact on every frame, including the loop seam. The [performance test](../test/performance.cjs) checks the heel roll, head motion, varied timing and tray placement.

The exporter simulates two laps of the trip and records the second so the hair is already moving on the first frame. It draws the hair in screen space and packs each drawing along its length. Only the standing drawings mirror with the coat. Both hosts use the same precomputed motion and do no spring calculations during playback. The [hair test](../test/hair.cjs) checks the attachment at the ribbon, movement across the seam, follow-through, the breeze and coverage on both sides of a turn.

The [turn test](../test/turns.cjs) compares the two approaches to front and back views, checks head angles and gaze against the route, and measures changes in light on each limb. It also checks spacing between the shoes on the towpath and bridge at a common scale.

The optional `--resident` check runs a fresh offscreen AppKit process on a Mac with a graphical session. It loads the built artwork, measures setup time and memory, then checks Core Animation presentation layers throughout the loop. It excludes video players and WindowServer. See the [measurement notes](../../Mac/Tests/Playback.md) before comparing variants.

On pause, remove all animations and copy the standing drawings out of their atlases. Dismissal releases the layers. The app saves the shared [village state](../../Mac/Village/VillageState.swift). The old [walk clock](../../Mac/Resident/WalkClock.swift) is retained for isolated reference tests.
