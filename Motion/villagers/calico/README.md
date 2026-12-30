# The market calico

The calico watches the forge from the low wall. A splash brings the ears forward, followed by the eyes, shoulders and tail. When the cat washes, the raised wrist passes in front of the face while the shoulder stays behind the bib.

## Edit the drawings

- [motion.cjs](motion.cjs) sets clip times, breathing, gaze and gesture curves. [stride.cjs](stride.cjs) places joints and paws in half-point units.
- [paint.cjs](paint.cjs) holds the palette and borrows the apprentice’s canvas primitives. [coat.cjs](coat.cjs), [legs.cjs](legs.cjs) and [tail.cjs](tail.cjs) draw the body. [face.cjs](face.cjs) and [expression.cjs](expression.cjs) handle the head and eyes.
- [draw.cjs](draw.cjs) sets the drawing order. [atlas.cjs](atlas.cjs) packs shared poses once and records the sequence of cell indices for each action.

With the [Motion tools](../../README.md) installed, rebuild and check from the repository root.

```sh
node Motion/villagers/calico/atlas.cjs
node Motion/villagers/calico/check.cjs
```

Keep `Calico.png` and `Calico.json` together in ordinary Git. The check verifies that the packaged sheet matches the drawings, has clear margins around each pose and stays within 32 MiB of decoded RGBA pixels. It also checks clip timings, pose transitions and ground contact across consecutive strides.

## Playback

The 2× sheet uses row-major cells. The manifest gives logical sizes and the foot anchor relative to the upper left of each cell. Place that anchor at `x,y` in the market’s 1584 × 992 grid, with y increasing down the picture. Mirror around the anchor for leftward travel.

- `rest` holds a single seated drawing. `watch`, `groom` and `startle` return to that pose. `turn` ends seated in the opposite direction, so the next clip needs the opposite facing.
- `lie` leads into the repeating `nap`. Use `wake` to sit up.
- `rise` leads into `walk`. Advance 32 logical points for each one-second cycle of 24 drawings, then finish with `sit`. The paws stay planted when position and drawing use the same stride phase.
