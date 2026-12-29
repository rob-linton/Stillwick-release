# Local playback checks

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

Stage 04 has not run in Apple's full-screen host. The two bookmarks are local to their respective hosts. Cross-host handoff, actual compositor frame cadence and energy consumption remain unmeasured.

## Remaining checks

Check side-by-side placement on identical monitors, a physical third monitor, Finder dragging and context menus, Spaces, hot-plug, display sleep, battery and heat. The [release gates](../../PLANS/07-delivery.md) still require the baseline Air and Mac mini.
