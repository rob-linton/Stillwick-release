# Building and playing Stillwick

[Design guide](../DESIGN.md) · [macOS hosts](../PLANS/02-macos.md) · [Energy](../PLANS/03-idle-and-energy.md) · [Delivery tests](../PLANS/07-delivery.md)

## Keep changes local

- Keep scenery, people, props, moving parts, lighting and sound tracks separately editable. A new chimney should change its own artwork, effect and attachment point. The bridge and birds should need no repaint.
- Separate playback, power decisions, village state and on-device AI from each macOS host. Share what both hosts need. Keep files focused on one responsibility.
- Keep the README useful, split plans by topic and record research with the decisions it informs. Show the smallest useful stage, explain how to try it and distinguish what works from what remains untested.
- Use [Git LFS](../.gitattributes) for large masters. Export one movie per panel for playback. Retain the modular sources that produced it.

## Working decisions

| Stage | Approach |
| --- | --- |
| Artwork and motion | Assemble the [layered masters](../Backgrounds/Market/Masters.md) and effects offline. Downsample to 3168 × 1984 for Skygarden and 3440 × 1440 for either neighbouring street. The market and West loop for 45 seconds at 24 fps. East loops for 90 seconds at 25 fps to space out the tram and match the 50 Hz test display. These export settings can change. The playback copies stay in ordinary Git so the repository ZIP plays offline. |
| Native prototype | Use the same [street layout](../PLANS/02-macos.md) for the screensaver and optional desktop. Fill up to three displays, cropping each panel to its screen. Keep desktop clicks available to Finder. Dismiss the saver immediately and retain a still fallback. Treat the two hosts as separate test cases. |
| Desktop motion | By default, wait for 60 seconds of inactivity with Finder in front. With **Animate While I Work** selected, play immediately on each visible street through typing and app switches. Pause covered streets independently. Both modes respect [power and recovery limits](../PLANS/03-idle-and-energy.md). |
| First resident | Both native hosts place [the bakery apprentice](../Motion/residents/README.md) over the market. Core Animation plays the drawings and route independently of the movie. Preserve at least the detail, natural motion and expressions of the 60 fps apprentice when improving [memory and playback](../Mac/Tests/Playback.md). Keep this original walk available as an isolated animation reference. |
| Stage 13 | Use the existing appointment and settlement for [construction](../Mac/Village/Places.md). Keep illustration changes local. Show the latest [local AI decision](../Mac/App/Journal.md#local-ai) and the worker’s recent activity using the existing timings. Offer independent leaf menu controls for the scroll, banners and meter. Show a single meter beneath the welcome scroll. Keep two [journal banners](../Mac/Saver/Feed.md) beneath it with the same width and even gaps. Show applied model choices and measured changes to the village on the existing callbacks. Move the previous entry down once when the next one arrives. Keep one shared soundtrack. Suspend the journal listener when hidden. Release the full saver’s entry and timing on dismissal and keep the desktop clear. |
| Stage 12 | Run at most one [morning comparison](../Mac/Village/MorningPost.md) per watched date. Reuse the family appointment, clock, serial worker and stereo tap. Place [a single dispatch](../Mac/Scenes/Postal.md) across the visible streets. Check interruption, screen changes and memory release in the [playback trials](../Mac/Tests/MorningPost.md). |
| Stage 11 | Keep the three [social windows](../Mac/Village/Stories.md) on the shared worker. Book a single family scene and load new clothes only for its two principals. Hold one drawing per visible actor at rest. Check [a real transfer](../Mac/Tests/Stories.md) on the same two players across pause and resume. |
| Stage 10 | Book a single [wagon](../Mac/Scenes/CartStage.swift) and one additional [working resident](../Mac/Scenes/ProductionStage.swift) across the visible streets. Drive props with finite Core Animation segments. Keep the lunch decision on the existing worker. Keep repairs in the owner’s transaction and [check rest during a repair](../Mac/Tests/Economy.md). |
| Stage 09 | Hold one current [seasonal painting](../Mac/Scenes/SeasonStage.swift) per street. Use the existing compositor for moving details and the market movie for all audio. Open the journal on demand through the owner's storage queue. Keep the existing rest, battery and display policy. |
| Stage 08 | Keep the [family register](../Mac/Village/FamilyRegister.swift) in the companion. Publish the living cast and recent events with the same saved tick. Load only the drawings needed by the current streets. Both calendar speeds share the existing clock. |
| Stage 07 | Let only the owner propose a [tea guest](../Mac/Village/Memory.md) during eligible viewing. Reuse the existing clock and confirmation. Rules cover a missing decision. Keep the new drawings in the same visible page budget. Check [active and resting costs](../Mac/Tests/Memory.md). |
| Stage 06 | Use the shared clock for [work and trade](../Mac/Village/README.md), daylight and sound. Load only the drawings needed by visible streets and the next short stretch of motion. Release the large sheets on pause. Verify the [local results](../Mac/Tests/Neighbourhood.md) separately from the baseline Air trial. |
| Stage 05 | Use the [village engine](../Mac/Village/README.md) to book visible streets. Share one clock and save with the menu app open. The standalone full saver can play an unsaved demonstration. Release the drawing sheets on the last pause. The [installed host trial](../Mac/Tests/Playback.md) covers one M3 Pro setup. Verify each target configuration before claiming support. |
| Living village | Keep one calendar, household history and sound mix across views. Use cached gestures for natural stops. Stop recurring drawing, inference and audio at rest. |

Only the Skygarden market carries stereo sound. Start silent and let people enable sound separately for the desktop and full saver. Keep System Settings previews still and silent.

Start hardware testing with one animated display on a fanless 8 GB M1 MacBook Air. Measure two and three animated displays separately. Also test a Mac mini with displays connected and removed. Check battery, heat, display sleep and foreground work. A pre-rendered movie still needs decoding and display. Record measurements before claiming energy or hardware support.

**Review.** Can you replace one effect without editing the playback hosts? Does the desktop settle on input by default? With **Animate While I Work** on, can you cover one street and still see the other moving?
