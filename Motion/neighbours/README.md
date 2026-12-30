# Stage 06 neighbours

Eight original residents share the same pavement mark. Each keeps a separate costume, face, gesture and tools. The artwork is drawn offline with the Canvas dependency already used by the apprentice and the smith. The native player reads only transparent PNG sheets and SpriteBook schedules.

## Edit and review

Run these commands at the repository root after installing the dependencies in `Motion`.

```sh
node Motion/neighbours/bake.cjs
node Motion/neighbours/check.cjs
node Motion/neighbours/proof.cjs --video
```

Pass one or more keys to regenerate a subset, for example `node Motion/neighbours/bake.cjs tea fisher`. Check the full cast after changing a shared source. The checker compares all 1,840 scheduled frames with fresh drawings, including repeated holds. It checks cell bounds, transparent clearance, supporting feet, planted heel and toe positions, the mirrored end of a turn and the common receiving palm.

The review script writes `Build/Stage06/art/Neighbours.png`. The optional `--video` flag also uses FFmpeg to produce a silent, nine-second drawing review at 24 fps. The preview shows the residents at a common scale. The village applies relative height, perspective, occlusion and the single travelling parcel at playback.

## Source layers

- `cast.cjs` sets measurements, gait, colours and costume choices. `paint.cjs` extends the existing smith and apprentice drawing primitives.
- `pose.cjs` sets gesture timings and secondary motion. `legs.cjs` plants each shoe and bends the knee. `arms.cjs` locates both elbows from wrist targets and paints sleeves, cuffs and hands.
- `expression.cjs`, `head.cjs` and `headwear.cjs` share the apprentice's portrait registration. Hair, hats, lenses and facial details turn around that registration.
- `coat.cjs`, `trims.cjs`, `luggage.cjs` and `packs.cjs` separate the garment, embroidery, trailing scarves and equipment.
- `carriage.cjs` aligns grips with the drawing layers in `bakery.cjs`, `tea.cjs` and `street.cjs`. The baker offers a roll, the fruit seller lifts a pear, the postman presents a letter, the fisherman lifts a catch, the elder scatters crumbs, the child spins a pinwheel, the merchant reads a map and the tea keeper pours a cup.
- `draw.cjs` orders the layers. `bake.cjs` packs the two books and shares held poses. `check.cjs` verifies the exports and `proof.cjs` makes the review.

## Native playback

The filenames are `Neighbour-KEY-road` and `Neighbour-KEY-shop`, each with a `.json` and a `.png`. Keys are `baker`, `fruit`, `post`, `fisher`, `elder`, `child`, `merchant` and `tea`. Zero-based cells run left to right from the top row. Each 112 × 216 logical cell has a 56 × 208 foot anchor measured from its top-left corner and 168 × 324 stored pixels. Multiply logical dimensions by the intended on-screen height divided by 200.

| Book | Clips | Drawings | PNG dimensions | Decoded RGBA |
| --- | --- | ---: | ---: | ---: |
| road | stand, walk, turn, greet, pass | 80 | 1680 × 2592 | 16.61 MiB |
| shop | stand, work, idle, greet, pass | 113 | 2184 × 2916 | 24.29 MiB |

The two pages allow independent loading for travel and work. Sizes describe a single decoded pixel buffer. They exclude driver, cache and process overhead.

- Unmirrored drawings face right. A 24-frame walking cycle travels 80 horizontal design units. Sample its phase from distance, including any ease at the ends. Phase zero uses double support.
- A 12-frame turn starts in stand and finishes with the mirrored stand drawing. Retain the original facing for the entire clip and reverse at the following cue.
- Work and idle each take 48 frames. Greeting and passing each take 24. Each starts and finishes in the same standing pose. The held glance reuses a cell.
- During a pass, a free palm reaches toward the other resident as the carried article settles into the other hand. Frames 10 through 13 hold the fingertips about 48 units ahead and 104 units above the sole. The renderer supplies a single parcel across both palms.
