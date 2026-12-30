# Neighbours at work and in company

Eight original residents share the same pavement mark. Each keeps a separate costume, face, gesture and tools. The artwork is drawn offline with the Canvas dependency already used by the apprentice and the smith. The native player reads only transparent PNG sheets and SpriteBook schedules.

## Edit and review

Run these commands at the repository root after installing the dependencies in `Motion`.

```sh
node Motion/neighbours/bake.cjs
node Motion/neighbours/check.cjs
node Motion/neighbours/social/bake.cjs
node Motion/neighbours/social/check.cjs
node Motion/neighbours/teaTime/bake.cjs
node Motion/neighbours/teaTime/check.cjs
node Motion/neighbours/proof.cjs --video
```

Pass one or more keys to regenerate a subset, for example `node Motion/neighbours/bake.cjs tea fisher`. Check the full cast after changing a shared source. The checker compares all 2,992 scheduled frames with fresh drawings, including repeated holds. It checks cell bounds, transparent clearance, supporting feet, planted heel and toe positions, the mirrored end of a turn, the common receiving palm and the rod grip. The [workplace checks](jobs/check.cjs) also cover ten separate equipment drawings, reach, foot contact and the joins between pages.

The review script writes `Build/Stage06/art/Neighbours.png`. The optional `--video` flag also uses FFmpeg to produce a silent, nine-second drawing review at 24 fps. The preview shows the residents at a common scale. The village applies relative height, perspective, occlusion and the single travelling parcel at playback.

## Source layers

- `cast.cjs` sets measurements, gait, colours and costume choices. `paint.cjs` extends the existing smith and apprentice drawing primitives.
- `pose.cjs` sets gesture timings and secondary motion. `legs.cjs` plants each shoe and bends the knee. `arms.cjs` locates both elbows from wrist targets and paints sleeves, cuffs and hands.
- `expression.cjs`, `head.cjs` and `headwear.cjs` share the apprentice's portrait registration. Hair, hats, lenses and facial details turn around that registration.
- `coat.cjs`, `trims.cjs`, `luggage.cjs` and `packs.cjs` separate the garment, embroidery, trailing scarves and equipment.
- `carriage.cjs` aligns grips with the drawing layers in `bakery.cjs`, `tea.cjs` and `street.cjs`. The baker offers a roll, the fruit seller lifts a pear, the postman presents a letter, the elder scatters crumbs, the child spins a pinwheel, the merchant reads a map and the tea keeper pours a cup.
- `fishing.cjs` sets the fisherman's backswing, release, watch and lift. `tackle.cjs` places both hands, the brass reel and the folded rod. He checks the reel at the counter and carries his creel on his back. The native scene adds the extended cane, line and float at the river.
- `draw.cjs` orders the layers. `bake.cjs` packs the books and shares held poses. `check.cjs` verifies the exports and `proof.cjs` makes the cast review.

## Native playback

The filenames are `Neighbour-KEY-road` and `Neighbour-KEY-shop`, each with a `.json` and a `.png`. Keys are `baker`, `fruit`, `post`, `fisher`, `elder`, `child`, `merchant` and `tea`. Zero-based cells run left to right from the top row. Each 112 × 216 logical cell has a 56 × 208 foot anchor measured from its top-left corner and 168 × 324 stored pixels. Multiply logical dimensions by the intended on-screen height divided by 200.

| Book | Clips | Drawings | PNG dimensions | Decoded RGBA |
| --- | --- | ---: | ---: | ---: |
| road | stand, walk, turn, greet, pass | 80 | 1680 × 2592 | 16.61 MiB |
| shop | stand, work, idle, greet, pass | 113 | 2184 × 2916 | 24.29 MiB |
| river (fisher only) | cast, watch, haul | 117 | 2184 × 2916 | 24.29 MiB |
| prepare, action or finish | one per page | 48 | 2112 × 1944 | 15.66 MiB |
| social | wave, talk, watch, offer | 120 | 2016 × 3240 | 24.92 MiB |
| salon (tea keeper and five guests) | sit, sip, listen, rise | 116 | 2016 × 3240 | 24.92 MiB |
| station | equipment before and after | 2 | 528 × 324 | 0.65 MiB |

