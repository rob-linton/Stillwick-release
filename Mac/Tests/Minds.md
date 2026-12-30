# Stage 15 · Do individual memories change a village?

[Personal history](../Village/Cognition.md) · [Four-season policy](../Village/Strategy.md) · [Overnight forecast](../Village/Outlook.md) · [Hardware comparison](RankBenchmark.md)

31 December 2026. Apple M3 Pro, 36 GB, macOS 27.3.1 (26C91), external power, native arm64. The numerical experiments use optimised Swift. They measure model behaviour and compute time. There were no human observers rating the plausibility of the decisions.

## Hold the choices fixed

The [paired test](Stage15/StrategyTests.swift) used 30 watched days with three streets, seed 71, Generations and an ordinary schedule. The personal assessment changed **34 of 140** recommendations with the same legal actions and simulated outcomes. Dropping only the seasonal planning term changed five winners. Dropping only the experience term changed fourteen. The comparisons overlap. See the [breakdown by time](../Village/Strategy.md#local-observations).

## Let the villages diverge

On external power, run from the repository root. The [review](../review-stage15.sh) compiles a temporary executable and never opens a live save. The default is 30 days for seed 71. The longer comparison used these commands.

```bash
for seed in 71 1 42 2718 99991; do
    bash Mac/review-stage15.sh 1000 "$seed" paired
done
bash Mac/review-stage15.sh 2 71 timed
```

[ResearchReplay](Stage15/ResearchReplay.swift) starts each pair from the same initial state in Generations with the market and East visible. Both arms keep personal records, forecast contact with 12 paths per night and compare one complete round of detailed consequences at each eligible daytime choice. In the collective arm only the trained preference and shared outcome score determine the winner. The individual arm adds the personal assessment, including its corrections for private information and any reminder from overnight. The first changed choice can alter the next menu. Only the preceding fixed comparison isolates changes on identical histories.

Each row spans 1,000 watched days per arm. In each cell the collective policy comes first, then the individual one. A gift and a repayment are separate kinds of encounters. Relief counts emergency portions issued by the [household ledger](../Village/HouseProvision.swift).

| Seed | Gifts | Repayments | Emergency portions | Fulfilled postal plans |
| ---: | ---: | ---: | ---: | ---: |
| 71 | 923 → 688 | 471 → 547 | 534 → 669 | 800 → 785 |
| 1 | 889 → 646 | 449 → 722 | 490 → 682 | 789 → 795 |
| 42 | 924 → 665 | 413 → 532 | 609 → 773 | 797 → 774 |
| 2718 | 897 → 649 | 411 → 697 | 634 → 687 | 790 → 794 |
| 99991 | 921 → 689 | 504 → 621 | 422 → 548 | 785 → 791 |
| **Total** | **4,554 → 3,337** | **2,248 → 3,119** | **2,689 → 3,359** | **3,961 → 3,939** |

In all five pairs the individual policy produced more repayments, fewer gifts and more emergency portions. The [19:30 measurement](Stage15/ResearchMeasures.swift) sums the positive gap between each household's membership and portions on hand. The gap rose from 17,819 of 105,081 person-evenings (16.96%) to 20,709 of 105,442 (19.64%). This measures a shortfall in stores. Emergency orders can still keep someone fed. The effect on fulfilled postal plans varied by seed.

Across the five seeds, 2,341 of 20,352 collective choices and 5,771 of 20,805 individual choices differed from the direct ranking on their own state. Each branch completed about 250,000 simulated paths in total. The largest nightly JSON snapshot was 65,969 bytes. Every measured night included an encode, decode, equality and validity check. Path counts include coincident trajectories. They measure completed work.

## Check expectations against encounters

Only an encounter with an eligible contact after forecasting can earn a positive match. The test excludes midnight meetings from the question. The counter at 23:30 checks the resident’s own forecast against the dated relationship register. The first partial day precedes the first overnight forecast. The final forecast is still open at the end of the run.

| Resident-level outcomes | Collective | Individual |
| --- | ---: | ---: |
| Predicted contact | 38,883 | 38,915 |
| Observed contact | 39,946 | 41,912 |
| Correct positive | 38,343 | 38,239 |
| Correct overall | 102,848 / 104,991 | 101,003 / 105,352 |
| Agreement | 97.96% | 95.87% |
| Always predict no contact on the same outcomes | 61.95% | 60.22% |

An unlikely meeting can become more attractive because of the forecast. Both the question and the answer depend on existing schedules, shared rules and the resident's previous contacts. The figures describe agreement inside that simulation. They do not demonstrate general social prediction, the benefit of reminders alone or improved welfare. The comparisons use a small fixed search budget and five seeds. Timed playback can reach other decisions.

## How hard did this Mac work?

The two-day timed trial used the [live search limits](../Village/Foresight.md#how-much-work-runs) per batch. All accelerated runs bypass host activity and the rolling minute allowance. The timed run finished **89,651 paths** for nine daytime choices and two overnight forecasts. Median search time was 3.076 seconds. The longest was 5.5002 seconds including cleanup.

On the already compiled executable, `/usr/bin/time -l` reported 35.94 seconds elapsed, 282.15 seconds of user CPU, 1.61 seconds of system CPU and 10,207,232 bytes maximum resident set size. That averages 7.90 CPU cores for the accelerated trial. This process had no renderer, movies or sound. Exclude compilation when comparing these measurements. The [separate scoring experiment](RankBenchmark.md) compared the CPU and Metal on 256 menus. The small batches favoured CPU execution on this Mac.

## Persistence, transport and playback

Run `bash Mac/build.sh` and `bash Mac/test.sh` on Apple silicon. To include the upgrade exercise set `STILLWICK_STAGE14_SNAPSHOT` to the directory holding a complete standalone SQLite backup named `Village.sqlite`. The [upgrade test](Stage15/OutlookTests.swift) opens a temporary copy. Never copy just the main file from a running SQLite session. Use SQLite's online backup facility.

- A private format 8 backup reopened with its existing register and empty personal observations. Over 365 further watched days the test rotated seven display layouts, ran nightly predictions and committed and restored each day. The family date advanced from 1,620 to 28,575 and the event counter from 26 to 201. Peak sampled JSON was 62,943 bytes. The input backup stayed byte-identical.
- The [core test](Stage15/MindCoreTests.swift) covered 180 days, eight new residents, 18 mourning memories, 217 witnessed gifts and 11 kinds of retained experience. Separate checks cover correction after a surprise, learning from practice, forgetting, goal progress and a change of trade.
- The [two-process trial](Stage14/PlanningRelay.swift) used a private channel, temporary ledger, simulated admission and real worker. The owner and projection agreed on a morning plan after 3,744 paths in 5.500 seconds, then on an overnight forecast after 8,192 paths in 2.112 seconds in a separate run. They agreed again at settlement. Withdrawal of permission during a separate search drained the worker in 18 ms. These times include competition from other builds.
- The [journal replay](../Saver/Feed.md#replay-offscreen) caught 155 decisions, 219 state changes and 153 mind updates. The overnight layout shows a measured search of 8,192 paths in 2.03 seconds. The static poster is for placement. Compact and catch-up renders were byte-identical. The test detached the reader and saw no further callbacks.
- [Continuity](LiveContinuity.swift) and [projection](LiveProjection.swift) passed with two muted offscreen streets, a private SQLite directory and test notifications. The owner paused at tick 766 with one delivery. Three paired starts, a lost reply, a dropped pair of replies, delayed acknowledgements, removal of a street and reopening the ledger preserved the single delivery. Run `bash Mac/test-live.sh --continuity` and `bash Mac/test-live.sh --projection` after building.

The local checks used separately built and signed Stage 15 bundles with the revised scroll and reused unchanged media. Selected engine, migration, rendering, power-policy and transport suites ran independently. The full build and test scripts were not run end to end. A live Stage 15 installation, sound on physical displays, hot-corner restart, sustained playback energy, thermal response and the 8 GB Air release gate remain unverified.
