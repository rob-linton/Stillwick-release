# Local playback checks

See [Stage 06 neighbourhood checks](Neighbourhood.md) for the ten-person cast, trading, lighting, migration and updated resource measurements. The installed tests below describe earlier builds.

29 December 2026 · working tree based on `e72ad5d` · macOS 15.6.1 (24G90) · Xcode 26.0.1 · Swift 6.2.

M3 Pro with 36 GiB, AC power, Low Power Mode and Reduce Motion off. AppKit reported a built-in primary display at 1728 × 1117 points and a 3440 × 1440 external display to its right. The two screens were extended. These observations describe this setup only.

## Build and playback

| Check | Observation |
| --- | --- |
| `bash Mac/build.sh` and `bash Mac/test.sh` | Both ad hoc signatures passed. Both bundles carried identical copies of the six media files. Policy, display layout, AVFoundation track metadata and saver loading tests passed. |
| `cd Motion && npm test` | Motion, loop closure, original mixed audio duration and peak checks passed. FFmpeg separately decoded all three complete movies without errors. |
| Desktop app | The first app build placed the window at level −2147483622, between wallpaper and Finder icons. After the change the live desktop harness advanced separate Skygarden and East players on the two displays. Both respected the display sleep setting. The click-through flags and window bounds passed. Disabling the overlay closed both windows and released both queues. |
| `bash Mac/test-live.sh --queues` | All three offscreen players advanced concurrently. Only the market accepted sound. Test volume was zero. Pause, mute and cleanup passed. |
| AppKit saver harness | The updated saver played on the primary display. The settings preview had no player. A late callback and detachment after restart left no active queue. |
| Two simulated remote views | A fresh process loaded the installed bundle. Both test windows reported the primary display and simulated visibility. East started first at 3440 × 1440, then Skygarden at 1728 × 1117. Both player layers matched their view bounds. With a process-local sound opt-in the playback positions reached 6.93 s and 6.81 s respectively. East was muted and the market was audible. A system output sample contained birds and running water. Stopping both views emptied the queues. |
| Three displays | Tested horizontal ordering with the primary at either end and in the middle. A third physical display was unavailable. |

## Installed system host

Apple's full-screen host ran the first build. In one Core Media sample it decoded 149 frames with zero reported drops. The play queue emptied about 0.45 seconds after the system's dismissal notification. This is one observation, not a shutdown percentile or an energy measurement.

After the replacement, System Settings showed the new thumbnail and sound option. Checking the option, saving and reopening it showed the checkmark persisted. The next system run retained the earlier executable in memory and opened only Skygarden. The installed bundle on disk matched the new build.

### Full-screen retest at 15:29 AEDT

The old full-screen helper still mapped the previous executable four hours later. For this development test, the idle helper was restarted separately from Stillwick while the screen saver was off. The Mac stayed logged in. The Settings preview process continued running. No restart code was added to the app or saver.

Apple's ScreenSaverEngine launched a new helper using the installed executable. Its playback log reported East at 3440 × 1440 with sound off and Skygarden at 1728 × 1117 with sound on. Both movie files were open together. Core Media reported two players running at normal speed. The Mac's system output contained birds, flowing water and bells. This run used the saved sound preference.

Core Media's periodic samples through 36 seconds showed zero dropped frames on either player. Playback stopped after about 40 seconds, before the 45-second loop boundary. At 15:30:26.609 the system logged dismissal. The East queue was already empty, and the last reported empty Skygarden queue followed at 15:30:26.771. Neither movie remained open. This timing measures the log events in one run, not input latency or the last GPU submission.

### River, koi and ultrawide update

Both side movies and their posters now measure 3440 × 1440. Their underlying 1942 × 809 paintings were enlarged once at export. Skygarden remains 1584 × 992. FFmpeg decoded all 1,080 frames of each movie. Before AAC encoding, the stereo mix matched the earlier PCM samples outside the three fish landings. The motion tests check the river across the loop seam and the visible jumps and spray in the market.

The first full-screen retest at 15:43 exposed a gap in the earlier checks. Both video decoders advanced with zero decoder drops, but both Core Media display queues reported **zero frames displayed** and a zero display size. The system played sound over the resting paintings. A subsequent build that waited for the window visibility check never admitted playback at all.

The saver now gives the remote window time to settle, attaches its video to the current backing layer and checks attachment and active host callbacks in Apple's full-screen service. The local window occlusion flag was false even while both screens were presenting. Ordinary windows and the desktop retain their visibility checks. Input, session changes, sleep, power policy, callback expiry and detachment can still end playback.

The 15:48 full-screen run showed about 144 frames per six seconds on both queues. The external display reported exactly 3440 × 1440. The built-in panel reported a slightly wider video surface with the edges cropped. System audio contained birds and water. Both players stopped on input after about 24 seconds.

### Tram update and repeat launch

The tests checked travel, pauses, clear tracks and loop closure on all three routes. Moving the carriage, timetable, routes and scenery into separate modules preserved the pixels in 21 sampled frames per route. The AAC stream matched the koi build byte for byte. Both native bundles passed the build, signature, resource and playback checks. The two-display desktop test also passed hiding one panel, independent resume, simulated sleep and teardown. Input interrupted some test runs. The remote view test passed on a subsequent run.

At 16:01 macOS reused the same full-screen process. It briefly started retained views before the new pair took ownership. Both installed tram movies were open together. The first complete six-second samples for the replacement views reported 143 and 142 frames displayed, with zero drops. The external display had some frames more than 16 ms late. The system audio sample contained the market soundscape. This test measures visible presentation separately from decoding.

### Eastern rail above the baths

The eastern carriage and the visible beam now follow one curve. The 24 fps test checked both wheel positions, carriage proportions and changes in speed and tilt across the loop boundary. Across 936 frames of travel, the largest change in tilt was 0.445° per frame rounded up. The other 144 frames were layovers. FFmpeg decoded all 1,080 frames at 3440 × 1440. The market movie, its soundtrack and the west movie were unchanged.

One test stalled while piping a street painting into FFmpeg during a separate export. The offline renderer now reads the PNG header and gives FFmpeg the file path. Both regenerated posters matched the corresponding files byte for byte.

Both signed builds passed their resource and policy checks. The desktop and windowed saver played on both connected displays. A sound-enabled test loaded the installed saver in two simulated remote windows. Input stopped the first run and the second passed with Skygarden audible and East muted. The revised movie matched in the installed saver and the desktop build. The last full-screen system test was the earlier 16:01 run.

### Longer waits on the eastern line

The 3440 × 1440 display reported 50 Hz and the built-in panel reported 60 Hz. The new East movie has 2,250 frames over 90 seconds. All presentation timestamps were 40 ms apart and FFmpeg decoded the complete movie. The carriage advanced at most 2.39 output pixels per frame, down from 3.71. Its painted silhouette appeared at about 4.2–28.5 and 45.6–70.8 seconds. The waits across the middle and end of the movie are about 17 and 23 seconds. The two river cycles matched at the sampled time. The market and West files matched the previous build byte for byte.

The motion suite, native build, media, policy, three queues, desktop and windowed saver checks passed. The simulated remote views stopped for input on the first run and passed on retry. Both bundles and the installed saver contain the same East movie. The longer movie adds about 18 MiB to each bundle. Its frame rate increased by one frame per second. Power consumption was not measured.

An extended desktop preview stopped early and another attempt found a covered desktop. A repeat ran for 27 seconds on both displays. The first four complete six-second samples on the ultrawide reported 149, 150, 151 and 150 frames displayed with no drops. Core Media also logged frames more than 16 ms late. Of 20 sampled East frame durations, 19 were 40.011 ms and one was 20.005 ms. This was a desktop run. The full-screen system host was not retested for this export.

Layout tests placed the 3440 × 1440 display to the left of the primary MacBook, including a simulated saver host reporting the primary for both views. West went to the ultrawide and the market stayed on the MacBook. The physical arrangement stayed unchanged.

## Stage 04 · The first delivery

29 December 2026 · `stage-04/first-resident` based on `fb4f249` · same M3 Pro, macOS and two extended displays as above.

- Both local builds passed signature and resource checks. The existing street movies were unchanged. The four resident files added about 3 MiB to each bundle on disk. The native tests checked sprite orientation, foot placement, proportional crop, requested frame rate, duplicate callbacks and progress across pauses and relaunches.
- The motion suite rebuilt 151 distinct drawings and compared the artwork and route to the bundled files. It checked one handoff per circuit, basket contents, bridge railings and a standing pose at rest. FFmpeg decoded the complete 1,686-frame review export with its stereo soundtrack.
- The visible desktop and windowed saver tests observed changes in both position and pose on the market. East had no apprentice. After the final layer-order, facing and frame-rate adjustments, the running installed Stage 03 saver covered the desktops and test windows, preventing another visible pass.
- On the final build, `bash Mac/test-live.sh --queues` verified movement before and after a pause, no resident animation at rest, one audio route with test volume at zero and full teardown. `bash Mac/test-live.sh --remote` verified changing poses and position in the simulated 1728 × 1117 market view, a separate 3440 × 1440 East view and dismissal. Both checks used offscreen windows.

### Installed build at 18:40 AEDT

The full-screen helper loaded the installed `b2588b1` executable and apprentice artwork. Two captured frames showed the apprentice in different positions and poses. At 18:40:30 the first six-second sample showed 150 displayed frames on East and 142 on Skygarden, with zero drops in that interval. Only Skygarden was audible. A system output sample contained the village ambience. Both queues stopped for input at 18:40:55. Rob observed sideways movement, sliding shoes and collisions with scenery despite the positive playback checks.

### Revised footwork on the Stage 04 branch

The revised build uses independent shoe anchors, a separate upper body and a timed bridge mask. The motion suite verified contact over the final 1,742 frames and tested the artwork, route and handoff. Both native bundles passed the build and signature checks. The three-queue test and the two simulated remote views showed movement of both legs and the body and removed all animations at rest.

A temporary offscreen AppKit probe sampled the midpoint of every frame interval and the first interval after wraparound. All 5,229 sprite selections, facing and layer-order checks matched. The probe verified the foreground mask at each sample, including after the return from the bridge. The full review movie decoded with stereo audio.

