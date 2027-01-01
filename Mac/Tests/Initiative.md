# Stage 18 · Following an agreement

[Village rules](../Village/Society.md) · [Journal](../App/Journal.md) · [Three-policy experiment](Research.md) · [Rebuild](../../REBUILD.md)

## Reproduce the checks

From the checkout root, use the Apple silicon toolchain in the rebuild guide. The default tests run in temporary villages. They never start the installed app or saver.

```sh
bash Mac/build.sh
bash Mac/test.sh --bundles-only
bash Mac/Tests/Stage17/check.sh
bash Mac/Tests/Stage18/check.sh --long
bash Mac/Research/run.sh --verify
```

* [DialogueTests](Stage18/DialogueTests.swift) follows a proposal and response through the confirmation codec. It removes the public words in a second copy and requires the same next question, checks invalid lines and compares both saved states after the real reply. It tests load sampling, overlapping attempts and the clock margin at a boundary.
* [SocialTests](Stage18/SocialTests.swift) covers migration, refusal, expiry, delays, invalid histories, appointments, reports and plan progress. Every applied decision also reaches a second clock two seconds late. The default covers ten watched days. `--long` covers 160. These decisions are fixtures.
* For the optional migration rehearsal use [a verified backup](../Recovery/README.md) from Stage 17. Set `STILLWICK_STAGE17_SNAPSHOT` to the backup directory containing `Stillwick/Village.sqlite` on the Stage 18 check. [MigrationTests](Stage17/MigrationTests.swift) opens a private disposable copy. It compares every pre-existing field, advances and commits daily, then checks that the source database bytes are unchanged.
* With FFmpeg installed, `bash Mac/Tests/Stage18/review.sh` follows fixture bookings through the [native renderer](Stage18/MeetingPreview.swift). It checks that host and visitor keep the complete stride count and duration, the visitor is still approaching during the wave, the revived scene has the same cast and the visit is kept at half past. See `Build/Stage18/Meetings/{West,Skygarden,East}.jpg` and `Tea.mp4`. These cropped review clips are silent.

## Follow a real local decision

Connect external power. Use the [pinned local setup](../Language/README.md) for the chosen size. Run one trial at a time with spare capacity. These foreground checks skip the idle wait and do not alter the installed village. Avoid running another copy of the model when comparing timings. Choose a fresh proof path.

```sh
mkdir -p Build/Stage18
export STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py"
STILLWICK_TEST_LLM=14 STILLWICK_SOCIAL_PROOF="$PWD/Build/Stage18/minute.json" \
    bash Mac/Tests/Stage18/check.sh
STILLWICK_SOCIAL_PROOF="$PWD/Build/Stage18/minute.json" bash Mac/Tests/Stage18/review.sh
STILLWICK_TEST_LLM=14 STILLWICK_SOCIAL_NIGHT=1 bash Mac/Tests/Stage18/check.sh
unset STILLWICK_SCRIPT
```

