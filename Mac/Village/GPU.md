# How many current intentions could succeed?

The [GPU estimator](GPUIntentions.swift) asks how often the living residents could complete their unfinished intentions over the current season and the next three, under the assumptions of the [personal strategy model](Strategy.md). The estimate gives each open intention equal weight. It never books a visit, advances village time, changes a goal, or enters the save. The result concerns an abstract planning model. A resident in the real village might change their mind, move away or face a different opportunity.

## What the GPU computes

Each open intention gets 4,096 sampled paths per batch. The inputs are its current progress, priority, season, household cushion, the resident's caution and their private expectations of cooperation. The model assumes no additional immediate purchase for an existing intention. A completed intention waiting for overnight reflection is excluded.

For a named partner the mean cooperation propensity is 0.25 plus 0.70 times the resident's estimated trust. Sample it uniformly around that mean, allowing a half-width of up to 0.35 times the remaining uncertainty, reduced symmetrically to stay inside 0.25–0.95. A solo plan keeps the existing 0.85 planning prior. Draw the initial presence of a household reserve according to the share of a two-unit cushion available per person. These are scenario assumptions, not measurements of a real person's reliability.

Each [Metal thread](GPUIntentKernel.swift) solves the four-season choice between pursuing the goal and rebuilding reserves in its sampled circumstances. It uses the same progress steps, seasonal risks, discount and cost of exposure as [MindStrategy](MindStrategy.swift). It then follows that policy forwards, drawing setbacks, progress and the next reserve state. An absorbing fourth milestone counts as a completion. SIMD groups sum completions and return one total per command. This is the completion rate under the model's utility-maximising policy. The model also values conserving household reserves.

Each half-hour revision has its own counter seed. Within a revision, batch indices 0 through 29 address disjoint path numbers for each resident. The [companion](IntentionMeter.swift) accumulates new samples as they arrive. A change of revision starts a new estimate. More samples reduce sampling noise for this snapshot. They cannot remove uncertainty about the model itself.

## Reusing the estimator

The [meter](IntentionMeter.swift) prepares a single estimator and holds it in an immutable reference while the worker and main actor exchange results. The original implementation assigned the returned Swift closure back to the cache on every batch. In a release replay, the call stack grew from 7 frames to 245 over 120 batches. An installed companion later in its session exhausted the thread stack. Without a companion or an independently registered full saver, the remote views stayed on their silent paintings.

The [long-session regression](../Tests/Stage15/MeterTests.swift) drives the same task and actor handoff for 6,000 batches with an injected clock and inexpensive estimator. It checks for one preparation and bounded stack depth. Both debug and release versions passed on the development Mac. This accelerated test checks stack use only. It does not measure energy or replace a long playback trial.

## What the time means

The reading is the latest dedicated compute command's GPU end time minus its GPU start time, in microseconds. Pipeline setup, CPU work, queueing before execution and screen rendering are outside that interval. This measures elapsed execution of one GPU batch. It cannot measure whole-system GPU utilisation, energy or the duration of the separate CPU village planner. The worker can decline a batch when Metal or timestamps are unavailable. No placeholder timing is substituted.

## Opt-in hardware check

Run on external power from the repository root.

```bash
mkdir -p Build/Stage15/GPUTrial
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage15/GPUIntentTests.swift \
    -o Build/Stage15/GPUTrial/Trial
Build/Stage15/GPUTrial/Trial
```

The [test](../Tests/Stage15/GPUIntentTests.swift) uses seed 71 and three streets in Generations. It checks invalid batch indices, distinct batches, exact repetition on the same device, unchanged live input and agreement with an independently evaluated double-precision CPU policy on the same random draws. The test allows two completions of difference per batch for floating-point comparisons at boundaries.

On 31 December 2026 on an M3 Pro running macOS 27.3.1 on AC, the 16-date trial covered all four seasons. Completion totals agreed exactly on each of 16 CPU comparisons comprising 1,138,688 sampled paths in all. The 64 timed batches covered 49,152 to 77,824 paths each. GPU execution took 36 µs at the median, 66 µs at the 95th percentile and 68 µs at the maximum in that run. The corresponding CPU-observed times including submission and waiting were 356 µs at the median and 486 µs at the 95th percentile. The earlier eight-date trial reached 704 µs on one command. These observations are not upper bounds. This isolated check did not measure animation contention, sustained energy use or performance on another Mac.
