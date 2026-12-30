# Stage 12 · Can a plan last until tomorrow?

On 30 December 2026 the [village engine](../Village/MorningPost.md) at [`79679f4`](https://github.com/rob-linton/Stillwick-release/commit/79679f41e4f969287bf09c47d26e7b6455e6c145), [native scenes](../Scenes/Postal.md) at [`f03ca8c`](https://github.com/rob-linton/Stillwick-release/commit/f03ca8c36f96a35a6cbc361dfbab8b3946a61c3f), [journal](../App/Journal.md) at [`ede277d`](https://github.com/rob-linton/Stillwick-release/commit/ede277d545252688574159b6feac4db38e2d570a) and playback checks at [`e2a7406`](https://github.com/rob-linton/Stillwick-release/commit/e2a74063e5e3b68b4a4066993885638c5bdc6f69) ran on a 36 GB Apple M3 Pro with macOS 27.3.1 (26C91), on mains power. The test host used Skygarden at 1728 × 1117 and East at 3440 × 1440. The development builds were isolated from the installed app, saver and live village.

## Reproduce

Run these checks from the repository root on an Apple silicon Mac. Use an isolated checkout for builds when another copy is in use. The replays create temporary stores. The optional upgrade input is a directory containing a **standalone SQLite backup** of a Stage 11 village. The test copies its bytes before opening a writer. Omit the variable for a fresh replay.

```sh
bash Mac/build.sh
env -u STILLWICK_STAGE10_SNAPSHOT -u STILLWICK_STAGE11_SNAPSHOT -u STILLWICK_STAGE12_SNAPSHOT bash Mac/test.sh
```

For the optional upgrade check, set `STILLWICK_STAGE11_SNAPSHOT` to the directory containing the standalone test backup and run `bash Mac/test.sh`. Keep personal saves outside the checkout. Run the following host probes separately on a test Mac. They exercise AppKit and display or audio behaviour.

```sh
bash Mac/test-live.sh --post
bash Mac/test-live.sh --audio-flow
bash Mac/test-live.sh --remote
bash Mac/test-live.sh --cycles
```

The local run split the suites in [test.sh](../test.sh) into parallel groups and used the same test executables and inputs. The real host probes used compiled [LivePlayback](LivePlayback.swift) and a privately identified, locally signed copy of the saver for remote sizing and repeated dismissals. No system volume or lock settings changed.

The [review](../../Motion/post/README.md) needs FFmpeg. The [source checks](../../Motion/post/check.cjs) use the existing Motion dependencies. NumPy is needed only to reproduce the fitted weights.

```sh
bash Mac/review-post.sh
npm --prefix Motion test
node Motion/post/check.cjs
node Motion/foley/bake.cjs --check
python3 -B Mac/Tools/GoalTraining/train.py --check
```

## Decisions and replay

[MorningTests](Stage12/MorningTests.swift) ran six seeded villages for 128 watched days each. Five used Generations and one Village Life. Seven layouts include the two wings with no market and each street on its own. At each half-hour the owner made a single advance and the projection took unequal steps through the same boundary. The tests compared receipts and the full state, including accepted decisions and every delivery. The simulations supplied eligible labels directly on selected days to compare both decision paths. These counts do not estimate the frequency of idle opportunities on a user’s Mac.

| Measurement | Six seeded villages | Upgrade replay |
| --- | ---: | ---: |
| Watched days | 768 | 365 |
| Ranked choices supplied | 403 | 353 |
| Different winner after masking three history inputs | 196 | 171 |
| Completed plans | 696 | 348 |
| Plans closed without completion | 7 | 4 |
| Mail flights | 926 | 427 |
| Flights carrying cargo | 142 | 54 |
| New rods fitted | 60 | 19 |
| Largest sampled daily JSON in bytes | 30,248 | 31,654 |

Each run covered all eight plan kinds and fourteen activities. The paired comparison counts a changed winner only if both rankings had a unique maximum. Affinity, current finances and the set of eligible options stayed fixed. These data do not establish that a person can recognise a motive from the animation.

The [upgrade](Stage12/MorningRecovery.swift) started at tick 816,342 with 21 residents and 17 milestones. It switched pace and layout, committed and reopened the scratch SQLite ledger daily, and ended at tick 16,584,342 with 22 residents and 132 milestones. The supplied file remained byte-identical. A separate 100-village calendar run covered 200 years each, 99,608 watched days, 1,392,837 gatherings and a peak snapshot of 33,063 bytes. Death and departure use their own treatment outside the gathering count. The last daylight hour protects a milestone lesson when the pupil and teacher have had no earlier opening. The remembered-letter counterfactual from Stage 10 still changes the baker’s decision.

The [worker trial](Stage12/MorningWorker.swift) covered permission denied at the start, cancellation, permission revoked before application, a late answer, a tie and a timely answer. The test also settled visits separately from payroll. Repeating the settlement left the accounts identical. [Two processes](Stage12/MorningRelay.swift) shared a real choice, closed and resumed. A separate delayed confirmation made at 06:47 and received at 06:52 selected the same plan at 07:00. The recovery checks reject a missing flight, duplicate letter, reversed itinerary, rolled-back posting and oversized counter. A passenger blocks the next dispatch while the prior bag can still arrive.

## Art, journal and audio

The drawing check compared 8,084 drawings to a fresh render. [PostVisual](Stage12/PostVisualChecks.swift) exercised the real stage at the hands, including a transfer, held poses and released art. The [flight checks](Stage12/SkyTests.swift) covered 56 combinations of layout, direction, load and crop. A cargo crossing used at most 1,688,384 bytes of unique CGImage stamps on one panel. That count excludes video, animation data, the renderer and compositor storage. The [journal](Stage12/JournalChecks.swift) replayed 64 watched days with 55 plans, 23 model choices, 52 completed plans, 20 linked replies, 11 parcels and 73 flights.

[FoleyTests](Stage12/FoleyTests.swift) verified ten street cues, both directions, interleaved and planar buffers, timestamp wrap, seeking and immediate silence. The maximum absolute sample in the isolated letter flight was 0.196 and the cargo flight 0.246 on a scale of 0 to 1. [Audio flow](LiveAudioFlow.swift) observed decoded audio spanning 256 ms before a pause, after resume and after a natural rollover, with no callbacks during a two-second hold. Test volume was zero. This establishes signal flow. Speaker level and the balance of the full soundscape still need listening in the installed host.

## Offscreen playback

[The private cargo probe](LivePost.swift) starts with an actual saved flight. It checks that two muted queues move, holds both past the original landing, checks the frozen positions and clocks, resumes the same players and verifies a single delivery in the reopened store. In the first integration run the host used 3.53% of one core over the initial loading and departure interval. Physical footprint was 508.3 MiB during the crossing and 110.0 MiB at the end of a 21.33-second hold. CPU during that hold was 0.0156% of one core. There were 17 interrupt wakeups and zero package idle wakeups. These short process samples exclude system compositor and decoder work and do not measure whole-machine power.

Two runs of the final optimised host measured 8.17% and 8.57% of one core during the initial cargo interval. Their peak physical footprints through pause were 512.2 and 509.3 MiB. The two 21.33-second holds used 0.0330% and 0.0302% of one core, ending at 110.6 and 110.3 MiB with 20 and 16 interrupt wakeups respectively. Both recorded zero package idle wakeups and both deliveries settled exactly once after resuming. The same final host’s [cart repair](LiveEconomy.swift) took 0.2049 CPU seconds over 2.49 seconds, or 8.24% of one core, and dropped from 445.8 to 104.9 MiB during its short hold. The cart resumed with a single fitted pin. Probe compilation, scheduling, other running applications and the length of the active interval differ between measurements. The earlier [Stage 11 repair](Stories.md) is a historical reference only.

The remote window check recognised both screen sizes, independent moving hair, head, torso and steps, one scroll and silent dismissal. The [repeated launch probe](LiveCycles.swift) completed 100 two-panel starts and dismissals with previews, staggered starts and late callbacks in 199.9 seconds. Peak sampled resident memory was 659.8 MiB during a launch. After detaching it was 123.2 MiB at cycle 1, 144.0 MiB at cycle 50 and 145.7 MiB at cycle 100. These are RSS measurements. They do not use the physical footprint metric above. The test checks bounded growth across 100 cycles. It cannot establish long-term stability.

## Still to observe

Use a matched app and saver after a backup. Check the installed hot corner twice with a running desktop, verify sound by ear and follow one letter across real screen edges. Repeat on a physical third screen, on battery and under thermal pressure. The 8 GB M1 Air, long-duration energy and real loginwindow behaviour remain separate release checks.