[SocietyTrial](Stage18/SocietyTrial.swift) starts a disposable Generations village with seed 71 on the market and east streets. It loads the model before the minute begins. The owner samples at approximately 425 ms intervals. The target is the first eligible morning proposal, or a 21:00 memory review with the night flag. The proof stores the latest conversation snapshot or the first accepted decision if no conversation occurs. Supply it to the [journal and overlay renderer](../Saver/Feed.md#local-model-gallery). The timed meter movie needs a separate [two-process recording](RecreateGallery.md).

A proof containing an accepted agreement can also produce `Recorded.jpg` and `Recorded.mp4`. The review advances the saved village without new decisions and matches the original promise ID, people and eventual story. A refusal, a proposal without an answer or a missed meeting cannot produce a clip of that agreement. The trial never inserts words or changes the outcome for the camera. To extract the frame at the tea table from a recorded tea visit, run the following after rendering.

```sh
ffmpeg -v error -ss 8.7 -i Build/Stage18/Meetings/Recorded.mp4 -frames:v 1 Build/Stage18/Meetings/Settled.jpg
```

## Observations on 31 December 2026

M3 Pro, 36 GiB, macOS 27.3.1 (26C91), external power. The installed Stage 17 companion was left running. Local compiles and other work shared this Mac during development. The measurements below describe individual trials, not a throughput benchmark.

* Both signed bundles passed the resource and playback smoke tests including loading, preview, callbacks, detachment, posters, soundtrack count, desktop policy, reversed screens, three screens and scroll placement. The offscreen viewer exercised the six Society pages at 820 × 560 and 976 × 708, with saver layouts including 1440 × 900 and 3440 × 1440.
* Additional regression checks covered rejected and missing confirmations, postal deliveries after a display change, the journal, model failures, CPU and Metal forecast agreement, and a 6,000-batch meter run. In the planning relay the owner and projection agreed on 7,068 futures for the morning and 8,192 overnight. These are counts from one timed run.
* A format 11 backup matched field for field after adding the new empty ledger and updating the schema. Thirty daily commits and reloads with 1,438 fixture decisions reached 102,418 bytes at the largest daily checkpoint. The source copy was unchanged.
* The 160-day Generations fixture passed 7,680 half-hour steps, daily reloads and delayed receipt checks. It produced 792 proposals, 130 refusals, 284 kept appointments, 258 broken arrangements, three closures on departure and 2,130 reports. The daily peak was 102,121 bytes. Counts exclude expired and still-open arrangements where applicable. A broken arrangement can be a scheduling conflict. See [the controlled study](Research.md) for the different 30-day and 500-day protocols.
* The Qwen3 14B morning trial loaded in 5.26 seconds. Four requests took 7.108, 7.659, 11.464 and 9.949 seconds. The worker reported 6.9–12.6 generated tokens/s, a peak 8,355 MiB MLX allocation and 60% of the rolling minute in requests. It produced both public turns. Otto invited Taro to tea at 07:15 and Taro accepted at 07:45. Replaying the recorded agreement reached the market the following watched day at 08:00. Both participants and the kept outcome matched after reloading.
* With the same seed starting at 21:00, Qwen3 14B reviewed memories for four residents. The four calls took 11.337, 10.191, 11.252 and 11.255 seconds, with 73% active time and a peak 8,375 MiB allocation. No public sentences or appointments were produced.
* In a separate two-process gallery capture the companion and the saver projection agreed on the resident decision and social ledger. The test recorded 27 performance packets. Qwen3 14B produced 62 tokens at 12.2 tokens/s in an 8.962 second request. The response carried a typed invitation without a public sentence. The [two-day local study](Research.md#recorded-stage-18-local-comparison) also completed with real inference in both active policies.
* A busy machine can reduce the number of requests or prevent a public sentence from arriving. The owner can retain a validated action without any quote. The 70–85% request-time aim is experimental. MLX allocation, elapsed request time, GPU forecast kernel time and total system power are different quantities.

The previews use test villages. Installing this pair into the live account, observing both physical displays and checking live sound, sustained energy, battery transitions and fanless Mac behaviour are separate checks.

## Installed Stage 18, 31 December 2026

The signed pair replaced Stage 17 in the same login session on the M3 Pro. The companion kept the village identity and seed, advanced in Generations and wrote format 12. The installed saver played Skygarden at 1728 × 1117 and East at 3440 × 1440. Core Media reported presented frames on both queues after looping and audio buffers on the market mix. Both streets showed the AI meter. This confirms routing and frame presentation. It does not measure perceived volume or sustained power.

The installed 14B worker reviewed memories at night and accepted a food-sharing arrangement in daylight. A later check found five kept agreements, five deferred and four broken. In one case five deferrals preceded a sixth blocked attempt and closure. The ledger did not retain the reason for each block. One earlier public line also failed to convey the recorded offer. These observations motivate tests for explanations, negotiation and speech consistency.
