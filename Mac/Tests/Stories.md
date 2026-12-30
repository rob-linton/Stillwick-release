# Stage 11 · How far does a favour travel?

On 30 December 2026 the development Mac ran the [household and encounter engine](../Village/Stories.md) at [`b3f0e51`](https://github.com/rob-linton/Stillwick-release/commit/b3f0e51907deeabd27b5d0ef3ecf67b533628aa9), the [native scene work](../../Motion/stories/README.md) at [`634afc8`](https://github.com/rob-linton/Stillwick-release/commit/634afc89b78b7411a4113b89d13a78ca51d7974c) and the [journal](../App/Journal.md) at [`a40f74d`](https://github.com/rob-linton/Stillwick-release/commit/a40f74d6a4a3735d069eb31f7d0465628f3a9e97). The extended pause and upgrade checks are in [`ef1ffea`](https://github.com/rob-linton/Stillwick-release/commit/ef1ffea3c872ffc1fa374c38af75c213ad2878a0). The Mac has an Apple M3 Pro, 36 GB of memory and macOS 27.3.1 (26C91). The playback probes used external power, two offscreen views sized to the attached displays (1728 × 1117 and 3440 × 1440), separate test villages and muted sound. The installed Stage 10 app and saver stayed in place.

## Watch the exchange

In the [three-visit review](../../Motion/stories/README.md), watch Jules take a red parcel to Flora at the market, Flora return the favour on East and Jules give something to Theo on West. Each exchange moves one portion, once. The [review finder](Stage11/StoryVisual.swift) follows recorded event IDs across three streets. It uses the ordinary rules, so the film demonstrates continuity and animation. The model comparison below asks a different question.

The [drawing check](../../Motion/stories/check.cjs) compared 4,136 drawings for 22 costumes against fresh renders. [Native checks](Stage11/StoryVisualChecks.swift) covered 14 kinds of encounter, coordinating adult and child hands, checking the parcel before and after contact and releasing the drawings at rest. The [domestic review](Stage11/DomesticTests.swift) samples 24 hours on each street, including moving curtains and a masked hallway. The [passenger test](Stage11/PassengerTests.swift) checks a real arrival, the return to a still pose, release at the end of the hour and the outbound flight.

The original [early pause check](Stage05/SceneTests.swift) assumed every visible child of a root was an image. It stopped on an empty positioning layer inside a room. The revised check walks the nested layers and masks, verifies full cells and counts their actual image storage. The three streets held 2,851,516 sprite bytes, 4,369,024 shop and cart bytes and 1,914,368 additional scenery bytes in that scene. These figures exclude compositor and decoder costs.

## Compare the same choices

The [on-device decision](../Village/PersonalGoals.swift) ranks available visits. Its eight coefficients come from [16,384 synthetic training pairs](../Tools/StoryTraining/train.py). In each comparison, keep the people, possible visits, pantry, schedule and other seven inputs fixed. Set the prior gift feature to zero for the second ranking only. Count a change when both versions produce a unique winner and those winners differ.

- Across [six seeds](Stage11/SocialTests.swift) with 160 watched days each, 265 of 1,908 ranked choices changed in this test. The villages recorded 241 gifts back to the original giver and 194 gifts to another household linked to an earlier gift. These counts include rule decisions. The largest daily snapshot sampled at 05:00 was 23,416 bytes.
- In a separate [upgrade rehearsal](Stage11/SocialUpgrade.swift), a private Stage 10 SQLite snapshot was copied into temporary storage. Over 365 watched days the simulator alternated calendars and used all seven nonempty street combinations. A second simulation used uneven time steps. Both agreed on the state and receipts at every half hour, including 1,085 encounters of 13 kinds. All 365 reopened saves matched. The largest daily snapshot was 24,573 bytes.
- Of 786 accepted rankings in the rehearsal, 291 had at least one option with a prior gift. Masking that input changed 131 winners and produced 30 ties. A separate long run encountered the remaining kind, a welcome for a newly arrived resident, on calendar day 15,390.

These are paired comparisons of the ranking function. The simulations supply choices directly at eligible times. They do not measure how often a busy Mac admits work or predict what humans would find plausible. Ties use the ordinary schedule in playback. [Field Notes](../App/Journal.md) identifies the source of a decision and shows the retained history. It cannot establish which input caused a particular observed choice.

## Save, stop and reopen

[Recovery checks](Stage11/SocialRecovery.swift) reopened the ledger on both sides of 150 settlements, including three gifts. A missing encounter, an inconsistent date, an incomplete history and a repeated transfer were rejected. [Independent processes](Stage11/SocialRelay.swift) checked that the companion and saver agreed on a visit after dismissal. [The journal check](Stage11/JournalChecks.swift) traced 37 returns and 25 onward gifts, with 63 model decisions and 128 rule decisions in its sample.

[Home accounts](Stage11/HouseTests.swift) were opened either side of supper with old market reservations intact. A successful landing paid the fisher once. Six damaged accounts were rejected. [The long test](Stage11/HouseGenerations.swift) checks a whole meal for every resident at breakfast and supper, each shared home at marriage, inheritance shares and contributions to older relatives. Seed 71 ran for 200 calendar years, or 989 watched days. The test checked 35 joint homes, 32 estates, 1,864 contributions to family members and 1,187 gifts. The largest midnight sample of the household book was 1,564 bytes.

The [population trial](Stage08/LineageTrials.swift) recorded 99,623 milestones over 100 seeds × 200 years. In the separate [integrated calendar](Stage08/CalendarTests.swift), seeds 1–100 ran for 200 years each with Generations enabled. That covered 99,652 watched days, 1,380,707 family appointments and 1,141 unattended counter deliveries without spurious meeting memories. Populations stayed between 17 and 23. The largest sampled snapshot was 25,246 bytes. Deaths and departures have no family procession slot. Funerals have their own appointment and departing passengers use a separate scene. The [register test](Stage08/RegisterTests.swift) includes a controlled departure so the trial always checks both sides of that commit.

## Playback on two displays

A [private copy of the saver](../test-live.sh) passed simulated remote sizing, moving limbs, a single welcome scroll, sound selection and dismissal. [One hundred launch cycles](LiveCycles.swift) took 197.2 seconds and included previews, alternating start order, size changes, late callbacks and dismissal. The highest sampled active RSS was 611.6 MiB. Detached RSS was 122.1 MiB after the first cycle, peaked at 141.0 MiB and finished at 138.5 MiB. These are resident sizes for the test process. The table below uses physical footprint.

| Muted test | Active footprint | End of hold | Pause time | CPU during 5.33 s hold | Interrupt / package idle wakeups |
| --- | ---: | ---: | ---: | ---: | ---: |
| Stage 10 repair | 408.5 MiB | 101.6 MiB | 72.5 ms | 0.0032 s | 19 / 0 |
| Stage 11 repair | 410.6 MiB | 103.7 MiB | 80.8 ms | 0.0034 s | 18 / 0 |
| Stage 11 gift | 310.9 MiB | 99.8 MiB | 71.2 ms | 0.0032 s | 19 / 0 |

The [repair](LiveEconomy.swift) used 0.1418 CPU seconds in 2.51 seconds on Stage 10 and 0.1680 in 2.49 seconds on Stage 11. Other development work was running. These are short process samples with probe overhead. They do not establish a power difference. In both repairs the same players resumed, the carpenter fitted one pin and reopening the ledger reproduced the final state.

The final [gift probe](LiveStories.swift) extended the requested pause to 64 seconds and [checked every nested layer and mask](LiveRest.swift). Both films held their positions and the village clock stayed at tick 16,929 for 68.26 seconds of measured time. During that interval the process used 0.0043 CPU seconds (0.0064% of one core), with 30 interrupt and zero package idle wakeups. Physical footprint was 309.6 MiB before the pause and 98.6 MiB at the end of the hold. The synchronous pause took 70.6 ms. The same two players resumed through tick 17,171. The guest had the parcel and the reopened ledger matched an uninterrupted run with one exchange.

The [audio probe](LiveAudioFlow.swift) found nonzero PCM for 256 ms before pausing, after resuming and after natural rollover. No tap callbacks occurred during the two-second hold. The volume in this probe was zero. The [verification plan](../../PLANS/07-delivery.md) still calls for listening, viewer recognition, installed hot-corner sessions, long power traces and testing on the baseline Air and Mac mini.

## Reproduce

In a separate working copy on Apple silicon, use the [Mac build instructions](../../MAC.md). Check source and release resources together.

```sh
bash Mac/build.sh
bash Mac/test.sh
bash Mac/review-stories.sh
```

For the optional upgrade rehearsal, start with a **standalone SQLite backup** made by Stage 10. Set `STILLWICK_STAGE10_SNAPSHOT` to the directory containing that backup’s `Village.sqlite` when running `bash Mac/test.sh`. The test reads the bytes and creates a private scratch copy. A live database can have outstanding writes in another file. Keep all real saves and local paths out of shared test output.

The drawings need the [Motion dependencies](../../Motion/package.json), training needs Python with NumPy and the review needs FFmpeg. The installed hosts use the bundled results. Run the following extra checks on mains power.

```sh
npm --prefix Motion test
node Motion/stories/check.cjs
python3 -B Mac/Tools/StoryTraining/train.py --check
bash Mac/test-live.sh --stories
bash Mac/test-live.sh --economy
bash Mac/test-live.sh --audio-flow
bash Mac/test-live.sh --remote
bash Mac/test-live.sh --cycles
```

The live tests use an AppKit host. Keep these separate from trying the installed pair. The companion and saver need matching scene versions, and a Stage 10 installation needs its own pre-upgrade backup to reopen the older village.

## Installed pair on 30 December 2026

The installed Stage 11 companion opened a copy of the existing village in place at the saved date in Generations. The 21 residents and 16 milestones carried over. The system saver presented Skygarden at 1728 × 1117 and East at 3440 × 1440. The first run ended after four seconds. On the second, the companion acknowledged the saver’s numbered requests and Core Audio assigned the built-in speakers to the saver. After a drop in one early interval, later samples showed 144 and 150 displayed frames with zero drops. A key press dismissed the saver and the desktop resumed. The first recorded afternoon encounter was a walk by Lina and Theo at the market after the handover. This is one installation and one display arrangement. Long power and other hardware trials remain open.
