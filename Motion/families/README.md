# Families and generations

Pip keeps his blue scarf as he grows into his bakery apron. The older baker puts away his toque, keeps the red scarf and wears reading glasses. A parent rocks a sleeping infant with both hands. The [native scene](../../Mac/Scenes/FamilyPage.swift) chooses an outfit for the occasion, scales it for age and perspective and adds the resident’s [coloured pin](../../Mac/Scenes/FamilyPin.swift).

## Edit and review

Run these commands from the repository root with the [Motion dependencies](../package.json) installed.

~~~sh
node Motion/families/bake.cjs
node Motion/families/check.cjs
node Motion/families/proof.cjs --video
~~~

Pass outfit keys after the bake command to redraw a subset, for example `node Motion/families/bake.cjs parent father`. A change to shared motion or drawing code needs a full bake. Run `node Motion/families/markers.cjs` after changing any of the older [neighbour gestures](../neighbours/README.md). The family bake also refreshes those markers.

The review writes `Wardrobe.png`, `Life.png`, `Crafts.png` and `Generations.png` under `Build/Stage08/art/`. The optional `--video` flag uses FFmpeg to add `Families.mp4`, a silent ten-second review at 24 fps. It shows the drawings on a simple backdrop. Check placement, perspective, depth, lighting, ribbons and exchanged objects in the native scene.

The [checker](check.cjs) compares 2,400 drawings with their freshly rendered sources and checks all 3,620 scheduled exposures. It covers transparent margins, foot contact, stride, joins at a stop, wrist and elbow travel, the turn, handoffs, expression changes, page size and attachment points. It also checks the collar positions against 52 existing neighbour books.

## Drawing layers

- [Wardrobe](wardrobe.cjs) chooses colours, faces, gait and proportions. The two age sequences use `child`, `youth`, `adult`, `grandad` and `girl`, `maiden`, `woman`, `elder`. The bakery has separate `successor` and `retired` drawings.
- [Acting](acting.cjs) uses the shared [leg motion](../neighbours/legs.cjs) and [social gestures](../neighbours/social/acting.cjs). [Draw](draw.cjs) orders the layers and [finery](finery.cjs) adds details including the flower crown and veil for `bride` and the buttonhole for `groom`.
- [Cradle](cradle.cjs) registers the infant and both wrists to one sling in `parent` and `father`. These outfits hold the infant during every action. Their `teach` motion rocks the sling and their `give` motion keeps the infant close.
- [Trades](trades.cjs) paints carried equipment. The six [demonstrations](lessons/index.cjs) share a reach and return. Each trade owns the tool and its motion.

| Outfit | Demonstration in the teach clip |
| --- | --- |
| [Florist](lessons/florist.cjs) | Slides a final yellow flower into the tied bouquet. |
| [Carpenter](lessons/carpenter.cjs) | Seats a wooden peg with two unequal mallet taps. |
| [Doctor](lessons/doctor.cjs) | Squeezes a drop into a vial and lifts the mixture for a closer look. |
| [Teacher](lessons/teacher.cjs) | Traces a line across an open book with a quill. |
| [Clockmaker](lessons/clockmaker.cjs) | Sets the hand of a brass pocket watch with a small tool. |
| [Musician](lessons/musician.cjs) | Raises a bamboo flute to the lips, closes the eyes and lifts a finger. The scene stays silent. |

## Playback

Each `Family-KEY.png` is a 12-column, 10-row sheet. Its [schedule](bake.cjs) lives in `Family-KEY.json`. A 112 × 216 logical cell has a foot anchor at (56, 208) and stores 168 × 324 pixels. Rows run from the upper left. One full 2016 × 3240 page occupies 24.92 MiB as uncompressed RGBA. The tools, infant and cloth are baked into the same page as the moving figure. The drawing code runs only during asset preparation.

| Clip | Exposures at 24 fps | Motion |
| --- | ---: | --- |
| stand | 1 | Shared rest drawing |
| walk | 24 | One 80-unit stride, with a planted heel or toe throughout |
| turn | 12 | Starts at rest and ends in the opposite facing |
| wave | 24 | Recognition, rising wrist and open palm |
| give | 24 | Four exposures of contact, from frame 10 through 13 |
| bow | 24 | Head leads, shoulders follow |
| mourn | 36 | Slow hand to the heart, with held drawings |
| teach | 36 | Explanation, demonstration or rocking the infant |

[Markers](markers.cjs) exports `neck` and `palm` as arrays of logical [x, y] pairs measured from the top left, with y increasing downwards. Index by the zero-based **cell ID**, including on a repeated drawing. The second half of a turn already faces the opposite direction within the artwork. Mirror the marker with the whole cell when changing the street direction. At exchange the wrist is 40 units ahead and 102 units above the foot. The palm centre is 44 units ahead and the fingers reach 48. The two infant carriers keep both hands on the sling.

`Neck.json` maps the basenames of the older neighbour pages to matching collar positions. Their original images and schedules stay unchanged. Seated marks include the slide back towards the chair.

## At the bakery after succession

The successor keeps his own face, blue scarf, sleeves and apron while the oven stays in place. Seven `Successor-baker-*` books replace the original `road`, `shop`, `prepare`, `action`, `finish`, `social` and `salon` drawings for his shifts. The empty `station` page remains shared. The [performance](successor/perform.cjs) uses the original baker’s hand positions and [oven mechanism](../neighbours/jobs/baker.cjs). The [drawing layers](successor/draw.cjs) apply Pip’s build and face through the work, the greeting and the visit to tea.

The [page generator](successor/pages.cjs) keeps the original cell dimensions, clip schedules and page boundaries. Each page carries its own collar positions. Road and social pages also include palm positions. The three wider work pages reserve space ahead of the hands for the oven, with the same foot anchor as the road.

A full bake or `node Motion/families/bake.cjs successor` refreshes the ceremony outfit and the seven bakery books together. The [bakery check](successor/check.cjs) covers 573 additional drawings, compares all seven schedules to their original counterparts and checks the joins, supporting feet, cup and collar registration. The review command adds `Bakery.png`.
