# Stage 16 checks · The thinking village

31 December 2026 on an Apple M3 Pro with 36 GiB unified memory, macOS 27.3.1, AC power. Local arm64 release builds, the [two pinned Qwen3 conversions](../Language/Models.json) and MLX 0.29.3. These are engineering checks on one machine. They do not establish better social outcomes or a sustainable power level.

## What changed a decision

The [language trial](Stage16/LanguageTrial.swift) uses the same completed CPU rounds, seasonal Metal values and earlier intention for each comparison. A change means that adding the fresh suggestion changed the winning primary label. When a different forecast wins, the model gets no plan record. The meeting itself still has to take place.

| Trial | Completed inferences | Accepted plans | Changed winners | Decode rate | Peak MLX |
| --- | ---: | ---: | ---: | ---: | ---: |
| Seed 71, 8B | 4 | 2 | 0 | 20.6–24.5 tok/s | 4,851 MiB |
| Seed 71, 14B | 4 | 2 | 1 | 12.2–14.0 tok/s | 8,363 MiB |
| Private copy of a Stage 15 village, 14B | 4 | 1 | 1 | 13.9–15.2 tok/s | 8,434 MiB |

The seed 71 trials began with the market and east street, Generations, at the first 06:00. They advanced the village between opportunities. The two histories diverged at the first action. The 14B suggestion changed the decision to a plan for Taro to check in on Flora. The 8B suggestion agreed with the planner’s request for fishing tackle. Each run abstained on tied tea scores. The first test harness assumed a winner for every menu and trapped on this tie. The corrected harness checks the ranker first. The production ranker continues to abstain.

The mature copy supplied up to 463 input tokens. Its four exchanges took 3.565, 3.580, 3.938 and 5.517 seconds in ascending order, excluding a 2.91-second load. The change occurred on the tea invitation. These trials intentionally bypass the idle check and do not wait a real day between choices. Other local jobs ran during some trials. The sample is too small to rank the models. **Automatic** prefers 14B for capacity where supported. Choose 8B for a lower peak.

[The separate Metal comparison](../Village/MetalStrategy.md) changed two of 139 eligible menus in a 30-day replay. A further menu had identical inputs. The GPU evaluated 24,018,944 paths. On 983,040 independently replayed paths across seven appointment hours and four seasons the maximum adjustment error was zero. A repeat recorded 81 µs median and 142 µs p95 command time. Other runs were slower. These path counts are distinct from both CPU futures and the meter’s intention estimates.

## Handoff and display

The [two-process relay](Stage14/PlanningRelay.swift) started a real MLX child on the owner side and sent the decision and readings to a separate projection with two visible streets. The 14B morning trial completed 4,122 futures in 5.90 s while the main run loop sampled 339 times. MLX reported 259 prompt tokens, 30 draft tokens, 13.4 tokens/s and 8,363 MiB peak allocation. Owner and projection agreed on the new intention, and after a reload they agreed on the following hour. The overnight trial completed 8,192 futures and settled the same forecast. Revoking eligibility during CPU search discarded the unfinished result.

The [gallery reconstruction guide](RecreateGallery.md) covers a new recording, measured dial playback and image exports. The [saver and journal gallery](Stage13/FeedLanguageProof.swift) can use an actual recording of these measurements. The test recording belongs to a disposable village. It includes the full simulation snapshot. Keep it outside Git. Inspect the live, last and paused readings, both journal sizes and the Mind plan. A receipt can arrive within a half hour. The [feed tests](Stage13/FeedLocalPlanChecks.swift) check immediate display, duplicate suppression, a cold start and rollover across 25 plans. The smooth needle represents the separate four-season GPU estimate. See [the display guide](../Saver/Feed.md).

### Live meter measurements

Two further [gallery captures](RecreateGallery.md) used 259 prompt tokens and 30 generated draft tokens apiece. The table compares the sample at 28 draft tokens with the completed request after the worker released its cache. Each row is one request on this Mac. Rates are averages over draft generation. Durations include the prompt and final selections.

| Model | Live tok/s | Final tok/s | Total inference | MLX active during draft | MLX active after release | MLX session peak |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen3 14B | 15.6 | 15.5 | 4.51 s | 8,003 MiB | 7,922 MiB | 8,363 MiB |
| Qwen3 8B | 27.9 | 27.9 | 2.48 s | 4,466 MiB | 4,394 MiB | 4,851 MiB |

