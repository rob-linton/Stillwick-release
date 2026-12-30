# Stage 10 · A living economy

On 30 December 2026 the local checks used an Apple M3 Pro with 36 GB of memory, macOS 27.3.1 (26C91), on mains power. The displays reported 1728 × 1117 for the market and 3440 × 1440 for East. Tests ran against disposable villages. The normal app and selected saver stayed on Stage 09. The [release gates](../../PLANS/07-delivery.md) cover other hardware and installed playback separately.

## Watch one morning

Run `bash Mac/build.sh` and `bash Mac/review-economy.sh` on Apple silicon with FFmpeg installed. The [review](Stage10/TradeReview.swift) uses the shared native layers with a two-street village, seed 71, in Generations. Open `Build/Stage10/Review/Market.mp4` or the individual stills beside it. The edit has 2,530 frames at 30 frames per second, 960 × 540, with a continuous copy of the existing daytime ambience. The original full-size films and street art are unchanged. Close-ups skip between appointments. Times below are approximate elapsed times in the edit.

| Film time | What to watch |
| --- | --- |
| 00:00 | The bakery shutter lifts. Two sacks ride on the suspended cart bed. |
| 00:10 | A grower sows a new plot, then cuts the earlier crop. |
| 00:22 | The grain stays aboard when the pin falls. The smith works a replacement at the forge. |
| 00:33 | The baker meets the carrier. The carpenter kneels and fits the new pin. |
| 00:48 | The cart moves again. Follow the grain to the miller’s crank. |
| 01:00 | The tailor stitches a sack. A board, an apron and wedding embroidery follow on the same calendar. |

The review supplies the compiled lunch ranker’s decision at the normal village time. It bypasses the physical idle check for repeatability. Only the companion can request a decision in live play. The [working day](../Village/Trade.md) and [memory comparison](../Village/Help.md) give the exact rules, model inputs, observed differences and limits of this experiment.

## What was exercised

Run `bash Mac/test.sh` after building. The suite checks the signed bundles and packaged media, then covers playback, delivery, family, calendar, weather, sound, local decisions and the following cases.

| Check | Evidence |
| --- | --- |
| [Supply](Stage10/SupplySeasons.swift) | Seven display sets across both calendars. Over 364 watched dates the simulation fitted 92 pins, delivered 514 sacks of flour, replaced 224 stall boards, mended 103 aprons and served 3,640 suppers. Half-hour steps agreed with uninterrupted advancement. |
| [Interrupted work](Stage10/SupplyRecovery.swift) | 36 SQLite reopenings around half-hour transfers. Duplicate commits, a week of rest and a missing display left one correct load. Four Stage 09 reservations settled at their original terms. An empty forge waited for a carrier overnight. |
| [Existing village](../Village/VillageState.swift) | An isolated copy of a Stage 09 save restored 18 residents and 40 memories at tick 270,712. After one watched day in Generations the format 5 save reopened at 313,912 with exact state equality. The backup passed its checksums and the copy passed SQLite integrity checking. |
| [Register](Stage08/RegisterTests.swift) | In the new trading simulation seed 6 no longer produced a departure. Seed 11 reached all 12 event types. Forced exits on both sides of their commits left complete snapshots over 200 years, 74 identities and 505 milestones. |
| [Calendar](Stage08/CalendarTests.swift) | 100 villages × 200 years. The integrated replay covered 99,665 watched days and 1,380,115 gatherings with 16–23 residents. Largest sampled snapshot 19,619 bytes. Death and departure have no dedicated appointment. Memorials are separate. |
| [Journal](Stage09/JournalRepairs.swift) | Compared 76 linked events before and after commits, duplicate saves, reopening and a deliberately missing same-tick row. The screen holds 36 recent trade events. The companion retains 64 linked steps covering multiple repairs. |
| [Cart](Stage10/CartTests.swift) and [jobs](Stage10/ProductionTests.swift) | Every through route covered all 1,800 ticks with the cart on one panel at a time. A single-street check on each painting exercised five cart appointments, seven production jobs, the planter and shutters, holding and releasing the artwork. |
| [Source artwork](../../Motion/production/README.md) | Regenerating the two cart books and seven work books in a scratch directory reproduced the packaged PNGs and JSON byte for byte. The existing `npm --prefix Motion test` checks the original films, footsteps, hands, motion, families and sound. |

## Reproduce the paired replay

The [long comparison](Stage10/HelpCalendar.swift) starts four villages at ordinary pace and eight in Generations. For 360 watched days each, one simulation records the chosen action and the other receives only the decision code. It checks state and receipts at each transition and decodes the saved state every 16 days. Across the 4,320 watched days, 900 lunch choices, 4,274 tea invitations, 264 JSON restorations and 43,200 meals agreed. No meal was missed. These simulations call the rankers directly. The separate [relay](Stage10/HelpRelay.swift) exercises two processes, admission, dismissal and SQLite.