The six images would occupy about 83.4 MiB when expanded to RGBA8, up from 30.3 MiB for the installed drawings. This estimate excludes compositor copies, animation data and decoding overhead. At the time of that check, the revised walk had yet to run in Apple's full-screen host. The two bookmarks are local to their respective hosts. Cross-host handoff, actual compositor frame cadence and energy consumption remain unmeasured.

The 1,742-frame revision was subsequently installed. Rob found the footing improved but the gait still robotic. That revision remained installed while the next prototype was tested.

### Stage 04 · Detailed walk and handoff

29 December 2026 · same M3 Pro and two displays. The local app and saver use the new drawings. The installed saver and street movies stayed unchanged.

- The motion tests rebuilt and checked 3,801 torso drawings, 1,991 heads and 2,415 leg poses. They checked shoe contacts over all 4,169 frames, changes of pace, heel roll, gestures, smooth head turns, bridge depth and the position of the tray at handoff. FFmpeg decoded the complete 69.48-second, 60 fps review movie with stereo sound and the silent side-by-side comparison.
- Both bundles passed the build and native tests. The three simultaneous queues advanced and stopped, with one audio route at zero volume. The simulated remote views showed moving legs, torso and head on the 1728 × 1117 market and a separate 3440 × 1440 East panel. Both were muted. The running installed saver covered the desktops. This version has yet to run in the full-screen system host.
- `bash Mac/test-live.sh --resident` ran three times in fresh offscreen AppKit processes. Each run checked 16,864 sprite presentations at 4,216 points in the timeline, including every frame interval, depth and facing changes, the handoff, and wraparound. No animation keys remained after pausing. The test drives the layer clock directly and cannot measure real-time display cadence.

| Measurement | Result |
| --- | --- |
| Bundled resident assets | 71.5 MiB on disk per bundle, up from 7.1 MiB |
| Decoded image rows | 681.82 MiB, up from an estimated 83.4 MiB |
| Load and decode | 850 ms median over three runs |
| Total setup through the first Core Animation flush | 923 ms median, 919–975 ms range |
| Process RSS | 17.47 MiB median before loading, 792.98 MiB active, 793.08 MiB paused |
| Increment over the initial process RSS | 775.47 MiB median across paired measurements |

This measurement isolates the resident and its animation setup. It excludes video playback, the system host and WindowServer. Pausing retains decoded drawings. The [Air release targets](../../PLANS/03-idle-and-energy.md) still need testing, including actual energy consumption. Treat this build as a visual reference for future comparisons.

### Installed detailed walk at 19:37 AEDT

The full-screen helper loaded the 4,169-frame build after a reload without logging out. It presented the market with sound on the built-in display and East on the ultrawide. Captures showed the apprentice moving. The first six-second display sample recorded two drops per movie. Subsequent samples showed no further drops, with some late frames. These are movie queue measurements. Rob found the walk improved and noticed that she stopped to turn on the spot.

### Stage 04 · Walking through turns and the hill streets

29 December 2026 · same M3 Pro on AC power. The revised local build keeps each turn inside a walking path. The three films include the new hill streets and pennants. The flying post boat and hanging bakery sign appear in the market film.

- The motion tests reproduced 3,673 torso drawings, 2,020 heads and 2,496 leg poses. They checked planted shoes, travel during changes of direction, tray placement, bridge visibility and loop closure. They also checked the flight over the walkway, sign hinge and all three lines of pennants. The three regenerated posters matched fresh renders.
- FFmpeg decoded all three movies, a 4,048-frame review with stereo sound and a 1,974-frame silent comparison with the installed walk. The market AAC packets matched the installed build byte for byte. The two extensions have no audio track.
- Both bundles passed the build, signature, resource, playback and policy checks. All three queues played together, paused and stopped with one audio route at test volume zero. The simulated remote views showed movement on the 1728 × 1117 market and a separate 3440 × 1440 East. Both were muted. The installed saver remained active over the desktops. The new build still needs a visible desktop and full-screen system test.
- Each offscreen probe checked 16,380 sprite presentations at 4,095 times and found no animation keys after pausing. During concurrent tests the first three probes added 753.75–771.03 MiB to process RSS and took 1,191–1,822 ms to set up. Three more probes ran sequentially after those tests completed.

| Sequential probes | Result |
| --- | --- |
| Resident assets per bundle | 78.4 MiB on disk, 670.78 MiB of decoded image rows |
| Median load and decode | 915 ms |
| Setup through first Core Animation flush | 988 ms median, 987–994 ms range |
| Median process RSS | 17.53 MiB before loading, 787.91 MiB active, 787.97 MiB paused |
| Increment over the initial RSS | 770.48 MiB median across paired measurements |

The probe retains decoded artwork at rest. Its measurements exclude movie players, WindowServer and the active system saver. They do not establish energy use, smoothness on a physical display or a memory budget for the Air.

### Installed hill streets at 20:03 AEDT

The reloaded system helper used the new 4,048-frame artwork, with the market on the 1728 × 1117 display and East at 3440 × 1440. The first six-second display sample had one drop on East and two on the market. A later interval showed 150 and 144 displayed frames respectively with zero drops, though 17 market frames were over 16 ms late. Captures showed the apprentice with bread on the street and later at the river with an empty basket. A system audio sample contained the market ambience.

### Stage 04 · High gardens and revised proportions

29 December 2026 · same M3 Pro on AC power. The local build has a taller apprentice and three new films. The motion tests verified the garden loops and margins, post boat clearance, all 4,048 frames of shoe contact, bridge depth and tray placement. The three poster renders matched the bundled images. FFmpeg decoded the complete films and 60 fps review. The market's encoded audio matched the installed version.

Both native bundles passed the signature, resource and playback checks. Three simultaneous queues, the single sound route at zero test volume, pause and teardown passed. Two simulated remote views showed the market and East at their respective sizes. Both were muted.

One offscreen resident probe checked 16,380 sprite presentations at 4,095 times. Image rows occupied 667.09 MiB. The probe measured 971 ms for decoding and 1,136 ms through setup. Process RSS increased by 767.36 MiB. Pausing removed all animation keys while retaining the artwork. This sample excludes the movies and compositor. The high gardens build still needs a visible full-screen test and energy measurement.

### Installed high gardens at 20:36 AEDT

The 4,048-frame version ran in Apple's full-screen host on both displays with the new artwork. The market had sound on and East had sound off. A system audio sample contained water, a chime and birds. Captures showed the apprentice at different points on the way to the forge. The first complete six-second sample had two market drops and three East drops. The next three samples had no drops, though some frames arrived late. These counts describe the movies. Rob saw occasional flashes on turns, an awkward face and large steps. The saver stopped on input after about 62 seconds.

### Stage 04 · Intermediate profiles and shorter steps

29 December 2026 · same M3 Pro. The new local build uses 3,602 head drawings, 4,067 torso drawings and 3,079 leg drawings. Each trip includes 16 extra footfalls. At a common figure scale the largest horizontal shoe separation on the outward stretch between market x coordinates 634 and 1140 fell from 57.8 to 43.8 drawing units.

The motion suite checked all 4,442 frames, the front and back drawing seams, lighting at eight reversals, profile rounding, planted foot positions, bridge masks and handoff. FFmpeg decoded the 74-second stereo review and a separate silent 21.9-second comparison. Both native bundles passed resource and signature checks. The three queues and two simulated remote views passed, including the separate East panel and cleanup. The live tests used silent output.

Three fresh offscreen resident probes each checked 17,956 sprite presentations at 4,489 times. Each paused with zero remaining animation keys. The image rows occupied 752.80 MiB. Decode took 1,106–1,135 ms, setup took 1,224–2,307 ms and process RSS increased by 870.36–880.66 MiB. The median increase was 877.62 MiB. The artwork stayed resident on pause. These tests exclude the movies and compositor. The new profiles still need a full-screen viewing on hardware and an energy measurement.

### Installed intermediate profiles at 21:02 AEDT

The 4,442-frame version ran in the full-screen host on both displays after a reload without logging out. Captures showed the apprentice walking, reaching the forge and changing direction. A system audio sample contained water, a chime and birds. The first display sample recorded one dropped frame on East and two on the market. The next three had no drops, though some frames arrived late. These counts describe the movies. Rob noticed the oval shadows under her shoes.

### Stage 04 · Paving beneath the shoes

The local rebuild removes the oval shadows. The delivery data matched the installed version byte for byte. The motion suite checked shoe contact across all 4,442 frames and transparency behind the heels in the baked drawings. FFmpeg decoded the full 74-second stereo review. Both native builds, the three queues and two simulated remote views passed.

One offscreen resident probe verified 17,956 sprite presentations at 4,489 times and zero animation keys on pause. Image rows occupied 752.80 MiB and process RSS increased by 831.86 MiB. This excludes movie playback and the compositor. The change to the shoes has only been reviewed locally. Full-screen viewing of this revision and energy measurement remain outstanding.

### Stage 04 · Long hair

29 December 2026 · same M3 Pro. The fourth sheet contains 4,758 drawings of the apprentice’s hair. The loop still takes 4,442 frames. The offscreen probe checked 22,445 sprite presentations at 4,489 times with zero animation keys after pause. Both native bundles passed the signature, resource, placement and rest checks. Three simultaneous queues, the single sound route and two simulated remote views passed with silent output.

One probe measured 927.11 MiB of image rows, up from 752.80 MiB. Decode took 1,491 ms and setup took 1,771 ms overall. RSS increased by 1,081.22 MiB. Active RSS was 1,099.16 MiB and paused RSS was 1,099.30 MiB. This sample excludes the movies, host and WindowServer. It does not measure energy consumption on either Mac.

### Interrupted export and system preview

The first long-hair export on 29 December retained full torso sheets while preparing the masks. The Mac’s memory reports at 21:43:36 and 21:43:54 AEDT showed Node as the largest process, reaching about 71.6 GiB. The first report lists WallpaperAgent among the terminated processes. This happened during authoring, before installing the new saver. Rob reported a lock and the loss of the Stillwick selection. These observations do not establish exactly what caused the selection to change.

The corrected exporter copies a single torso drawing at a time. The successful export peaked at 3,292,807,168 bytes of resident memory. The installed bundle matched the signed build. The 21:50 full-screen attempt did not confirm Stillwick playback. The system store subsequently showed Sequoia. A full-screen test of the new artwork and live sound on both displays remains open.

### Stage 04 · After reboot and jet-black hair