The 14B capture switched to **Last run** while CPU search continued. The [meter checks](Stage13/FeedModelChecks.swift) cover that transition, prompt processing, inactive states and older recordings with peak memory alone. The [transport checks](Stage15/MeterTests.swift) distinguish a missing measurement from a measured zero and reject an active allocation above the peak. The 14B gallery, journal and dial were checked offscreen.

### Installed meter and playback

The companion and saver ran together in Generations on the built-in 1728 × 1117 point display and the 3440 × 1440 East street. The first launch recovered the existing village and confirmed two meters and one audio source. During that run the GPU command times varied sharply. Over 59 consecutive timed batches, the largest difference between raw target angles was 106°. Replaying those times through the [smoothed dial](../Saver/FeedGPUTrace.swift) reduced the largest target change to 10.6°. This comparison covers targets, before Core Animation interpolates between them. The numerical command time and graph still report individual batches.

On a second launch with smoothing enabled, the owner loaded one Qwen3 14B worker at dawn. A morning request measured 283 input tokens, 13 output tokens, 12.5 tokens/s and 4.17 s elapsed time. Both meters reported visible. Core Media reported one dropped frame on each queue during startup. Samples overlapping inference showed 150 and 144 frames displayed with zero drops. Core Audio attributed the speaker output to the saver process. No listening test was made.

To repeat, back up the village, build and install the [matching pair](../../MAC.md), enable **Local AI Meter** and **AI Meter on Every Display** and start the full saver on AC with the companion open. Check both streets during a watched morning. In Console, filter the subsystem `com.rob-linton.stillwick.saver` for each street’s start and meter visibility. Check the `legacyScreenSaver` process for advancing `recent frames:` counts. A still settings thumbnail does not exercise this path. To check inference separately, compare the displayed readings with the [companion journal](../App/Journal.md#local-ai) or use the [isolated relay](RecreateGallery.md).

## Failure and migration checks

- [ThoughtTests](Stage16/ThoughtTests.swift) ran 100 watched days. It checked 458 menus across five types, 211 public decisions, 728 linked memory references and 316 matching follow-ups. A shared prompt did not disclose private observations. An intention survived a reload and expired after seven watched days.
- [PlanReplay](Stage16/PlanReplay.swift) round-tripped 2,160 combinations at the revision limits. It rejected stale, invalid or repeated responses. It distinguished a new suggestion from a previously saved intention tipping the result. A schema 9 backup retained all prior fields on upgrade. A disposable copy completed 365 daily commits and reloads with 1,607 synthetic plans and a peak 66,839-byte checkpoint. The source bytes stayed unchanged.
- [LanguageFailures](Stage16/LanguageFailures.swift) ran a local stand-in for the child. Nine cases covered invalid startup, malformed JSON, partial and oversized rows, wrong request IDs, unknown choices and intentions, excessive tokens and a timeout. Each retained the CPU choice. Interrupting load and then generation also allowed a clean new session.
- Both model folders passed offline SHA-256 checks for all 19 files. The dedicated arm64 environment matched the pinned dependencies. A subsequent [clean-home rebuild](../Language/README.md#reconstruction-evidence) used verified installer archives, with networking denied, for both model sizes. A second Mac remains to be checked.

## Repeat

After [model setup](../Language/README.md), use the normal build and tests. To include both physical GPU checks and a language run, set the desired model size on AC. The hardware tests deliberately bypass normal input and idle gates. The default tests require neither weights nor a network connection.

```sh
bash Mac/build.sh
STILLWICK_TEST_GPU=1 STILLWICK_TEST_LLM=14 bash Mac/test.sh
```

For optional migration, set `STILLWICK_STAGE15_SNAPSHOT` to an offline backup directory containing `Village.sqlite`. For a separate MLX trial on a disposable copy, set `STILLWICK_TRIAL_COPY` to that directory. Never point these at the working database. Set `STILLWICK_LANGUAGE_PROOF` to an absolute path under Build to capture the relay, then use that file with the [gallery](../Saver/Feed.md).

The engine, two-process tests, native bundle checks and offscreen gallery exercise separate parts of playback. Remaining checks include repeated hot-corner entry on the physical displays, sustained energy, thermal and memory pressure, switching power during inference and testing the low-memory configuration on another Mac.
