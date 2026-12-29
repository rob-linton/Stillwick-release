# Building and playing Stillwick

[Design guide](../DESIGN.md) · [macOS hosts](../PLANS/02-macos.md) · [Energy](../PLANS/03-idle-and-energy.md) · [Delivery tests](../PLANS/07-delivery.md)

## Keep changes local

- Keep scenery, people, props, moving parts, lighting and sound tracks separately editable. A new chimney should change its own artwork, effect and attachment point. The bridge and birds should need no repaint.
- Separate playback, power decisions, village state and on-device AI from each macOS host. Share what both hosts need. Keep files focused on one responsibility.
- Keep the README useful, split plans by topic and record research with the decisions it informs. Show the smallest useful stage, explain how to try it and distinguish what works from what remains untested.
- Use [Git LFS](../.gitattributes) for large masters. A single exported movie is convenient for playback. Retain the modular sources that produced it.

## Working decisions

| Stage | Approach |
| --- | --- |
| Artwork and motion | Assemble the editable painting and effects offline. The current Skygarden MP4 loops for 45 seconds at 24 fps. These export settings can change. The small preview stays in ordinary Git so the repository ZIP plays offline. |
| Native prototype | Start the screensaver and optional desktop with that same MP4. Keep desktop clicks available to Finder. Pause on work, dismiss the saver immediately and retain a still fallback. Start silent. Treat the two hosts as separate test cases. |
| Living village | Keep one calendar, household history and sound mix across views. Use cached gestures for natural stops. Stop recurring drawing, inference and audio at rest. |

Start hardware testing with one animated display on a fanless 8 GB M1 MacBook Air. Also test a Mac mini with displays connected and removed. Check battery, heat, display sleep and foreground work. A pre-rendered movie still needs decoding and display. Record measurements before claiming energy or hardware support.

**Review.** Can you replace one effect without editing the playback hosts? Can you return to work without lingering sound or continuous drawing? Verify both behaviours independently.
