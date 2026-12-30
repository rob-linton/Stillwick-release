# Stage 06 neighbourhood checks

30 December 2026 · native components at `83150bf`, review at `87b6d1d` · macOS 27.3.1 (26C91) · Apple Swift 6.2 · M3 Pro, 36 GiB on AC.

The installed pair and real ledger stayed on [Stage 05](Playback.md). These checks used separate local builds, offscreen AppKit windows, private channels and disposable saves. The built-in screen supplied a 1728 × 1117 point market view and the external screen a 3440 × 1440 East view. The West view in the three-street run was simulated. No test changed the system's selected saver, idle delay or speaker volume.

## Reproduction

From an isolated checkout with the bundled media, run `bash Mac/build.sh`, `bash Mac/test.sh` and `cd Motion && npm test` with the Motion dependencies installed. The [native review](../review-neighbourhood.sh) also needs FFmpeg. Run it from the repository root with `bash Mac/review-neighbourhood.sh`.

| Check | Result |
| --- | --- |
| Build and media | Ad hoc signatures verified for both components. Matching films, posters, artwork, compact motion pages and packed resting cells. About 648 MiB for the app and 649 MiB for the saver on disk. |
| Saved work | Replayed 24 admitted hours with 144 reopens and 2,843 bread transfers. The neighbourhood tests covered 14 days of sliced and direct simulation, a missed delivery, repair and food shortages, familiar greetings, corruption and 24 interruptions at transfers. |
| Migration | A separate probe used the actual Stage 05 engine from `94781a7` to write 48 temporary databases across seven display layouts. Each opened at its original tick, advanced one more village day and reopened successfully. Stage 06 writes version 2. Back up the old save before switching if a downgrade is likely. |
| Scheduling | With seed 71, 21 layout-days and 301 paired visits across seven nonempty display sets. Verified unique residents, no page requests on an empty display set, continuous foot positions at cue boundaries and shared sites for both participants. |
| Drawing quality | The source suite verified 1,840 scheduled frames for eight neighbours, walking support, turns, clipping margins, contact and saved pixels. The native suite compared the packed cells against original rows. The original hair, route, tram, river and stereo tests also passed. |
| Lighting | Sampling all three streets at ten-minute village intervals used 744,832 bytes of unique light stamps on West, 899,840 in the market and 766,464 on East. Excludes the compositor, render targets and caches. No active light layers at noon. A resumed night pose matched the original. |
| Metal | `bash Mac/test-live.sh --motion-pixels` compared compact and full drawings. The smith and calico matched exactly. In 171 apprentice samples the largest channel difference was 3 of 255. Hidden controls showed that missing artwork would be detected. |
| Three streets | `--streets` completed six admissions and a mid-journey restart through tick 9,546. Eight rolls reached the forge. The market and West were each withdrawn and restored. The travelling pair occupied both wings in 57 of 562 samples. Peak sampled process RSS was 534.9 MiB. |
| Review | The edit has 1,350 frames at 30 fps with stereo audio. FFmpeg decoded all 45 seconds. It shows the real layers over the movies, with cuts between hours. Preview positions use a fixed clock. It cannot measure live frame delivery. |

## Fishing follow-up

After the original checks above, the fishing build ran separately from the installed Stage 06 pair. Reproduce the [river preview](../review-neighbourhood.sh) with `bash Mac/review-neighbourhood.sh --fishing`. The 14-second East close-up contains 420 native compositor frames and the market stereo track. FFmpeg decoded the whole file. Stills cover all three paintings.

The artwork check now covers 1,984 frames including the 144 fishing frames. The river page has 117 unique drawings. The full pose pack has 2,843 cells and uses 83,706,460 bytes including the index. The peak sampled selection of neighbour pages stayed at 146,095,488 decoded bytes. [Booking tests](Stage06/NeighbourFishing.swift) cover all seven layouts, empty early casts, broken tackle, repair and reopening either side of a catch. [Line tests](Stage06/NeighbourTackle.swift) sample the water positions and check continuity at gesture boundaries. [Pause tests](Stage06/NeighbourProjection.swift) inspect both the actor and the tackle layers.

On the same M3 Pro, `bash Mac/test-live.sh --village` ran the two display sizes in muted offscreen windows for 70.3 seconds. The Core Animation presentations showed 28 distinct float positions and six catch heights. The process used a median 293.3 MiB physical footprint after warm-up, peaked at 396.8 MiB and averaged 4.79% of one core after warm-up. During a 4.25-second hold the clocks stayed fixed, with 0.0028 CPU seconds, 14 interrupt wakeups and zero package idle wakeups. Physical footprint at the end of the hold was 93.3 MiB.