29 December 2026 · M3 Pro, 36 GiB, AC, macOS 27.3.1 (26C91). The installed chestnut version matched the signed bundle. In an isolated process its resident passed 22,445 presentation checks. The saver windows stopped on input, so a temporary two-window AppKit preview used the shared renderer with the same resources and muted players. After the preview passed, System Settings was set back to Stillwick with sound enabled. The system host then played the market and East together.

For the jet-black revision based on `7bafb13`, the two replacement sheets have identical alpha coverage to the chestnut drawings. The timeline is unchanged. Both native bundles passed the tests. The offscreen probe verified all 4,442 frames and zero animation keys on pause. Image rows still occupied 927.11 MiB.

Each windowed test ran 75.7 seconds from the first hair presentation and sampled 364 drawing changes. The market movie looped while the resident kept walking. Both queues emptied and the resident detached on stop. Values are process RSS in MiB. The peak comes from the process high-water mark. The two averages cover 8–23 seconds and 60 seconds to the end.

| Artwork | Early | Late | Peak | After stop |
| --- | ---: | ---: | ---: | ---: |
| Chestnut | 1,137.7 | 1,138.4 | 1,145.6 | 85.9 |
| Jet black | 1,136.6 | 1,137.2 | 1,144.4 | 86.2 |

At 22:47 AEDT the full-screen helper retained its loaded executable and opened the new jet-black head and hair files from the verified installation. Skygarden ran at 1728 × 1117 with sound on and East at 3440 × 1440 with sound off. The system output contained birds and water. Each movie dropped one frame in the first six-second sample and none in the next. Some frames arrived over 16 ms late. The helper used about 1.11 GiB RSS during playback. Memory pressure remained normal and swap usage was zero at the checks. These figures exclude WindowServer and do not measure long-term stability or energy use.

### Stage 04 · Sharper ultrawide streets

On the same Mac, the 1942 × 809 East and West originals were enlarged once and their outlines refined before drawing the hills and animated layers. At 1:1, the bathhouse trim and western tower windows were clearer in the encoded movies. This is a visual comparison of the same crop, with no higher-resolution source available. The market and its soundtrack stayed byte-identical.

`npm test` in Motion passed, including the new edge checks, both loop seams, tram contact and river timing. FFprobe decoded 2,250 East and 1,080 West frames at 3440 × 1440 with uniform timestamps at 25 and 24 fps respectively. Both native builds passed the signature, resource and playback tests. The three-player test passed movement, one sound route at test volume zero, pause and teardown.

At 22:56 AEDT the system host opened the new East movie and jet-black drawings by file identity. It played Skygarden at 1728 × 1117 with sound and East at 3440 × 1440 with no duplicate sound. A system output sample contained the market ambience. Each queue dropped one frame in the first six seconds and none in the next three six-second samples. East reported no frames more than 16 ms late in those four samples. The market reported 17–24 per sample. Helper RSS was about 1.12 GiB during playback and 68 MiB after both views stopped at about 25 seconds. Memory pressure was normal and swap usage was zero at the checks. West was tested offscreen. The external display was physically on the right.

### Stage 04 · Layered background masters

The [four master paintings](../../Backgrounds/Market/Masters.md) rebuilt byte for byte from their source sections. Recombining the transparent layers from each OpenRaster export in a separate canvas gave a largest difference of two 8-bit channel levels. Checked the joins, the empty and occupied tracks, paving, bridge posts and the apprentice’s visits to both shops at playback scale.

FFprobe decoded each frame and verified evenly spaced timestamps. East and West retain 3440 × 1440 with 2,250 and 1,080 frames respectively. Skygarden now has 1,080 frames at 3168 × 1984. Its AAC stream matched the checkpoint at `9a38cd7` byte for byte. The Motion tests, Mac build, signature and resource checks, saver smoke test, three queues and simulated remote views passed. One soundtrack was routed with test volume zero.

On 29 December 2026 a separate muted AppKit test process used the built saver resources in two offscreen views sized for the connected displays. Skygarden used 1728 × 1117 points and East used 3440 × 1440. The test ran for 75.7 seconds after the first hair presentation. Both movie clocks advanced, the market looped and 367 samples showed a change in the hair drawing. Peak sampled RSS was 1,132.6 MiB. The players, queues and resident detached on stop, with 53.8 MiB RSS remaining after 450 ms.

These measurements exclude WindowServer. The offline review movie was encoding concurrently. Check the installed saver and visible desktop separately for frame timing, sound, memory and energy on the new films. Skygarden now decodes four times as many pixels per frame.

## Stage 05 · Village engine

30 December 2026 AEDT · branch `stage-05/living-village` through `b35e7de` · M3 Pro, 36 GiB, macOS 27.3.1 (26C91), external power. The older OS and build details at the top of this file belong to previous trials.

- Built both development bundles with `bash Mac/build.sh`. Verified ad hoc signatures and compared packaged resources with the working tree. The [test suite](../test.sh) passed. The [Motion suite](../../Motion/package.json) checked the three films, stereo headroom, original apprentice, all 279 smith frames and 299 cat drawings.
- Simulated twenty minutes at seed 12 for the market, left pair, right pair and three screens. The engine completed 17, 12, 14 and 11 rounds respectively. Small updates and one uninterrupted advance produced equal state. The [visibility tests](Stage05/VisibilityTests.swift) also exercised all eight sets including no demand, a covered market, changing layouts, a delayed outing after unplug and roll counts across 24 rounds.
- Verified transfers either side of a restart, a single writer, duplicate rejection and rollback. The [handoff harness](Stage05/HandoffTests.swift) ran separate processes with a temporary ledger, a private test channel and simulated host eligibility. Confirmed renewal, explicit stop, missing peers, expiry, stale saves and dropped readers. [File tests](Stage05/FileTests.swift) checked a 64 KiB payload cap, versions, timestamps, tickets, path safety and malformed scenes.
- Ran `bash Mac/test-live.sh --queues` with three offscreen views. Only the market could enable sound, with test volume held at zero. [Scene tests](Stage05/SceneTests.swift) stepped the native layer trees through three rounds, checked that only one apprentice appeared, observed both workers on both wings, and removed the animation keys at rest.
- Ran `bash Mac/test-live.sh --remote` in a separate AppKit host. The first attempt stopped for input. Repeats passed with the right-hand ultrawide at 3440 × 1440 and the market at 1728 × 1117. Both players stayed muted and released their queues on dismissal. The installed Stage 04 saver and personal preferences were left unchanged.
- [Review](../review.sh) rendered 792 silent frames at 24 fps from seed 71. The preview bundle's resources matched the final app byte for byte. Both workers visit East and West across two edited rounds. This is an offline choreography check over the illustrations.

### Two-screen process comparison

One optimized, muted offscreen run per build. Both used the same two display sizes, media and 250 ms measurement cadence. The [Stage 05 probe](LiveVillage.swift) sampled Core Animation presentation layers. The comparison used the Stage 04 sources at `ca3dee4` with the same sampling and lifecycle, omitting Stage 05 actor checks. The Stage 05 trace preceded the final memory-warning observer and handoff hardening. Both bundles and the shorter live checks were rebuilt and rerun after those changes.

| Measurement | Stage 04 | Stage 05 |
| --- | ---: | ---: |
| Active duration | 70.0 s | 70.0 s |
| Initial resident memory | 41.3 MiB | 41.5 MiB |
| Peak sampled resident memory | 1,138.4 MiB | 1,295.9 MiB |
| Process CPU after warmup, share of one core | 5.01% | 6.03% |
| Resident memory after five seconds paused | 1,131.0 MiB | 100.5 MiB |
| Process CPU time over the last four paused seconds | 0.0195 s | 0.0183 s |
| Resident memory one second after detaching | 79.2 MiB | 82.9 MiB |

Stage 05 recorded 176 movement samples, both walkers on East, 71 distinct forge cells and 130 cat cells. The saved clock, inventory and schedule held still with no remaining presentation deadline after the last pause. A paused stage keeps a small copy of the current drawings. Resuming after the last view pauses requires another atlas decode.

These are single-process observations. They exclude WindowServer and other services, and no GPU, power or battery trace was collected. Physical three-display playback, the installed sandbox handoff, audible playback of the new build, pressure transitions and the baseline hardware matrix remained unverified in that trial.

### Installed Stage 05 and companion

30 December 2026 AEDT · `d71652c` · M3 Pro with 36 GiB on external power · macOS 27.3.1 (26C91). The installed saver used the built-in market at 1728 × 1117 points and East on the right-hand 3440 × 1440 external display. The menu app stayed open. The system host logged a sound-enabled market and a silent East. A system output sample contained birds and bells. The installed run used the user's sound preference.

After dismissal the first checkpoint held 3,966 ticks. The next shared scene held 3,968 ticks and the same errand with four rolls already delivered. A later check captured the stopped ledger and both startup messages independently. They had the same village, seeds, errand and inventory. Only elapsed time and the position within the errand advanced.

| Observation | Elapsed ticks | Rolls received at forge |
| --- | ---: | ---: |
| Saved before launch | 4,672 | 4 |
| First market projection | 4,672 | 4 |
| Both screens participating | 4,674 | 4 |
| Saved after about 8 minutes 52 seconds | 36,576 | 32 |

The installed host prepared its two views 40 ms apart. At 01:23:58 input dismissed the run. Both views stopped and the final save remained at 36,576 during the following idle interval. The host process stayed resident. The comparison used read-only snapshots, host events and scene messages. It checks continuity of the simulation and sound routing. It cannot establish that every frame reached the glass or that a different display layout will receive the same permissions.

At 01:24:05 the macOS login service requested a lock as the saver faded. The OS requested two more remote starts at 01:24:06 after the full engine had exited. There was no new saved time. A later visible desktop check reached the exposure gate while this session was locked. The selected saver and 600-second delay were still configured. A locked interval cannot establish an automatic launch from a working desktop or a password-free return.

### Overnight development checks

These runs used isolated test processes and unchanged artwork. The installed session above ran the earlier build.