```sh
mkdir -p Build/Stage10
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
  -parse-as-library -whole-module-optimization -O Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
  Mac/Routes/StreetTimes.swift Mac/Village/{,Generations/}*.swift Mac/Transport/*.swift \
  Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift \
  Mac/Tests/Stage10/Help*.swift -o Build/Stage10/HelpCalendar
Build/Stage10/HelpCalendar --calendar
```

## Two-display playback

The [repair probe](LiveEconomy.swift) uses the normal session and an isolated save with seed 71. Run `bash Mac/test-live.sh --economy` with mains power connected. The active windows stay offscreen and both players stay muted. In one run the carpenter raised the pin on East, the test paused at tick 11,522, then resumed on both original players through tick 11,747. The reloaded ledger matched the uninterrupted simulation, including exactly one new pin fitting.

| Observation | Process footprint | CPU time |
| --- | ---: | ---: |
| Working for 2.49 seconds | 424.7 MiB | 0.1309 s, 5.25% of one core including the probe |
| After 5.33 seconds held | 101.3 MiB | 0.0034 s, 0.0632% of one core |
| Rejoined | 413.8 MiB | Unmeasured |

The synchronous pause took 67.3 ms. The lifetime peak was 463.3 MiB. Both movie positions and the village clock held steady. The process registered 18 interrupt wakeups and zero package idle wakeups over the rest sample. The original headless checks also measured 2,851,516 bytes of held sprite pixels and 4,369,024 bytes of cart and shutter stamps at opening time across three streets. Pixel totals exclude layers, paging and video.

These are short process samples during development. Other checks were running. The measurements exclude WindowServer and decoder services. They cannot establish battery drain, system-wide energy or long-session memory stability. Physical battery, thermal pressure, installed hot-corner and multi-machine trials remain open.

The [muted audio probe](LiveAudioFlow.swift) detected decoded market samples before pause, after resuming and across a loop with no callbacks during a two-second hold. The season transition kept both players. The three-queue probe forced a decoder stall and checked recovery and the fallback poster. The continuity checks exercised lost acknowledgements, dismissal and reopening the temporary save.

In the offscreen Metal comparison, the original and compact versions of all 208 smith drawings and 299 calico drawings matched exactly. On the apprentice, 171 samples had a maximum difference of three channel levels. Hidden-actor controls changed the expected pixels. The separate harvest test stopped at tick 816 and held the same drawing for 8.53 seconds. The fruit count rose from three to four on the same two queues.

## Repeat starts

Run `bash Mac/test-live.sh --remote` and `bash Mac/test-live.sh --cycles`. Both tests now sign a disposable copy with a separate preference domain. The real screen saver can keep sound enabled while the probes stay silent. They exercise the saver in an AppKit host with the attached displays’ sizes.

Early trials stopped when a resumed queue reported a playing rate at the saved seek target for the full 150 ms playback sample. A diagnostic run saw the position begin advancing after 0.15–0.36 seconds. A seek can itself produce one jump. The [restart check](LiveCycles.swift) now requires two successive advances from both queues within its original startup deadline, then checks another 150 ms of motion. This changes only the test. A development run also timed out on a simulated display swap. A focused repeat passed 12 launches with six swaps. The tests leave the installed desktop and hot corner untouched.

The release build passed 100 two-screen starts and dismissals in 202 seconds, including five swaps, alternating startup order, late callbacks and a silent preview. Peak observed active RSS was 609.7 MiB. Detached RSS was 121.2 MiB after the first cycle and 141.0 MiB after the last. A separate flour transfer held still for 64 seconds at tick 879. Over the hold the test process used 0.0084 CPU seconds, 0.0131% of one core, with 19 interrupt and zero package idle wakeups. Both queues resumed through tick 963 with one delivery. These observations do not certify an installed hot corner or resolve the cause of the earlier isolated swap timeout.

## Installed handover on the development Mac

After the isolated tests on 30 December, the Stage 10 companion and saver replaced Stage 09 on the same Mac. The upgraded village retained its identity, residents, milestones and Generations setting. On the initial start, Core Media reported 149 and 136 frames displayed with no drops in the sampled interval. Core Audio opened the built-in output and released it on dismissal. A later start through the system host showed 150 and 136 displayed frames with no drops in that sample. Only the saver was driving audio while both streets played. These short checks cover one installed pair and display arrangement. Longer runs, power traces and the other hardware combinations remain open.
