# The blacksmith

The smith works on the market's 1584 × 992 drawing grid. The atlas pivots at his boots. A tray reaches him on the 24th frame offset of the receive clip, one second after the action begins. The idle anvil remains visible while he goes out through the passage behind the forge.

- Edit [poses](pose.cjs), [arms](arms.cjs), [tools](tools.cjs), [clothes](coat.cjs) and [face](smith-face.cjs) separately.
- Edit the [passage](passage.cjs), [travelling figure](traveller.cjs) and [stride](stride.cjs) independently of the [street geometry](../../../Mac/Routes/SmithWalk.swift). A full stride travels 80 drawing units in one second at a standing height of 205.
- Adjust decisions and the stool handoff in [Workshop](../../../Mac/Village/Workshop.swift) and [Scheduler](../../../Mac/Village/Scheduler.swift). Keep the frame carrying the tray aligned with the inventory transfer.

From the repository root run `node Motion/villagers/smith/bake.cjs` to regenerate the PNG and JSON together. Run `node Motion/villagers/smith/check.cjs` to compare the drawings, boot contacts, clipping and transfer coordinates. The atlas has 208 distinct cells for 279 frames and occupies about 117 MiB as RGBA. The [review command](../../../Mac/Village/README.md) samples the same clips as native playback.
