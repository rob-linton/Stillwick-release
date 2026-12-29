# The first delivery

The bakery apprentice carries rolls to the forge, leaves them on a stool and takes the empty basket to the bridge. The 70.25-second walk has its own timing. The mill and the river continue on the 45-second market loop.

## Edit one part

| Change | Source |
| --- | --- |
| Face, hair, scarf, clothes, basket, arms and gait | [Apprentice drawings](apprentice), assembled by [draw.cjs](apprentice/draw.cjs) |
| Pavement, river and bridge waypoints | [market.cjs](market.cjs) stores foot position and apparent height in the 1584 × 992 painting |
| Perspective and stride length | [path.cjs](path.cjs) measures distance in local body heights |
| Stops, glances, handoff and return | [delivery.cjs](delivery.cjs) |
| Counter, posts and bridge railings in front of the apprentice | [occlusion.cjs](occlusion.cjs) |
| Rolls on the stool | [bread.cjs](bread.cjs) draws them and [atlas.cjs](atlas.cjs) sets their placement and timing |
| Playback drawings and standing poses | [atlas.cjs](atlas.cjs) reuses identical poses and keeps travel separate |

## Rebuild or review

Run these from the repository root with the [Motion tools](../README.md) installed. FFmpeg is needed for the optional review movie. Choose a fresh output path.

```sh
node Motion/residents/bake.cjs
npm --prefix Motion test
bash Mac/build.sh
bash Mac/test.sh
node Motion/residents/preview.cjs Build/First-Delivery.mp4
```

Keep the generated `Apprentice.png`, `MarketMask.png`, `Loaves.png` and `Delivery.json` with the sources in ordinary Git. Both Mac bundles copy those four files directly. The review movie combines the same drawings with the existing market sound for inspection. It is outside the playback path.

## Native playback

The [presenter](../../Mac/Resident/ResidentPresenter.swift) loads artwork off the main thread when the market begins playing. The [layer](../../Mac/Resident/ResidentLayer.swift) follows the market's proportional crop. [Core Animation](../../Mac/Resident/DeliveryAnimation.swift) moves the figure and changes the drawing with a 24 fps preference. The resident adds no timer, movie player or sound source.

On pause, remove both animations, show the standing pose and save the [walk position](../../Mac/Resident/WalkClock.swift) once. Dismissal releases the layers. The desktop and full saver keep separate progress. A shared village clock and persistent ownership of goods remain [future work](../../PLANS/02-macos.md).