Travel, work, fishing, social and seated pages load independently. Sizes describe a single decoded pixel buffer. They exclude driver, cache and process overhead.

- Unmirrored drawings face right. A 24-frame walking cycle travels 80 horizontal design units. Sample its phase from distance, including any ease at the ends. Phase zero uses double support.
- A 12-frame turn starts in stand and finishes with the mirrored stand drawing. Retain the original facing for the entire clip and reverse at the following cue.
- Work and idle each take 48 frames. Greeting and passing each take 24. Each starts and finishes in the same standing pose. The held glance reuses a cell.
- During a pass, a free palm reaches toward the other resident as the carried article settles into the other hand. Frames 10 through 13 hold the fingertips about 48 units ahead and 104 units above the sole. The renderer supplies a single parcel across both palms.

### In company

The [standing sequences](social/acting.cjs) animate eight residents at 24 fps. A wave takes 36 frames, conversation 48, watching 36 and passing a gift 24. The [hands](social/hands.cjs) meet the same contact point as a sale. Keep the bread in the native trade layer. The [checker](social/check.cjs) reconstructs 1,152 scheduled frames.

The [tea sequence](teaTime/motion.cjs) gives the host and each of five guests 36 frames to sit, 48 to sip, 36 to listen and 36 to rise. Standing up reuses the sitting motion in reverse. The [drape](teaTime/drape.cjs) and [furniture](teaTime/furniture.cjs) belong to the seated drawing. The shared [tea table](../../Mac/Scenes/TeaTableInk.swift) sits behind the hands on a separate layer. The [checker](teaTime/check.cjs) reconstructs 936 scheduled frames.

Use `bash Mac/review-social.sh` after a native build to see the gestures with their partners and props. The [playback checks](../../Mac/Tests/Memory.md) cover pauses and changing street geometry.

### At work

Each of the seven [routines](jobs/pages.cjs) lasts 144 frames at 24 fps. Each two-second page has its own `Neighbour-KEY-prepare`, `-action` or `-finish` pair of files. A work cell is 176 × 216 logical units or 264 × 324 stored pixels. The extra space is ahead of the hands. Keep the foot at (56, 208) even when the street mirrors the drawing.

| Choreography | Equipment and movement |
| --- | --- |
| [Baker](jobs/baker.cjs) | [Oven shutter, peel and tray](jobs/hearth.cjs) |
| [Fruit seller](jobs/fruit.cjs) | [Bending branch, pear and basket](jobs/orchard.cjs) |
| [Post carrier](jobs/post.cjs) | [Stamp press, letter and dispatch flag](jobs/postOffice.cjs) |
| [Merchant](jobs/merchant.cjs) | [Brass scales](jobs/balance.cjs) and [trading desk](jobs/tradingDesk.cjs) |
| [Tea keeper](jobs/tea.cjs) | [Pot, stream and steaming cup](jobs/tea-stand.cjs) |
| [Elder](jobs/elder.cjs) | [Sparrows, landing and take-off](jobs/sparrow.cjs) |
| [Child](jobs/child.cjs) | [Carp kite and string](jobs/carp.cjs) |

The first five also have a `-station` page. The equipment behind a standing resident must reproduce the combined drawings at frames 0 and 143 exactly. This lets the walker approach a stationary object, work with both hands in front of and behind it, then walk away leaving the result visible. To redraw only the tea sequence run `node Motion/neighbours/jobs/pages.cjs tea`. Rebuild the native bundles and run `bash Mac/review-jobs.sh` for the seven street close-ups.

### At the river

`Neighbour-fisher-river` has three 48-frame clips. The cast begins with the packed grip. He rocks back on frame 20, swings forward and follows the float with his gaze. The watch loop holds each drawing for two frames as he breathes and blinks. The haul shares the last cast pose, bends his knees, brings both hands up and ends on the original packed grip. [FishingTrip](../../Mac/Scenes/FishingTrip.swift) gives him extra time to land the catch.

Index `grips` by the same cell number used for the drawing. Each `{x,y,angle}` locates the lower hand relative to the foot anchor, with positive y **up** and the angle in radians above the rightward horizontal. The upper hand closes on the shaft 12.5 units ahead. The painted binding extends 17 units from the grip. Start the separate cane behind that binding at 14 units and extend it from its packed length of 52.
