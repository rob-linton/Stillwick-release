# Stage 09 · Seasons, the journal and quiet streets

Local evidence, 30 December 2026. Branch `stage-09/seasons-and-journal`, code `e1851ee`, based on Stage 08 merge `dd026d6`. Mac15,7, Apple M3 Pro with 36 GiB, macOS 27.3.1 (26C91), external power. The two non-overlapping screens reported 1728 × 1117 points and 3440 × 1440 points, with the market on the left and East on the right. Tests used offscreen windows and private databases. The existing Stage 08 installation remained in place.

## Reproduce

Build the companion and saver together with `bash Mac/build.sh`. Run `bash Mac/test.sh` for resource comparisons, signature checks, saver loading and the deterministic tests. For this run the build and tests used a separate project directory under `Build/Stage09` so the currently running app could retain its resources. Use the same source and Motion directory for both hosts.

| Check | Observed result |
| --- | --- |
| [First year](Stage09/SeasonLifeTests.swift), seed 1 | Eleven watched dates through the first return to spring in Generations, 464,400 ticks. Half-hour saves matched uninterrupted playback. Village Life covered all 360 dates, 3,600 portions and no missed suppers. |
| [Night shifts](Stage09/SeasonLifeOvernight.swift) | All four workshop departure cutoffs, loss of an active screen during sleep, the first dawn handover and an old late errand passed. The tests reject an impossible overnight wait. |
| [Memory comparison](Stage09/SeasonLifeRecovery.swift) | On watched day 10, remove just the baker’s account of a lesson the day before. The cottage kept two portions. With the account present the baker gave a loaf, leaving three. Every purse matched. This checks a rule using a personal memory. It does not test the guest ranker. |
| Long replay | 24 admitted hours, 144 restarts, 436 rounds, 1,308 transfers and 12 comparisons through compaction. The integrated calendar run covered 100 seeds × 200 years, 99,682 watched dates and 1,392,949 gatherings. Population ranged from 16 to 23. Death and departure records remain offstage. |
| [Journal](Stage09/JournalTests.swift), seed 6 | The year 13 view included 22 identities and 37 milestones. The longer test retrieved 29 identities and 107 milestones through year 49. Opening a snapshot during a save left the new state recoverable. An unrelated register produced the limited current view. |
| [Scene layers](Stage09/SeasonSceneTests.swift) | All 12 street and season pairings passed placement, pause, seek and resume. The largest current plate plus its unique small stamps was 6,681,856 image bytes on one street. This excludes the movie, cast, lighting, layer objects, transition surfaces and GPU memory. No visible people on any of three streets at half-hour samples from 22:00 to 04:30. |
| [Night mix](Stage09/NightTests.swift) | Planar and interleaved samples agree across the wrap. A missing file, unsupported input, invalid timestamp or silence leaves input samples unchanged. All three review films contain the same stereo audio. |

The upgrade rehearsal used a disposable copy of a Stage 08 backup at tick 114,313 with 18 residents and 29 memories. After one watched day the exact state reopened at tick 157,513. A separate comparison generated 2,304 Stage 08 snapshots using the previous engine, replayed 25 hours across changed screen layouts and compared receipts and state with a split replay. Zero mismatches. A 200-year Stage 08 register retained 73 identities and 504 events.

## Native playback

Run `bash Mac/test-live.sh` with the indicated argument on mains power. The following probes used the same offscreen AppKit host. Measured process CPU is a percentage of one core. Compile and review work was also running on the development Mac. These are short checks, not battery or thermal qualification.

| Argument | Result |
| --- | --- |
| `--seasons` | Both original players continued from autumn through midnight into winter. Presentation positions changed for the leaves and descended for the snow. A pause during the dissolve cleared the animations. Over 5.31 seconds of measured rest the clocks held, the process used 0.0033 CPU seconds and the host reported zero package idle wakeups. Snow resumed. |
| `--pauses` | Ten muted starts and holds. Median synchronous pause 6.9 ms, slowest 71.9 ms at first use. After the tenth hold RSS was 122.6 MiB. |
| `--families` | The two partners and two witnesses changed poses on one street. Median active footprint 538.1 MiB and process CPU 6.32% of a core. Peak footprint 562.5 MiB. At the end of the rest sample footprint was 101.5 MiB. Both clocks stayed still for 8.52 seconds, then the gathering resumed. |
| `--audio-flow` | The test meter observed non-zero market samples before pause, after resume and after the natural loop. Two seconds of measured hold had no meter callbacks. Test volume remained zero. |

The first seasonal pause check expected a visible apprentice in the market at midnight. It now verifies that an off-duty apprentice is hidden with no retained drawing. The ordinary on-duty check still requires a resting drawing.

For the production tap itself, run the following from the repository root. The zero-volume queue test enabled the night layers after muted startup. All three replicas had the mix attached. It observed 114,688 frames before rollover, 32,768 after and no further mixed frames while held.

```sh
mkdir -p Build/Stage09
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -D NIGHT_TEST \
    Mac/Playback/Night*.swift Mac/Tests/Stage09/Night*.swift -o Build/Stage09/NightTest
Build/Stage09/NightTest "$PWD/Motion" live
```

## Installed hot-corner restart

On a mains-powered M3 Pro running macOS 27.3.1 with Generations enabled, the original Stage 09 pair played through `ScreenSaverEngine.app`. After dismissal the hot corner started two remote views without that app. Both views rejected the launch and stayed on the silent paintings.

With the [companion start check](../Playback/SaverActivity.swift) installed, the direct launch received three numbered acknowledgements. Mouse movement released the scene. About 1.4 seconds later, loginwindow registered the hot corner. The same remote service requested a fresh scene for Skygarden (1728 × 1117) and East (3440 × 1440). The companion acknowledged the first pulse without a separate engine. During the short restart the two video queues reported 63 and 52 displayed frames, each with zero drops. Input stopped both views. The saved village continued from tick 227,378 in the shared scene to tick 228,600 on the desktop.

Only Skygarden requested sound on both launches. Core Audio reported output from the saver on the direct launch and from the desktop after the second dismissal. The hot-corner session ended before a separate audio level measurement. This short test does not establish long-run reliability or the ten-minute idle launch.

## Inspect the result

- Run `bash Mac/review-seasons.sh --panel all` with FFmpeg. Each [reel](../../Motion/seasons/README.md) uses an isolated seed 1 village on one street, with a summer night at the end. Each has 900 frames at 30 fps. The separate 45-second listening export follows the market through dusk water, cicadas, crickets and three fish splashes. The films and sound export use review-only gains.
- Use the command at the top of [JournalTests.swift](Stage09/JournalTests.swift) to reproduce the three journal views. Check the [scroll](../../MAC.md#the-village-scroll) against the market and West posters.
- Open checks include repeated and idle starts in the installed host, physical screen changes, audible output on speakers and headphones, long sessions under pressure and battery and energy measurements on the baseline Air.