- At `c77a61f`, [100 launches](LiveCycles.swift) completed on two simulated panels in 262.9 seconds, including alternating start order, a 36 ms stagger and five size swaps. Four earlier starts were cancelled during preparation. A thumbnail stayed still. Sampled RSS peaked at 1,339.8 MiB in playback. At 380 ms after dismissal RSS rose from 111.2 MiB on cycle 1 to 124.6 MiB on cycle 100, with a peak of 124.9 MiB. Input interrupted an earlier trial after at least 80 cycles. This is a separate AppKit host. The installed 100-cycle release gate remains open.
- At `7e47d55`, a repeat of the two-panel test completed 100 launches in 267.4 seconds. Peak sampled active RSS was 1,322.0 MiB and the peak after dismissal was 108.0 MiB. The session was locked and a separate offscreen rest check was asleep throughout the cycles. Treat the two memory runs as independent observations.
- The isolated `c3d32cd` saver completed another 100 launches in 264.6 seconds with the same stagger, five size swaps and four early cancellations. The thumbnail stayed still. Active RSS peaked at 1,339.3 MiB. Sampled RSS 380 ms after dismissal rose from 111.4 to 124.9 MiB, with a peak of 125.2 MiB. The two-second check for sustained growth passed. This run used a separate test host with the Mac locked.
- [Route checks](Stage05/ContinuityTests.swift) covered 19 joins and six combinations of street and return route. At the river shortcut, the old transition shifted both supporting shoes by over 10 drawing pixels in a tick. The corrected turn keeps a shoe planted and the largest single change in head pitch fell from 8.64° to 0.61°. The tests check keyframes, contacts and estimated hip alignment. Individual profile drawings can still change discretely.
- [Recovery](Stage05/RecoveryTests.swift) passed 13 cases with temporary data, including an interrupted pickup, conflicting writes, compaction and restart. A separate [handoff test](Stage05/HandoffTests.swift) checked late replies. A fraction left over at pause had put the owner one tick ahead of the reader at pickup. Both now start at the same whole tick. A delayed reply at 1.86 seconds could not revive an expired presentation.
- [Three queues](LiveQueues.swift) exercised a stalled player, one repair at the current phase and a second stall. The affected wing reverted to the silent illustration and the market kept playing. [Desktop rest](LiveDesktopRest.swift) verified that a formerly covered panel did not show a stale actor when exposed. Three paused stages retained 1,255,680 bytes of copied sprite pixels in the early pause test. That figure excludes the films, backgrounds, masks and other process memory.
- [Changing streets](Stage05/ChangingStreetsTests.swift) checked 2,471 changes one tick either side of decisions and at the boundaries themselves. Additional early and late reconnects tested both wings with a serialized state between visibility changes. A returning wing could recover its pending walk before departure. Returning after the decision did not start a walk halfway through. The smith kept the same short rest when a visit was cancelled.
- The [host check](../Playback/SaverHost.swift) now pins the full-screen process before the window-ordering delay. A simulated missing host and a terminated generation were refused. The installed Apple service still needs to demonstrate that it can resolve the correct process at that point, both with the companion present and without it.
- The muted [two-panel trace](LiveVillage.swift) preceding the ten-minute rest test showed 176 movement samples, both walkers on East, 69 forge and 122 cat cells over 70.2 seconds. Peak sampled process RSS was 1,294.8 MiB, with CPU after warm-up at 4.40% of one core. The films were playing offscreen in a test process. The measurement excludes other processes and cannot establish energy consumption.

### Ten minutes at rest

After the 70.2-second run above, [the test host](LiveRest.swift) paused both views together, allowed one second to drain and took a baseline. A single suspending wait let the process rest without periodic sampling. The two measurements 600.21 seconds apart showed the same movie positions, a frozen village at tick 4,206, muted players, no actor animation keys and no pending village deadline. Process CPU time increased by 0.0661 seconds, averaging 0.0110% of one core. Resident memory measured 100.0 MiB before the wait, 47.6 MiB after it and 47.1 MiB one second after detaching the views.

This was a muted, offscreen process at `7e47d55` on the M3 Pro. The Mac was locked. An independent launch stress test ran during part of the interval. The two samples do not count intermediate callbacks, measure physical footprint, or establish an energy budget for the installed system or the baseline Air.

### One day of accelerated playback

On 30 December 2026 the [long replay](Stage05/LongReplayTests.swift) ran 86,400 seconds of admitted time through a test clock. It cycled through all seven nonempty street layouts and skipped 30-second scheduling gaps and week-long pauses. Each ten-minute block ended in a save, a closed database and a new read. Every block matched an in-memory run with larger time steps. The 144 restarts reached day 121 at 06:00, with 947 full rounds and 2,843 transfers. Twelve comparisons matched every retained receipt against the reference history, including after compaction to the preceding 128 rounds. The test groups writes and uses a temporary ledger. It measures simulation correctness without real-time display or battery load.

Three additional [recovery cases](Stage05/RecoveryTests.swift) exposed errors in deliberately inconsistent data. The writer had accepted a pickup one tick after an offer in a completed round and an edit to a previously saved pickup time. A corrupted interval also survived a reload in the oldest retained round. The corrected checks rejected all three and all 16 recovery cases passed. An isolated backup of the earlier installed village reopened at tick 36,576 and crossed another 200 round boundaries. The original saved state remained byte-identical.

### Losing the companion on two streets

On 30 December 2026 the [projection trial](LiveProjection.swift) reproduced a startup error. After reading a valid scene the saver started playback while the companion's acknowledgement was still missing. With the revised reader, both players stayed absent until confirmation. Two-process tests also checked premature replies and expiry without further host callbacks in debug and optimised builds.

The trial used a temporary file and a random notification channel. It started a 1728 × 1117 market and a 3440 × 1440 East view 36 ms apart. Both recovered from unavailable storage in the same process. Once the publisher confirmed the request, each view attached actors and a muted player ready for display. Explicit revocation and silent publisher loss each stopped both queues, discarded their items and detached the actors before either host received a failure callback. Withdrawing East held the market still and muted while it awaited a new scene. A late reply for the previous pair could not restart it.

These were offscreen AppKit windows on the locked M3 Pro. The trial released a test publisher in the same process to simulate a lost owner. It did not terminate the running companion, use its database or exercise Apple's installed full-screen host. The revised handoff still needs an installed run.

### Returning between two alarms

On 30 December 2026 a [projection regression test](Stage05/PanelBatchTests.swift) started both outer streets at tick 709, thirty ticks before pickup. It added the market 0.875 seconds after admission and withheld approval of the replacement request. The original reader held tick 709 and a later clock sample reached 799 while still waiting. The corrected [runtime](../Playback/VillageRuntime.swift) sampled the outgoing scene once at the handoff, held tick 761 and stayed there on the later sample. The four rolls were at the forge. This test uses simulated timestamps and a private channel. It checks the local projection and gives no extra time to the saved village.

### Physical footprint during a pause

On 30 December 2026 the [process probe](LiveResources.swift) measured the same two muted offscreen views on the M3 Pro. Median physical footprint after warm-up was 1,138.5 MiB over 252 samples. The 70.1-second trace reached a sampled RSS of 1,296.0 MiB during motion. Synchronously holding both views took 1,260 ms. Immediately upon return, RSS was 2,350.0 MiB and lifetime peak physical footprint had risen from 1,153.5 to 1,400.5 MiB. One second later physical footprint was 88.1 MiB and RSS was 101.0 MiB. The four-second wait kept the films and village frozen. These figures exclude other processes. The synchronous measurement includes holding the poses and releasing active artwork. It does not time input detection or audio cutoff.

### Holding full-resolution poses without decoding whole sheets

On 30 December 2026 the [pause trial](LivePauses.swift) repeated ten admissions and pauses per build using the same two sizes, offscreen and muted. The [build step](../Tools/PackPoses.swift) added 19,242,616 bytes per bundle. The [cell comparison](Stage05/AtlasTests.swift) checked every premultiplied RGBA row in all 1,150 held drawings against the six original PNGs. All matched. The movies, drawing sheets and animation timing were unchanged. A separate experiment replacing the live sheets with bitmap contexts reached 3,904.5 MiB of active RSS and failed the memory guard. That approach was discarded.

| Measure | Original PNG crop | Individually packed poses |
| --- | ---: | ---: |
| Observed time to players and new layers | 1.63–1.79 s | 1.66–1.73 s |
| Median synchronous pause | 1,267.4 ms | 30.7 ms |
| Longest synchronous pause | 1,339.8 ms | 84.8 ms |
| Lifetime peak physical footprint | 1,395.9 MiB | 1,186.2 MiB |
| RSS half a second after each pause | 86.1–100.5 MiB | 127.4–137.2 MiB |

A separate 70.0-second trace with the packed poses saw 177 walking samples, both visitors on East, 63 forge cells and 101 cat cells. The pause took 4.0 ms. Lifetime peak footprint stayed at 1,192.9 MiB through the pause. Median active footprint was 1,178.1 MiB, an increase of 39.6 MiB over the earlier long trace. Footprint one second after pausing rose from 88.1 to 128.4 MiB. This trade-off needs further investigation. The tests exclude WindowServer and separate decoder services. The Mac remained locked and the new build has yet to run in the installed host.

### Ten minutes at rest with packed poses

In an isolated run of `bash Mac/test-live.sh --rest` at `81571df`, the two muted views ran for 69.9 seconds on the locked M3 Pro. Median active footprint was 1,178.7 MiB and peak footprint was 1,194.0 MiB. Pausing both took 4.0 ms. After a one-second drain, the test host waited without periodic sampling. No other Stillwick tests ran during the wait.

Across 600.31 seconds the village stayed at tick 4,188 and both movie positions matched. The players were silent and the actor layers had no animation keys at either check. CPU time rose by 0.1284 seconds, or 0.0214% of one core. The process counters recorded 1,214 interrupt wakeups and two package idle wakeups. These totals do not identify the source of a wakeup or count audio callbacks. The subsequent comparison below includes the same host with the queues detached.

Physical footprint went from 129.3 to 127.7 MiB during the wait. One second after detaching the views it was 111.4 MiB. The extra memory seen in the shorter test persisted. These measurements do not include WindowServer or other system processes.

### Mapping the packed drawings separately

On 30 December 2026, mapping the original combined property list and draining temporary objects reduced resting RSS to 107.9–123.8 MiB over ten pauses. Storing just the drawing ranges in the index brought this down to 86.9–96.5 MiB. The new bundles each include a 26,428-byte index and 19,788,006 bytes of compressed drawings. The [pixel checks](Stage05/AtlasTests.swift) matched all 1,150 cells to their original sheets. They also checked a valid offset into a larger file and rejected negative, empty, out-of-bounds and short ranges.

