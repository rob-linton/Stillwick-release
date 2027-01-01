# Stage 13 checks

Run `bash Mac/build.sh` and `bash Mac/test.sh` from the checkout on Apple silicon. The ordinary checks use private registers and the built bundles. For the optional migration replay, point `STILLWICK_STAGE12_SNAPSHOT` at a directory containing a **standalone** Stage 12 backup named `Village.sqlite`. The test copies the file into a private temporary directory before opening a writer. Keep a matching backup before running a new companion on a real village.

## Watch without installing

After building, run `bash Mac/review-stage13.sh` with FFmpeg installed. Open `Build/Stage13/Review.html` for both films and the journal and saver layouts. The gallery works offline. Choosing a film does not start playback until you press play.

| Review | What to look for |
| --- | --- |
| [Live, Places and saver strip](../Saver/Feed.md#replay-offscreen) | The page follows new entries. Hold it and let a whole page go by. Follow again. The compact page after catch-up matches a fresh opening. The saver examples use poster art to check margins on different screen sizes. |
| `bash Mac/review-places.sh` | The [replay](Stage13/CraftShots.swift) chooses fourteen six-second excerpts and emits stills and `Build/Stage13/Review/Workshop.mp4`. The film isolates the hand sounds and any passing postal ship. It needs FFmpeg. |
| [Landmarks and wildlife](../Scenes/Places.md) | Inspect each street with all eight sites. The short silent film isolates the moving details, clock, growth and dusk light. |
| `bash Mac/test-live.sh --places` | On mains power, muted offscreen players at the connected display sizes cross one real work settlement after a pause. The test uses an isolated owner, checks both queues and reopens its ledger after dismissal. |
| `bash Mac/test-live.sh --cycles` | Exercise 100 full starts and dismissals, early interruption, previews, display changes and late callbacks. The test waits for two input-free seconds with players detached before launching. Input dismisses the real saver even in an offscreen host. Only complete launches count. |

## Replay evidence

These observations are from a development Mac with Apple silicon. They describe fixed trials, not resource targets.

- [Project tests](Stage13/CivicTests.swift) ran seed 71 for 250 watched days in Generations for one, two and three streets. Each run included all eight completed, visited and maintained places, 17 shared bench visits and 29 paid parcel deliveries used at sites. Duplicate settlement attempts preserved state. The matching [migration replay](Stage13/CivicRecovery.swift) reopened a copy of a Stage 12 village once a day for 365 days across seven layouts. All eight places were built. The source bytes matched afterwards.
- Each of those three seed 71 runs had the same 80 unique ranked choices. Removing the four attachment features gave 76 unique alternatives and four ties. Of the 76 comparable menus, 32 winners changed. These are repeated layouts of one seed. The comparison retains the recent-visit penalty and does not measure players’ perception. The [two-process check](Stage13/CivicRelay.swift) also passed the choice through the real worker, projection and saved register.
- The [calendar test](Stage08/CalendarTests.swift) followed 100 simulated villages for 200 family years each. It covered 99,655 watched dates and 1,393,724 appointments. Populations ranged from 16 to 23. The peak sampled JSON was 37,274 bytes against the 65,536-byte transfer limit.
- [Live delivery](Stage13/FeedOwner.swift) reported 16 changes across 1,440 half-second owner samples in the first day and no callbacks after detaching. [Layout checks](Stage13/FeedChecks.swift) cover placement, re-offered entries, stale entries and expiry.
- [Drawings](../../Motion/places/README.md) cover 10,850 cells. The [native check](Stage13/CraftChecks.swift) covers 41 appointment combinations including a seated pair and the lantern handoff. The [landmark check](Stage13/LandmarkTests.swift) exercises all seasons and street geometries. [Sound checks](Stage13/SoundChecks.swift) exercise 13 work and visit cues through the real tap, with matching planar and interleaved samples, stereo panning and immediate silence.
- The largest new character page holds about 48.4 MiB of RGBA pixels. At ten sampled village hours on a summer street with all eight sites, the distinct decoded landmark images occupied 5.25–5.56 MiB. Neither figure includes the compositor or total process memory. The resting cell files are indexed on disk. Their file size is not a measurement of active memory.

## Repeating the earlier decisions

On 30 December 2026 the Stage 13 release checks repeated the earlier ranking experiments on an Apple M3 Pro with macOS 27.3.1. The tests used the [Stage 13 simulation](https://github.com/rob-linton/Stillwick-release/commit/813cd94fb62a15a9827526830803ff59b10b965a) and the commands for the two suites in [Mac/test.sh](../test.sh). The runs used disposable state with no upgrade snapshots.

| Check | Inputs | Stage 13 observations |
| --- | --- | --- |
| [Visits](Stage11/SocialTests.swift) | Seeds 1 through 6, 160 watched days each | Masking prior gifts changed 251 of 1,948 ranked choices. The villages recorded 213 returned gifts and 185 passed on. |
| [Morning plans](Stage12/MorningTests.swift) | Seeds 71, 11, 137, 9, 3 and 129, 128 watched days each | Masking memory changed 146 of 349 rankings. There were 583 fulfilled plans, 777 flights and 122 cargo flights. |

Each test ranks the same options a second time with selected memory features removed. A change counts when that second ranking produces a different winner. The village advances using the original decision. This isolates one decision within a given history. It does not replay the whole village without memories. The [original visit study](Stories.md#compare-the-same-choices) and [original plan study](MorningPost.md#decisions-and-replay) used earlier simulations in which different choices arose.

## Local decision timing

The [banner checks](Stage13/FeedChangeChecks.swift) compare a tea choice and the directed affinity change with the underlying register. They exercise a delayed confirmation and a duplicate in a second projection, reject missing baselines and check that rules alone produce no AI cards across one, two and three streets. The gallery shows two consecutive cards from the replay.

The [journal replay](Stage13/FeedTiming.swift) advances a temporary two-street village in Generations through 30 days. It admits scheduled work without waiting for the Mac to be idle. It still uses the real detached worker, validation and acceptance path. For a release comparison use the [offscreen command](../Saver/Feed.md#replay-offscreen) with `-O`. The gallery reads the final measurement from that run.

One optimized replay on an M3 Pro with 36 GB of memory, macOS 27.3.1, accepted 132 decisions. The median was 3 µs, the mean was 4 µs and the 95th percentile was 10 µs. Percentiles use the rounded readings. The interval covers the ranking call, including a second comparison when one applies. It excludes building the menu, waiting for a worker, committing a choice, saving the village and drawing the frame. These numbers describe one replay. They do not measure energy or predict the time until a villager acts.

The [morning tests](Stage12/MorningWorker.swift) check that only accepted work contributes. The [two-process test](Stage13/CivicRelay.swift) compares the displayed reading with the owner’s value and reopens the village after dismissal. [Renewal tests](Stage05/RenewalTests.swift) check that timing messages cannot grant playback, replace newer measurements or renew a presentation. The optional local message carries the rounded last duration, the rolling minute of ranking work and availability. A lost timing message can leave the prior reading until the next change or launch.

## Two-display offscreen trial

The host used a 1728 × 1117 Skygarden view and a 3440 × 1440 East view on mains power. A private saver copy used its own preference domain. An initial launch stopped on input. A later launch advanced both queues, displayed a single welcome scroll and dismissed cleanly. All of these checks used muted players.

- [Construction](LivePlaces.swift) paused the village clock at tick 130,184 with two of three steps complete on East. Across 8.11 seconds both players and the village clock stayed still, with 0.0045 CPU seconds in the host and zero package idle wakeups attributed to that process. After resume one completion was saved. The host’s lifetime physical footprint peaked at 328.3 MiB.
- [Cargo](LivePost.swift) held a flight from East to Skygarden at tick 56,659 for 21.33 seconds and recorded one arrival after resuming. Its host peaked at 513.3 MiB. These are individual samples with different active artwork. CPU time during a hold is not a battery-life estimate.

## Hardware follow-up

Use a backed-up village with a matching installed pair to check a full saver launch, hot-corner re-entry, speaker balance, and the transition back to desktop playback. Check legibility with one, two and three physical displays and a changed primary display. Compare battery, thermal behaviour and package power on target hardware, including an 8 GB Air. Offscreen window tests and PCM checks cannot measure these.