These are whole-process observations during a local development run, including the sampler. Other tests were running concurrently. The figures cannot isolate the cost of fishing, measure GPU or system power, or establish Air performance. The installed screensaver host and speaker output were outside this follow-up.

## Work and play follow-up

The [seven new routines](../../Motion/neighbours/README.md#at-work) use 1,008 animation frames and ten equipment drawings. The source suite now compares 2,992 scheduled frames. It checks the separate equipment and standing figure against both ends of the combined drawings pixel by pixel. The native build packed 3,861 resting cells in 143,295,247 bytes per bundle including the index.

[Job tests](Stage06/NeighbourJobs.swift) found all seven routines in each of the seven nonempty display layouts over a simulated week with seed 71. They check a missed bake, geometry at both screen sizes, approach and departure past the equipment, all 144 frames of each routine, 90-tick loading boundaries, invisible streets and save restoration. [Layer tests](Stage06/NeighbourProjection.swift) check the equipment fade, in-progress keyframes and held cells. At half-second samples the largest requested set of neighbour pages totalled 137,728,512 decoded bytes. This excludes the rest of the scene and any copies held by the compositor.

Run `bash Mac/review-jobs.sh` after building. An optional first argument selects another app bundle. With that path supplied, a second argument of 0 selects the market, 1 adds East, 2 adds West and 3 adds both. The [shot list](Stage06/ReviewJobs.swift) uses each resident's first solo booking. Each close-up includes the last part of the approach, six seconds of work or play and the start of the walk back. The preview uses native layers over the street films and the existing stereo market track at each cut's clock position, with gain sampled at the midpoint. Playback in this edit advances at a fixed rate.

FFmpeg decoded the full 84-second preview, 2,520 frames at 30 fps with stereo AAC. The initial approach review showed the post carrier's boots crossing the desk feet and the fruit seller's crossing the planter. The revised walk curves in front of the equipment. Both directions now have a clearance check.

On the same plugged-in M3 Pro, `bash Mac/test-live.sh --village` sampled the two display sizes in muted offscreen windows for 70.1 seconds. The presentation layers showed all eight neighbours moving, including distinct work drawings for the post carrier, fruit seller and baker during the sampled hours. The float moved through 27 positions and the catch through six heights. The process used a median 270.3 MiB physical footprint after warm-up across 252 samples and peaked at 389.9 MiB. CPU averaged 5.19% of one core after warm-up. A 4.25-second hold kept the clocks fixed with 0.0036 CPU seconds, 14 interrupt wakeups and zero package idle wakeups. Footprint fell to 94.7 MiB at rest and 75.8 MiB after detachment.

The [harvest check](LiveWork.swift) runs with `bash Mac/test-live.sh --work`. It stopped the fruit seller at tick 807 with a single 264 × 324 drawing. Over 8.53 seconds both movies and the calendar held still, using 0.0075 CPU seconds, 17 interrupt wakeups and zero package idle wakeups. Footprint at the end of the hold was 88.9 MiB. Both original movie queues resumed. At tick 1,080 the planter stood separately again, fruit stock had advanced from three to four and the village matched an uninterrupted replay.

These observations include the sampler. Other build and review tasks ran concurrently during the village run. The active median still exceeds the [provisional 250 MiB Air target](../../PLANS/03-idle-and-energy.md). The measurements cannot establish battery cost, GPU power or performance on an Air. The installed fishing build, speaker output and saved village were left alone.

### Installed work routines

On 30 December 2026 the updated companion and saver resumed the backed-up village at tick 55,495. The initial scene matched the complete saved state. The system host started Skygarden at 1728 × 1117 and East at 3440 × 1440, 29 ms apart, with the market as the single audible view. System output included the birds and street ambience. Both Core Media queues reported displayed frames. The sampled statistics included one dropped frame. After about 43 seconds macOS dismissed the saver normally and the same village saved tick 58,051. This checks one two-display launch on the MacBook Pro. It does not cover all seven routines in the system host.

## Cost of two active streets

Run `bash Mac/test-live.sh --village` on an unlocked, powered Mac. The sampler observed the actual Core Animation presentations. All eight neighbours changed drawings during the first 70.9 seconds. Both screens showed movement and morning light. The flour and letter changed hands. The apprentice used both streets, the smith visited East, and the calico used 150 sampled cells.

| Process measurement | Observation |
| --- | ---: |
| Physical footprint before playback | 19.0 MiB |
| Median footprint after warm-up, 252 samples | 296.3 MiB |
| Peak sampled resident memory | 427.7 MiB |
| Peak physical footprint through pause | 416.3 MiB |
| CPU after warm-up, fraction of one core | 10.59% |
| Physical footprint after the brief hold | 96.9 MiB |
| Physical footprint after detachment | 78.5 MiB |

The short hold measured 4.26 seconds at tick 4,244, 0.0075 CPU seconds, 13 interrupt wakeups and zero package idle wakeups. No movie or calendar advanced. The trace includes the test sampler. It excludes WindowServer, separate media services and GPU power. The median exceeds the [provisional 250 MiB Air budget](../../PLANS/03-idle-and-energy.md). It does not qualify the Air, Mac mini or any battery configuration.

### Pausing without losing detail

A first `--pauses` trial copied cells from decoded neighbour PNGs. Across ten starts, median synchronous pause was 89.7 ms and the worst was 130.6 ms. The [final packer](../Tools/PackPoses.swift) includes the eight neighbours in the existing memory-mapped resource. Its 2,726 cells and index need 79,541,158 bytes per bundle, up from 19,814,434. On a second ten-start run the median was 18.5 ms and the worst was 58.9 ms. Readiness took 0.52–0.57 seconds. These are local runs at different times. No change to the source drawing resolution or cadence was required.

Sampling the requested neighbour pages every half second over one three-street village day gave a high of 146,095,488 decoded bytes. That counts only the additional artwork selected at those instants. It excludes in-flight decodes, masks, the original cast and framework storage.

## Admission, interruption and handoff

- The built saver passed 100 paired starts, thumbnail checks, mock screen swaps, late callbacks and dismissals in a separate AppKit process. Peak sampled RSS was 551.0 MiB while active and 128.7 MiB after detachment. The 100 completed launches took 191.9 seconds.
- The early cycle check grouped a missing player, a stalled video and a moving thumbnail together. Two runs stopped during input. The saver log showed input-triggered dismissals in both. The [revised harness](LiveCycles.swift) checks actual playing status, reports each failure separately and tears down interrupted attempts. It repeated 21 attempts interrupted by input in the completed run. The production input guard is unchanged.
- The lighting and neighbourhood use the existing village alarm. The original 60 Hz apprentice route and movie frame rates are unchanged. The individual movement sheets are finite. Rest removes animation keys, releases large drawing pages and keeps small masks for the visible neighbours.
- The first lost-reply test occasionally expired before it could send the repeat it was meant to test. With separate diagnostics, one failure showed three confirmations, no repeat requests and abandonment at 475 ms. The owner was at the checkpoint and the player was empty. The next simulated host callback was scheduled at 500 ms. The test now requests the second confirmation during audio startup so playback has time to ask for a repeat. No reader or writer deadlines changed.
- Three successive `--continuity` trials passed after the test fix. One withheld reply recovered with the original queues. When both copies were withheld the checkpoint stayed at ticks 691, 695 and 694 respectively. Abandonment followed at 1,382, 1,419 and 1,382 ms. The local projection had already shown a pickup at expiry. The writer still had the tray on the stool. On reopening, each ledger recorded exactly one pickup. A late reply made no new audio callbacks in two seconds.
- `--audio-flow` measured nonzero decoded stereo samples across 256 ms before a pause, after resume and after natural rollover, with zero test volume. During two seconds of hold there were no tap callbacks. The stereo preview uses the market recording at each cut's clock position. No audible speaker, headphone or output-route trial was performed.
- The new `--trade` case interrupts the merchant at the bakery. A diagnostic run held the sack at tick 879 for 63.99 seconds. Both movies and the calendar stayed still. The process used 0.0107 CPU seconds over the hold, with no package idle wakeups. The same two queues resumed to tick 998 with one flour purchase and three sacks in stock. The optimized run paused at tick 888 for 64.00 seconds, used 0.0087 CPU seconds, recorded 20 interrupt wakeups and zero package idle wakeups, and ended the hold at 94.4 MiB of physical footprint. It also resumed through tick 998 with one delivery and the same two queues. See [the live check](LiveTrade.swift).

## Limits

These measurements cover a development build on one plugged-in Mac. The three-street run used simulated surfaces and the repeated saver launches used the bundle in a private host. The Stage 06 pair still needs a system-host installation trial, physical third-screen coverage, listening tests and the [full reference-hardware and energy matrix](../../PLANS/07-delivery.md). A whole-day replay checks state consistency. It cannot establish battery impact or frame cadence.