The ten paired pauses with the separate index took a median 30.9 ms and a maximum 32.7 ms. A separate 70.1-second two-panel trace saw 176 movement samples and both visitors on East. The pause took 1.9 ms. With the same muted offscreen setup, physical footprint was within 1 MiB of the original PNG approach during motion and one second after pausing.

| Process physical footprint | Original PNG crop | Combined file | Separate index |
| --- | ---: | ---: | ---: |
| Median after warm-up | 1,138.5 MiB | 1,178.1 MiB | 1,137.9 MiB |
| Lifetime peak through pause | 1,400.5 MiB | 1,192.9 MiB | 1,153.1 MiB |
| One second after pausing | 88.1 MiB | 128.4 MiB | 88.9 MiB |

Each column is one run on the M3 Pro. The active footprint remains above the provisional Air target.

### Comparing wakeups with and without paused players

On 30 December 2026 the [wakeup trial](LiveWakeups.swift) used the same two offscreen windows and player layers throughout. It sampled each condition immediately before and after a single suspending wait. All movie positions and village ticks held steady during each wait. A weak reference check confirmed release of every removed player. The Mac remained locked and on mains power.

| Condition in test order | Wait in seconds | Process CPU seconds | Interrupt wakeups |
| --- | ---: | ---: | ---: |
| Initial posters | 63.98 | 0.0044 | 16 |
| Both films and frozen actors | 60.43 | 0.0331 | 142 |
| Both films without actors | 60.50 | 0.0118 | 120 |
| Market only | 60.50 | 0.0120 | 129 |
| Both players released | 64.00 | 0.0016 | 13 |
| East only after a fresh start | 63.98 | 0.0041 | 22 |
| Both players released again | 64.00 | 0.0019 | 10 |

The process recorded zero package idle wakeups in every interval. The higher interrupt counts tracked the paused market player even with its actors gone. The market film is the only one with an audio track. Both queues were muted. These results alone cannot distinguish audio from other differences between the two files, or establish a system energy saving.

### Holding the market audio tracks

In a follow-up on the same Mac, a muted market queue stayed on the same item and video frame while the test changed only the enabled state of the available audio tracks. There were 148 interrupt wakeups over 60.41 seconds with audio enabled, six over 63.99 seconds with it disabled and 124 over 60.48 seconds after restoration. A separate attempt to remove the looper failed the resting-player check. The implementation keeps the looper.

The [desktop hold](../Playback/HeldMovieAudio.swift) suspends the enabled audio tracks after the group has been muted and paused. A repeat of the seven-condition trial recorded 14, 25, 2, 12, 14, 24 and 11 interrupt wakeups in the same order as above, each over about 64 seconds. No package idle wakeups were recorded. With both films and actors held still the host used 0.0049 CPU seconds. The market alone used 0.0015 CPU seconds. These short paired observations do not establish battery savings.

The [loop test](LiveHeldAudio.swift) failed on the earlier player because muting left audio tracks enabled during a hold. The revised player preserved its video frame through duplicate pauses and restored the audio track before each silent resume. Sound opt-in and three changes of current item passed at zero test volume. The test sought close to the end of the market movie to reach each transition. Verify audible output after a desktop pause in an unlocked session.

### Decoded audio across a pause and loop

On 30 December 2026 the [audio flow test](LiveAudioFlow.swift) ran the two offscreen views at 1728 × 1117 and 3440 × 1440. It kept the market player at zero volume and the other player muted. A separate [meter](LiveAudioMeter.swift) on each of two successive market items counted nonzero PCM buffers before effects. The test checked that fresh buffers covered at least 250 ms of source time and that the playhead advanced past them. It retained only counts and timestamps.

Before the pause, after resuming on the same item and after the natural 45-second loop, the measured spans were each 256 ms. After allowing one second for work to drain, the held movie position and village state stayed fixed and neither meter received a callback for two seconds. A disposable build that deliberately skipped restoring the audio tracks passed the first measurement and failed on resume as expected.

These checks confirm decoded audio from the bundled market movie. They do not measure speaker output, prove an audible transition is seamless or test the installed Apple host. The meters are compiled only into the test process.

### Saving across paired launches

On 30 December 2026 the [continuity test](LiveContinuity.swift) ran the companion's writer and two muted offscreen views in one process. It used a temporary SQLite directory, a private notification channel and a simulated host eligibility check. The market and East started 36 ms apart. The first launch began 45 ticks before the smith collected four rolls. Dismissing the pair paused the owner at tick 802. Its state held for 750 ms.

The second launch started East first and picked up the exact saved state. When renewals ceased, the owner credited time only through the last confirmed pulse. The first test then failed to reopen the database because the closed owner still held the writer lock. After releasing the publisher and writer on close, a replacement owner could open the village at tick 866 while the first object was still alive. Closing during a third paired run detached both players. The final saved state at tick 951 matched an uninterrupted replay with one delivery. The ticks are observations from one run and can vary with callback timing.

This exercise uses real file, notification and playback code. It does not test authorization across the macOS saver and app processes or an actual logout.

With faster artwork loading, both windows could appear before the first renewal. Three such runs closed the replacement at the same confirmed tick as its initial snapshot. The stock, replay and saved state matched, but the test required a later tick. The test now waits for an acknowledgement of a renewal for each new ticket and checks that the owner has advanced before testing expiry or closure. Three consecutive runs of the faster host passed, as did the original host. The owner's rules for crediting time are unchanged.

### Delayed start messages

The [owner test](Stage05/OwnerTests.swift) reproduced a lost presentation by replaying a retired request during a newer paired run on a private channel. With recent request IDs retained, the active reader received another acknowledgement after repeated, refused, cancelled and retired starts. No extra scene was issued. A new reader could still take over without a finish from its predecessor. The test used injected messages. It does not establish how often the Apple host delivers them in this order.

The same test held the first publisher's file queue while closing it, then opened a second publisher on the same temporary path. Before the shutdown fix, the delayed file replaced the second publisher's scene. With the queue drained on close, the replacement scene was readable and only its request received a ready message. This was a controlled test of two publishers in one process.

### Active drawing memory

On 30 December 2026 a disposable build replaced only the apprentice's torso PNG at runtime with a read-only, memory-mapped BGRA sheet. The rows were aligned to 64 bytes. Drawing both versions into the same premultiplied RGBA format gave identical results at all 66,437,712 pixels. The additional file occupied 266,010,624 bytes. These are separate, muted two-panel runs of the same instrumented host on the locked M3 Pro.

| Test process | PNG control | Mapped torso |
| --- | ---: | ---: |
| Active interval | 70.0 s | 70.8 s |
| Median active physical footprint | 1,139.0 MiB | 1,390.8 MiB |
| Sampled peak active RSS | 1,296.7 MiB | 1,751.4 MiB |
| Peak physical footprint through pause | 1,154.2 MiB | 1,644.0 MiB |
| Physical footprint one second after pause | 88.8 MiB | 341.1 MiB |
| Physical footprint one second after detaching | 71.9 MiB | 323.7 MiB |

Both traces showed the apprentice and smith on East and a frozen clock during the four-second rest. The mapped version used more memory through detachment. The working build keeps the PNGs. These observations do not identify which subsystem retained the additional storage or measure system-wide energy.

### Packing the drawings for each movement

An isolated experiment on 30 December 2026 used the source at `e3f012c` and a modified test host. It packed the apprentice's four sheets separately for each of 19 visible walks and waits. Each movement reused the original drawing IDs, poses and timing. The packer reopened all 76 PNGs and compared 27,315 cells including repeated drawings. All 427,877,154 pixels matched the original premultiplied RGBA rows. The extra files occupied about 244 MiB per bundle.

Two consecutive muted trials used the same executable, seed 71 and the offscreen market and East windows on the locked M3 Pro. The compact version ran first. The control used the full sheets. Each passed 7,200 ticks, including a delivery, the East trip, bridge, descent and start of the next round. Neither trial repeated a delivery. In the compact run, all 19 requested movements had their sheets ready when needed.

| Test process | Compact sheets | Full sheets |
| --- | ---: | ---: |
| Active interval | 120.8 s | 120.7 s |
| Median physical footprint after warm-up | 366.4 MiB | 1,146.1 MiB |
| Peak sampled RSS | 629.0 MiB | 1,297.4 MiB |
| Process CPU time including startup | 10.97 s | 10.14 s |
| CPU after warm-up as a share of one core | 8.73% | 7.12% |
| Physical footprint one second after pausing | 87.5 MiB | 83.8 MiB |

The smaller sheets reduced active memory in this pair of trials. CPU time rose, and the footprint still exceeded the provisional Air target. The measurements exclude other processes and do not establish energy usage.

**Visual equivalence remains open.** The model layers and animation keys referenced the expected drawing IDs on all five tracks. A separate offscreen raster comparison of first, middle and last poses at two scales found differences in 98 of 114 crops. Of 1,886,440 pixels with any opacity in either result, 152,510 differed by more than eight levels in at least one channel. The control detected an intentionally hidden actor. This is a comparison of model-layer rendering, not a capture of live playback on the displays. This initial comparison used a separate experimental build.

Two follow-ups on the same Mac helped isolate that difference.

- **Software drawing.** For 42 samples, repeating the same sheet produced identical output. Cropping each drawing to a separate image at integer pixel boundaries before display also gave identical results between source sheets and compact sheets. Both layouts differed from those isolated drawings when using normalized layer rectangles. Insetting each compact rectangle by 0.01 source pixels and trying grids with power-of-two dimensions did not eliminate the discrepancy.
- **Core Animation on Metal.** An offscreen 512 × 512 BGRA target on the M3 Pro compared the same 114 poses at scales of 1 and 2. The first setup retained old pixels when the actor disappeared and failed its control. Clearing the target on the same command queue before each draw fixed the control. Hiding the actor then changed 11,064 pixels. Repeating each original gave identical results. Of 2,054,923 pixels with any opacity across the paired images, 44,204 changed. The largest difference in any channel was two levels out of 255.

The larger software discrepancies did not reproduce on that Metal target. These checks cannot prove identical compositing in WindowServer, frame pacing through the sheet changes or support for other GPUs.

### Compact motion in the two native builds

The Stage 05 build now includes [the compact drawings](../Village/README.md#resource-bounds) alongside the full originals. Each signed bundle occupied about 542 MiB on this Mac. The earlier control with full sheets alone was 298 MiB. CPU, memory and disk estimates above refer to the paired experiment.

The [selection test](Stage05/MotionPlanTests.swift) checked 3,552 combinations of timing and visibility. The [layer test](Stage05/MotionTests.swift) checked all 19 movements, two shortened waits, five tracks and 3,867 distinct reversed leg pairs. It also exercised a damaged step index, cancelled load, failed prefetch, incomplete resting pose and fresh admission. The [saver smoke test](SaverSmoke.swift) opened a nested delivery sheet and its index from a foreign host.

On this M3 Pro, the [Metal check](Stage05/MotionPixels.swift) sampled 171 poses across scales of 1, 2 and 2234/992. Repeated originals matched, and hiding the apprentice changed the output for every movement. Across the original and compact pairs, 66,699 of 3,990,246 pixels with any opacity differed. The largest channel difference was 2/255. Check the installed hosts again for movement, depth at crossings and smooth changes between pages.

A separate muted offscreen host used disposable resource directories on 30 December. It sampled the main actor with a requested 20 ms interval. Each condition had two short launches, except the later missing page, which used one longer run. These are maximum gaps between samples, including startup and scheduling delays. They do not measure display frame times.

| Damage in a disposable resource directory | First compact loader | Utility task recovery |
| --- | ---: | ---: |
| Delivery head sheet missing | 1,118.2 / 1,238.7 ms | 114.3 / 99.2 ms |
| Last entry missing from the delivery steps index | 1,119.1 / 1,207.8 ms | 106.9 / 101.2 ms |
| Head sheet missing later at the forge | 1,254.4 ms | 169.1 ms |

The recovered cast used the original sheets. The first animated apprentice appeared after 1.83–1.88 seconds for the damaged delivery, compared with 0.56 seconds on intact resources. The later replacement briefly reached 1,560.2 MiB sampled RSS. Without `Resting.cells`, synchronous pauses took 1,509.8 and 1,621.2 ms. Loading the entire cast up front still took 1,461.9 and 1,235.4 ms to pause. Letting the still painting remain visible when a resident has no complete pose brought this to 59.2 and 9.7 ms with compact sheets. The two intact pauses were 69.9 and 10.2 ms. These limited samples do not establish worst-case latency.

An earlier signed compact build also passed 100 paired offscreen launches, delayed callbacks, previews and dismissals in 159.3 seconds. Sampled active RSS peaked at 603.7 MiB. Detached RSS started at 114.5 MiB, peaked at 126.9 and ended at 126.7 MiB. This test preceded the damaged-resource changes.

### Ten minutes at rest with compact drawings

The [muted offscreen trial](LiveRest.swift) on 30 December 2026 used the compact build at `9382a0c` on the locked M3 Pro. Over 70.6 seconds on the market and East, median physical footprint after warm-up was 366.5 MiB over 252 samples, peak sampled RSS was 463.3 MiB and CPU after warm-up was 7.75% of one core. Both people travelled on East. Holding the two views took 50.8 ms.

The requested 600-second wait lasted 640.00 seconds. Both film positions and the village stayed at the same point, tick 4,226. The players were muted and paused and the layers had no animation keys at both checks. Physical footprint went from 90.4 to 88.2 MiB during the wait, then 73.5 MiB after detachment. Process CPU time increased by 0.0106 seconds, or 0.0017% of one core. The process registered 23 interrupt wakeups and one package idle wakeup. These counters exclude other processes and cannot establish battery usage.

### Three streets and a mid-walk restart

Two [offscreen trials](LiveStreets.swift) on 30 December 2026 used a temporary SQLite ledger, private notifications and the production projection and playback code in one test process on the locked M3 Pro. A 1728 × 1117 market sat between two simulated 3440 × 1440 streets. Starts were 36 ms apart and stops 24 ms apart. Each trial began at tick 522 with seed 1 and the apprentice about to offer the tray. The [position sampler](LiveStreetTrace.swift) checked for movement on each active route. The trial compared the owner and projected states separately to uninterrupted replay at their respective ticks.

The market withdrew and rejoined while the apprentice was on East and the smith on West. Dismissing all three views stopped the clock. The test closed the writer and opened a new one, which restored the exact checkpoint. The views then launched in reverse order. During the second round the two people swapped streets. West withdrew and returned during the apprentice’s trip. Each trial needed six confirmed projections and ended with eight rolls at the forge. Both final database reads matched the paused state.

| Run | Restart tick | Final tick | Samples with both wings occupied | Peak sampled RSS |
| --- | ---: | ---: | ---: | ---: |
| Initial | 1,443 | 9,557 | 56 of 561 | 570.1 MiB |
| Rebuilt | 1,439 | 9,562 | 56 of 561 | 569.4 MiB |

The rebuild also passed the two-view projection, continuity and simulated remote saver tests. A separate [zero-volume market audio check](LiveAudioFlow.swift) measured 256 ms of nonzero PCM before the pause, another 256 ms after resuming and 256 ms after a natural loop. The tap received no callbacks during the two-second hold. These checks do not establish audible output, physical three-monitor placement or authorisation in the installed Apple host.

### Loading the smith by activity

On 30 December 2026 the [smith](../Scenes/SmithPage.swift) changed from one 116.6 MiB decoded image to four separately loaded groups. Reassembling these groups at runtime from the compressed resting cells first increased median physical footprint from 367.6 to 464.2 MiB. Footprint after detachment rose from 75.5 to 202.2 MiB. Those two muted 70-second trials used the same test executable and seed 71. The runtime assembly experiment was discarded.

A second pair used [lossless PNG groups](../Tools/PackMotion.swift) made at build time, keeping the full original for comparisons and recovery. They add about 9.4 MiB to each target. A single instrumented executable ran the smaller sheets first, then the original, on the offscreen market and East with seed 71. The apprentice used the previously verified movement sheets in both runs. The compact run made six smith loads, three for forge work and one each for the exchange, doorway and visit. All six completed before the drawings were requested.

| Process measurement | Four groups | Original smith |
| --- | ---: | ---: |
| Active interval | 70.8 s | 70.5 s |
| Median physical footprint after warm-up, 252 samples | 281.2 MiB | 366.3 MiB |
| Sampled peak RSS | 379.9 MiB | 463.5 MiB |
| CPU time with startup | 6.73 s | 6.41 s |
| CPU after warm-up, share of one core | 9.13% | 8.46% |
| Physical footprint after detaching | 74.5 MiB | 74.4 MiB |

The two walkers reached East in both trials. Active memory fell by about 85 MiB while CPU time rose. This single pair on the M3 Pro does not predict energy use on an Air. The footprint still exceeds the preliminary Air target.

The two [native bundles](../../MAC.md) each occupied 552 MiB. The [drawing checks](Stage05/SmithPageTests.swift) matched all 208 unique cells, 1,008 street animation keys and 10,800 selections across the two-second lookahead. The [Metal comparison](Stage05/GesturePixels.swift) at 1× and 2× matched the original at all 8,940,446 pixels with any opacity across 420 pairs, including repeated cells. Hiding the actor changed 34,250 pixels across four controls. This covers static texture sampling. It cannot detect live frame pacing.

In a separate muted ten-pause run, actors were ready in 0.45–0.50 seconds. Median synchronous pause was 14.5 ms and the longest took 58.8 ms. The two-view continuity test paused at tick 768, expired at 799 and reopened the ledger at 823. The three-view run resumed at tick 1,449 and matched replay at tick 9,563 with eight rolls received. These tests used disposable saves.

### Late arrivals and interrupted loads

A [focused test](Stage05/SmithLoadingTests.swift) added the market one tick before the apprentice changed activities. It supplied both current drawings and deliberately omitted a future one. The loader used to request that future drawing before the waiting smith, triggering recovery while the two current drawings were available. After prioritising visible layers, five consecutive trials presented both current actors first. A separate test removed the smith's street during a load, saw no late callback and resumed at 216 ticks into the same trip after exactly one redraw.

The revised loader passed the offscreen two-view continuity test at ticks 765, 800 and 824, along with ten pauses (median 14.5 ms, worst 53.8 ms). The three-view test reopened at tick 1,451 and matched the uninterrupted reference with eight rolls at 9,552. The two outer streets showed both visitors together in 56 of 559 samples. Peak sampled RSS was 479.8 MiB.

The signed saver then passed 100 two-stage launches and dismissals with silent previews and late callbacks on the same two simulated panels. The last cycle ended at 155.1 seconds. Active RSS peaked at 512.5 MiB. Sampled detached RSS rose from 114.8 MiB after the first dismissal to 125.2 MiB after the last. These windows used the real saver bundle outside Apple's system host. They exercised its standalone clock.

### Interrupted replies during a delivery

The [reply checks](Stage05/ReplyTests.swift) relayed real notifications between two private channels in one process. The owner committed to a temporary ledger. Each run started 75 ticks before the pickup. Losing a renewal reply left the owner with a later expiry than the reader. The reader used to report a normal dismissal on timeout. This advanced the saved clock from the last confirmed tick of 708 to 786 and transferred four rolls during the gap. Dismissing while the first acknowledgement was withheld also advanced the clock from 678 to 694.

After separating failure from dismissal, the normal build and three optimised runs reopened at exactly the owner's most recent pulse on both loss paths, 678 and 709 respectively. The rolls stayed on the stool. The owner released the desktop before its own timeout. The ordinary dismissal control still credited 15–16 ticks after the first pulse. This checks the interval after the last accepted pulse. It does not measure how long the first file read took.

The revised owner and reader also passed the offscreen two-view continuity test at ticks 767, 801 and 858. The ten-pause run took a median of 13.8 ms and a maximum of 59.6 ms to pause synchronously. The three-view run reopened mid-walk at tick 1,456 and matched replay with eight rolls at tick 9,563. All these tests used disposable saves or standalone playback.

### Repeated notifications under one ticket

The [renewal test](Stage05/RenewalTests.swift) sent duplicate notifications on private channels. In the earlier build a second copy of pulse one earned a second clock update. A copy of reply one while the reader was waiting for reply two let it send pulse three. Checking the scene identifier alone could not distinguish those copies.

With numbered pulses, a regular trial and four optimised trials ignored the repeated and skipped numbers in both directions, then accepted the correct next number. An older request on the unversioned channel left the writer free. The tests also rejected invalid display sets, malformed numbers and values above the 64-bit range. The transfer and storage checks used a temporary directory. This protocol orders notifications and provides no sender authentication.

The isolated two-view test paused at tick 767, expired at 801 and reopened the saved ledger at 858. Across ten starts the views were ready in 0.45–0.50 seconds. Median synchronous pause was 13.1 ms and the longest took 56.9 ms. Both movies were muted in the remote-window test. At zero test volume the market still decoded nonzero audio before pause, after resume and after natural rollover, with no audio tap callbacks in the two-second hold. The three-view run reopened mid-walk at 1,438 and matched the reference with eight rolls at tick 9,552. All window tests ran offscreen and did not exercise the installed pair.

A further check delayed the second reply by 550 ms. The reader had to remain active past the first deadline and expire 1.8 seconds after sending the second pulse. A control build measured from receipt and was still active 120 ms after the intended deadline. The current implementation passed once in a regular build and three times with optimisation.

### Fresh player processes

On 30 December 2026 the [companion test](LivePeerOwner.swift) ran three times with a private notification channel and temporary SQLite ledger each time. A separate [AppKit process](LivePeers.swift) opened the muted market and East 36 ms apart, reversing their order on alternate launches. All twelve players received the exact expected first snapshot. Each pair shared a single ticket with sequential acknowledgements. The app held the same state and four delivered rolls over 600 ms after each stop.

| Event | First run | Second run | Third run |
| --- | ---: | ---: | ---: |
| Started before pickup | 678 | 678 | 678 |
| Dismissed views 30 ms apart | 756 | 755 | 755 |
| Player exited without sending a stop | 780 | 780 | 779 |
| Companion closed while both streets played | 805 | 806 | 804 |
| Replacement companion reopened, played and saved | 861 | 861 | 861 |

Values are elapsed village ticks. After abrupt exit the companion still held the reservation. Expiry added no ticks. A companion shutdown detached both players before the host callbacks completed. The fourth process started from the saved position and matched uninterrupted simulation through the final dismissal. Reopening the ledger confirmed the last tick. These child processes used the same compiled playback sources and local art, offscreen windows and simulated host eligibility. They did not use Apple's screen saver service or the installed companion.

The existing two-view projection and continuity checks passed with the same test harness. The paired delivery paused at 767, expired at 798 and reopened at 822. The three-view run resumed at 1,454, rejoined West at 9,198 and matched the reference at 9,564 with eight rolls. Both visitors appeared on the outer streets together in 55 of 558 samples.

### Empty margins around the apprentice

On 30 December 2026 two pairs of trials used the same instrumented player and seed 71 on the locked M3 Pro. Both offscreen windows ran muted at 1728 × 1117 and 3440 × 1440. The first pair played the previous movement pages and then the trimmed ones. The second pair reversed that order. Only the apprentice's active sheets changed. All four trials reached tick 7,226 with both visitors seen on East and no fallback. The figures below are process measurements and exclude WindowServer and separate decoder services.

| Measurement | Previous 1 | Trimmed 1 | Trimmed 2 | Previous 2 |
| --- | ---: | ---: | ---: | ---: |
| Seconds active | 120.7 | 120.8 | 120.6 | 120.8 |
| Samples after warm-up | 443 | 443 | 441 | 442 |
| Median active physical footprint, MiB | 281.1 | 254.3 | 254.0 | 281.0 |
| 90th percentile, MiB | 444.6 | 390.5 | 390.4 | 444.5 |
| 99th percentile, MiB | 451.2 | 396.5 | 395.0 | 451.1 |
| Sampled peak RSS, MiB | 466.6 | 412.5 | 410.9 | 466.0 |
| Peak physical footprint through pause, MiB | 478.7 | 407.3 | 407.2 | 478.2 |
| CPU time including startup, seconds | 10.39 | 10.20 | 10.06 | 10.29 |
| CPU after warm-up, share of one core | 8.34% | 8.21% | 8.11% | 8.29% |
| Synchronous pause, ms | 53.5 | 51.2 | 51.9 | 47.6 |
| Physical footprint after five seconds paused, MiB | 90.0 | 152.6 | 89.6 | 87.9 |
| Physical footprint after detachment, MiB | 76.5 | 76.3 | 76.2 | 76.5 |

The median fell by about 27 MiB in both pairs. It remains above the provisional Air target. These samples do not establish power consumption. One trimmed pause had an unusually high physical footprint even though RSS was 102.7 MiB. The second trial and a separate ten-pause comparison did not reproduce that increase. Half a second into each of those shorter pauses the footprint ranged from 83.3 to 90.8 MiB with trimmed pages and 83.1 to 91.0 MiB with the previous ones. Dropping all actors and then both films left 69.1 and 69.2 MiB respectively. The cause of the higher reading remains unknown.

The [row check](../Tools/MotionBorders.swift) restored even the omitted pixels and matched the original premultiplied RGBA data. An independent control forced ten mismatches in two cells, including each outer border. All ten failed at the expected row. The [geometry test](Stage05/MarginTests.swift) checks native scale, pivot distances and restored anchors across animated and held poses. The [Metal comparison](Stage05/MotionPixels.swift) found 211,598 changed pixels among 3,990,319 with any opacity in 171 apprentice pairs. The largest channel difference was 3/255, up from 2/255 with the previous pages. The 420 smith pairs matched exactly. Static model-layer samples cannot measure live frame cadence.

Across 76 pages the build retained 339,186,482 of 427,877,154 source cell pixels, excluding grid padding. Both signed bundles passed the native test suite. Four separate players recovered the same ledger after dismissal, a lost connection and a companion exit. Observed hold ticks were 755, 779, 804 and 860 with four rolls at the forge. Ten two-view starts took 0.44–0.48 seconds to become ready. Median synchronous pause was 13.5 ms and the longest was 61.1 ms. Muted remote windows passed their sizing, movement and dismissal checks. Three projected streets matched the reference through tick 9,560 with eight rolls. Both outer streets had visitors simultaneously in 56 of 562 samples.

The saver passed another 100 [two-stage launches](LiveCycles.swift) in 150.3 seconds, including five size swaps. Sampled active RSS peaked at 396.3 MiB. At 380 ms after dismissal RSS was 114.4 MiB at the first cycle, 127.3 MiB at the last and at most 127.5 MiB. These AppKit windows were offscreen. The installed host still needs a separate run.

### Drawing the calico on demand

The [cell checks](Stage05/GestureSheetTests.swift) covered all 299 calico drawings and rejected a complete grid with one wrong index. Advancing the lookahead from tick 329 to 330 requested only the new Calico movement sheet. Cancelling that load suppressed its callback. A second trial isolated recovery for the damaged sheet against the same valid control. The [timing checks](Stage05/CalicoPageTests.swift) examined 21,600 consecutive ticks across four laps. A returning market held the correct pose while the new sheet loaded. The mirrored return walk resumed 24 ticks into its stride, with all 48 paw keys aligned to the travel animation. The [Metal comparison](Stage05/GesturePixels.swift) matched the original at every one of 1,997,819 pixels with any opacity across 602 calico pairs at 1× and 2×. Three hidden controls changed 4,407 pixels. The smith remained an exact match and the apprentice's largest channel difference remained 3/255.

Two pairs of trials on 30 December 2026 used the same optimised test player, seed 71 and two muted offscreen windows on the M3 Pro. The 1728 × 1117 market and 3440 × 1440 East were active for 120.7 seconds in each run. The order below alternates which version runs first in each pair. The first two minutes included a complete 90-second cat cycle, both walkers on East and 442 samples after warm-up. All four trials reached tick 7,226 or 7,227 without a late cat sheet or a fallback to the original cast.

| Measurement | Single sheet 1 | Three sheets 1 | Three sheets 2 | Single sheet 2 |
| --- | ---: | ---: | ---: | ---: |
| Median active physical footprint, MiB | 254.0 | 233.5 | 232.6 | 254.2 |
| 90th percentile, MiB | 390.5 | 370.6 | 370.0 | 390.2 |
| 99th percentile, MiB | 397.3 | 378.5 | 376.7 | 396.7 |
| Sampled peak RSS, MiB | 412.8 | 390.2 | 389.1 | 411.8 |
| Peak physical footprint through pause, MiB | 407.2 | 387.5 | 386.8 | 407.2 |
| CPU time including startup, seconds | 10.03 | 10.37 | 10.29 | 10.35 |
| CPU after warm-up, share of one core | 8.07% | 8.39% | 8.31% | 8.34% |
| Synchronous pause, ms | 56.8 | 56.0 | 57.9 | 56.5 |
| Physical footprint after five seconds paused, MiB | 92.9 | 94.4 | 93.6 | 92.8 |
| Physical footprint after detachment, MiB | 76.3 | 77.2 | 76.3 | 76.4 |

Splitting the cat's sheet reduced the median by 20.5 and 21.6 MiB. It adds 3.1 MiB to each bundle. CPU time rose in the first pair and fell slightly in the second. The median is below 250 MiB in these two runs, while the 90th percentile is about 370 MiB in both. These are process measurements. They exclude WindowServer and separate decoder services. They do not establish steady memory usage or energy consumption on the baseline Air.

The signed app and saver passed the native suite. With four separate players the writer paused at ticks 753, 777, 801 and 857 after dismissal, a lost connection, companion shutdown and restart. All four had one delivery at the forge. Ten starts took 0.41–0.46 seconds to become ready. Median synchronous pause was 12.5 ms and the longest took 56.3 ms. The projection and muted remote-window tests passed. At zero player volume the market produced 256 ms of nonzero PCM in each sample before pause, after resume and after a natural loop. The two-second hold had no audio tap callbacks.

Three projected streets matched the reference through tick 9,559 with eight rolls delivered. The two outer streets had visitors simultaneously in 56 of 561 samples. The [saver test](LiveCycles.swift) completed 100 paired launches in 149.1 seconds, with five size swaps, four interrupted preparations and no active playback in the preview. Sampled active RSS peaked at 375.9 MiB. At 380 ms after dismissal it was 114.7 MiB after the first launch, 123.8 MiB after the last and at most 124.1 MiB across all launches. The tests ran offscreen. The installed host and audible playback still need a test with both updated components.

### Lost confirmation with both streets playing

On 30 December 2026 at `032d663`, before the repeat request was added, the [paired playback test](LiveInterruptedPlayback.swift) used a temporary SQLite writer, two offscreen AppKit windows and a [private relay](LiveReplyRelay.swift) that withheld the third acknowledgement. The market player stayed at zero volume. Its playhead crossed a new nonzero PCM buffer at least 200 ms beyond the initial sample before the test requested the third pulse. East stayed muted.

In three trials the writer stopped at tick 689, with four rolls on the stool. Both queues emptied and the reader abandoned the reservation 1,106, 1,054 and 1,109 ms after the relay received that reply. Sending the withheld reply after dismissal did not restart either player. After allowing 250 ms to drain, the market tap received no callbacks for two seconds. A replacement owner reopened the same state. Reversing the two starts and playing past the pickup left one delivery at the forge in all three saved villages, at ticks 767, 766 and 763. Each matched an uninterrupted replay up to the same tick.

The last sampled projection before expiry was at tick 726, 37 ticks ahead of the writer. It still had no rolls at the forge. Core Animation can keep a gesture moving between samples. This check establishes the saved result and cannot tell us the exact pose a viewer saw before the interruption. Loss of contact can therefore replay part of a gesture. These tests used simulated host eligibility and did not check speaker output.

### Keeping both screens playing after a lost renewal reply

On 30 December 2026 the [recovery test](LiveRecoveredReply.swift) first reproduced an interruption on the previous transport. Suppressing the third reply stopped the two players even though the writer had accepted that pulse. With the repeat request, the original queues kept playing on the original ticket. The first successful trial held the writer at tick 657 during the repeat and ended with four rolls at the forge at tick 761. When the relay withheld both copies, the writer held at 689 and the last sampled projection was 727. Both players stopped and the village reopened with the tray still waiting. A single pickup was saved by tick 764.

Three optimised runs of the [publisher checks](Stage05/RepeatTests.swift) each sent three requests for the same reply and received exactly one repeat. The expiry and final tick stayed anchored to the accepted pulse. A missing pulse, retired ticket, old number and loss of eligibility could not renew the scene. The [reader checks](Stage05/RenewalTests.swift) verified a single repeat request across two callbacks and the original expiry after a delayed acknowledgement. The tests used private channels. A lost reply cannot always be recovered before the deadline.

The signed rebuild passed the native suite and two further runs of the paired checks. In each, one missing reply was recovered with the owner still at tick 658. Both original queues continued through the pickup and the saved state had one delivery at tick 765. Dropping both copies held the owner at 689 and 690 respectively. Both last sampled projections were at 726 with no rolls at the forge. The players released their queues and abandoned the reservation in 1,100 and 1,113 ms. After a 250 ms drain there were no audio tap callbacks for two seconds. Reopening the two villages produced one saved pickup each, by ticks 757 and 755.

Four fresh AppKit players exercised dismissal, disconnection, companion shutdown and reopening. The writer paused at ticks 754, 779, 806 and 861 with four rolls at the forge throughout. The projection, simulated remote window, three-queue and zero-volume audio checks passed. At 256 ms per sample the market had nonzero PCM before pause, after resume and after rollover. Three streets matched the replay at tick 9,559 with eight rolls delivered. Both outer streets had a visitor in 56 of 560 samples.

The saver loaded in an offscreen host for 100 paired launches over 147.8 seconds, with four interrupted starts, five simulated display swaps and a silent preview. Sampled active RSS peaked at 379.0 MiB. At 380 ms after dismissal RSS was 114.6 MiB on the first run, 126.4 on the last and at most 126.7 across all runs. These checks used the M3 Pro on mains power with the Mac locked. They do not verify speaker output or the updated pair in the installed host.

### Ten minutes at rest with the full cast

On 30 December 2026 the [offscreen village trace](LiveVillage.swift) at `6f5aa67` ran on the locked M3 Pro on mains power. The muted market and East windows measured 1728 × 1117 and 3440 × 1440. In 70.5 seconds the apprentice moved on both streets and the smith visited East. The trace recorded 175 changes in the apprentice’s horizontal position greater than three points. It also saw 66 distinct drawing rectangles at the forge and 164 for the cat. These counts describe the sampled layers, since different sheets can reuse the same rectangle. After warm-up the process used 8.66% of one core. Median physical footprint was 233.3 MiB across 252 samples. Peak sampled RSS was 322.1 MiB. Holding both views took 51.2 ms synchronously.

The [rest check](LiveRest.swift) allowed one second for outstanding work to settle, then requested a single 600-second wait. It resumed after 639.99 seconds. At both checks the village was at tick 4,220 with no pending presentation, both movie positions were identical to their respective starting values and the players were muted and paused. No sampled village layer retained animation keys. Physical footprint fell from 90.7 to 88.5 MiB over the wait and reached 74.1 MiB one second after detachment. The process recorded 0.0132 CPU seconds over the wait, or 0.0021% of one core, with 22 interrupt wakeups and zero package idle wakeups.

The process CPU result was below the [initial resting target](../../PLANS/03-idle-and-energy.md). The test compared the endpoints without polling during the wait. It did not count individual frames or audio callbacks in between. It excluded WindowServer and separate decoder services and did not measure power consumption, a live companion handoff or the baseline Air.

### Thirty minutes across three paired presentations

On 30 December 2026 the [paired test](LiveSoak.swift) used the playback code and resources from `6f5aa67` in one optimised AppKit process on the locked M3 Pro on mains power. A temporary companion writer and two muted offscreen views shared a private channel. The market measured 1728 × 1117 and East measured 3440 × 1440. Starts were 36 ms apart. Each interval used a new writer and a fresh request. Both reopens matched the exact saved village. Each of the three final ledger reads agreed with replay from the original seed of 71.

| First street | Start tick | Stop tick | Rolls at forge | Loops, market / East | Largest clock gap in ticks |
| --- | ---: | ---: | ---: | ---: | ---: |
| Market | 0 | 36,053 | 32 | 13 / 6 | 59 |
| East | 36,053 | 72,086 | 56 | 13 / 7 | 52 |
| Market | 72,086 | 108,142 | 88 | 14 / 7 | 56 |

The [sampler](LiveSoakTrace.swift) compared writer and projection separately with their expected states about once a second. The clock gap compares their last sampled ticks. Each has its own update schedule. It does not measure on-screen lag. At every sample within an interval, each view had the same player and the video layer filled the view. The [movement checks](LiveStreetTrace.swift) saw the apprentice moving on both streets and the smith on East in every interval.

The following figures cover the time after both players became ready. Memory columns give process physical footprint in MiB. CPU is a share of one core.

| Run | Seconds | Samples | CPU | Median | 95th percentile | Sampled maximum | After dismissal |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 600.55 | 586 | 8.30% | 230.7 | 371.7 | 395.1 | 76.8 |
| 2 | 600.28 | 586 | 8.48% | 240.0 | 374.8 | 389.1 | 77.9 |
| 3 | 600.58 | 586 | 8.56% | 237.8 | 373.5 | 391.5 | 79.0 |

The kernel reported a lifetime peak physical footprint of 401.2 MiB. Across the three measured intervals the test process recorded 126,318 interrupt wakeups and 2,825 package idle wakeups. The process included a writer, simulated host callbacks and the test sampler. The host kept each pair of emptied queues until the next launch or exit so it could check detachment. These figures exclude WindowServer and separate decoder services. They do not establish power use, baseline Air performance or the behaviour of the installed host.

A separate [three-street run](LiveStreets.swift) reopened at tick 1,440 during a walk and matched the reference at tick 9,562 with eight rolls at the forge. Both outer streets were occupied in 56 of 559 samples.

The [offline preview](Stage05/Review.swift) sampled 408 market frames and 192 frames on each outer street. All 792 snapshots matched the existing 33-second edit after accounting for the absolute directory of 432 mask references. Each reference resolved to the same filename and all five masks matched byte for byte. FFmpeg decoded the complete silent movie and the exchange still. The edit shows the choreography and does not measure the live presentation rate.

### Installed pair with numbered confirmations

On 30 December 2026 the Stage 05 app and saver from `6f5aa67` ran in the logged-in session on the same M3 Pro. The first attempt ended before admission. On the next launch the 1728 × 1117 market and 3440 × 1440 East street joined one shared request. The initial projection matched the saved village at tick 36,576. The market had sound enabled, East stayed muted and the system output included birdsong. Both Core Media queues reported displayed frames. Dismissal saved tick 38,350.

The next launch at 11:06 AEDT restored that exact tick, job and stock. The two starts were 31 ms apart. Both video queues showed frames, the market produced sound and input stopped both views. The next saved checkpoint was 39,136. Some frame samples were more than 16 ms late, particularly on East, even though the sampled drop counters were zero. This checks two real launches on this setup. It does not establish steady frame cadence or qualify other hardware.

## Remaining checks

Check side-by-side placement on identical monitors, a physical third monitor, Finder dragging and context menus, Spaces, hot-plug, display sleep, battery and heat. The [release gates](../../PLANS/07-delivery.md) still require the baseline Air and Mac mini.

## Panel batching regression · 30 December 2026

macOS can start or withdraw saver windows in separate callbacks. The first change starts a 120 ms [batch](../Playback/PanelBatch.swift). Additional changes share that deadline. Losing the final display invalidates the pending timer.

Two hosted runs failed at different assertions in [the panel test](Stage05/PanelBatchTests.swift). [Stage 05](https://github.com/rob-linton/Stillwick/actions/runs/52643060821) expected the first batch to remain pending. [Stage 06](https://github.com/rob-linton/Stillwick/actions/runs/52676139192) observed an unexpected sequence of requested streets. The original test asked the run loop for 36 ms and 24 ms windows inside the batch. On a busy host, the run loop can return after the deadline. That provides a plausible explanation for both failures. The original test passed locally.

The ordering test now captures real Foundation timers and fires them after the simulated window callbacks. It checks 100 cancelled starts, both orders of arrival, a shared first deadline, a withdrawn panel and the exact sequence of two market-plus-east requests followed by market alone. The reader, publisher, file handoff, acknowledgement and desktop notifications still run normally. A separate test exercises normal delivery through the main run loop. The production delay and run-loop mode are unchanged.

Run `bash Mac/test.sh` after `bash Mac/build.sh` to include both checks. The focused panel executable also runs independently of any installed app. These checks cover callback order and local transport. Test actual display changes and saver dismissal separately in the installed host. They establish no battery or device support claims.
