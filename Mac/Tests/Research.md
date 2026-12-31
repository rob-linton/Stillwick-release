# Stage 18 · Comparing synthetic villages

Do the same starting neighbours form different relationships when they can initiate a plan, accept it and follow through? The [standalone experiment](../Research/CompareVillages.swift) uses the village engine from this checkout. It creates a fresh village in memory for each seed, then starts each policy from a copy of that village. The app, saver and personal database stay outside this experiment.

## Reproduce a run

Use Apple silicon, macOS 15 or later and the Swift toolchain described in [Rebuild](../../REBUILD.md). Run from the repository root. The [launcher](../Research/run.sh) builds into a temporary directory and removes it on exit. The default comparison uses no model, downloads, GPU jobs or saved village.

```sh
bash Mac/Research/run.sh --verify
bash Mac/Research/run.sh --days 3 --seeds 71 --verify --json > /tmp/stillwick-trial.json
```

The default run covers 30 watched days for each of seeds 71, 142 and 213. Choose 1–1,000 days and 1–16 distinct positive decimal seeds. The quick three-day example exercises all arms. Every run checks small known graphs, gift returns, a rivalry, entropy and inequality, then checks village validity after decisions and half-hour settlements. Each kept agreement must match a settled story by people, activity and tick. Open plus closed agreements must equal proposals.

`--verify` runs each arm twice. One run is uninterrupted. The second encodes, checks the save size, decodes and continues from the decoded state after every watched day. The two runs must have identical final states and measures. A check failure exits with an error. JSON contains aggregated counts and excludes dialogue, private memories and resident IDs.

## What changes

All arms use **Generations**, with the market and east streets visible. A watched day spans 48 half-hour slots from 06:00 to 06:00. At midnight the biographical calendar can skip to a milestone or season. Compare equal watched intervals and check the final biographical day (`familyDay`) in JSON.

| Policy | Decisions |
| --- | --- |
| `rules` | The ordinary timetable, fallback choices and settlements run without the optional planner. |
| `reflections` | A Stage 17-style control uses ranked appointment menus and the resident reflection queue, including shared experiences and replies. Proactive invitations, public lines and the Stage 18 social ledger are disabled. |
| `society` | The same schedule admits initiatives, responses, plans, reports and commitments with actual settlement outcomes. |

The [replay](../Research/Replay.swift) samples one minute into each half-hour. It reserves planning slots, including the overnight outlook slot, then asks for the highest-priority eligible reflection in other slots. Both active arms rank available appointments using menu preferences and personal adjustments. A tie within 1e−10 keeps the direct choice. The controlled protocol omits time-limited searches, seasonal forecasts, MLX appointment rankings and Metal comparisons. Both active policies use the current reply options, including a separate choice to postpone. The reflection control does not book that choice. The controls use current source and cannot reproduce every historical build or live scheduling delay.

Long runs use [indexed fixture responses](../Research/StudyResponses.swift). The world seed and half-hour revision seed a separate generator. Its first two draws choose a legal response and an aim. Skipping a turn in one arm leaves later draws aligned. The arms can have different menus, eligible residents and settlement times. Receipts use a valid model identifier internally to exercise the same validation as live decisions and stay in memory. These fixtures measure the mechanics of the policies. They provide no evidence of Qwen's quality or preferences.

## Optional short MLX run

Follow the pinned [local model recipe](../Language/README.md) for the chosen size. Quit the companion first to avoid loading two copies. Plug in the Mac.

```sh
bash Mac/Research/run.sh --mlx 14 --days 2 --seeds 71 --requests 2
```

Use `--mlx 8` for the smaller installation. This foreground experiment skips the live idle wait. Power, motion settings, heat, memory pressure and load can veto it. The [rolling allowance](../Village/PlanningHeadroom.swift) applies across arms and seeds. Waiting for headroom leaves the village clock unchanged. The local worker must load and finish all requested turns, or the run fails without substituting fixture results. Each active arm asks for the first eligible conversation in a free slot until it has accepted the specified number of turns. The default is two per active arm per seed. Increase the days if there are too few opportunities. The Stage 17-style arm sends no public dialogue cue. The Stage 18 arm may retain a checked line. The report counts accepted lines, generated tokens and inference milliseconds, with the latter available in JSON. Model budgets adapt to measured speed. Run order, warm caches and load can affect results, so `--verify` applies only to fixtures. A two-turn trial checks integration and gives little evidence about long-term outcomes.

### Recorded local comparison

On 31 December 2026 the M3 Pro (36 GiB, macOS 27.3.1) completed a two-day Qwen3 14B trial with seed 71 and two requests per active arm. The first attempt stopped under load and reported no comparison. The retry ran with other apps open, including the installed companion. The reflection arm produced 107 tokens in 20,740 ms across a shared encounter and a reply. The society arm produced 46 tokens in 15,568 ms across an initiative and response. It retained two public lines. The commitment was deferred twice, scheduled and kept. These four calls exercise the protocol. Differences in context, timing and chosen actions make them unsuitable for comparing throughput or social outcomes.

## Reading the measures

* Re-ranking compares the direct and personally adjusted choices on each appointment menu. **Changed by ledger** counts a different winner when subtracting only the current additive social score. The people, menu and history stay fixed. This comparison isolates the immediate score's effect on a booking. Earlier meetings and promises can already have changed which options exist.
* [Social network](../Research/NetworkMeasures.swift) samples living grown residents at the end of each watched day. A tie needs at least two recorded dates and affinity of at least 15 in both directions. This shared definition includes family ties. Isolation counts adult-days without such a tie. Retention counts yesterday's ties still present among pairs whose members remain in the adult register. Clustering is the fraction of connected triples that close, summed across days. A triangle closes one triple at each of its three centres.
* [Settled stories](../Research/SettlementMeasures.swift) count distinct unordered two-person pairs, plus the Shannon entropy in bits of all completed story kinds, including group events. The rivalry measure counts a later non-rivalry story for the same two people within seven watched days. It does not establish forgiveness.
* Gift reciprocity counts actual portion gifts in the reverse direction within seven watched days, divided by all gifts. One gift can close at most one earlier gift. Both gift and rivalry measures track only the most recent open event per pair. Events near the end have less time to resolve.
* Household cash inequality uses the final Gini coefficient of equal per-person claims on each household's coins. It excludes the common fund. Emergency portions accumulate over the whole run.
* [Social ledger](../Research/SocietyMeasures.swift) counts transitions as they occur. Kept commitments are divided by kept plus broken commitments. Declines, deferrals and departures have separate counts in JSON. Several deferrals can belong to one proposal. Completed goals count each plan when it reaches 100% progress, split by horizon in JSON. A retold report has a sender different from its original witness. Delay runs from the witnessed event to each transmission. Mean reliability uses retained directional opinions at the end. JSON separates end-of-run records from cumulative transitions, which survive eviction from bounded histories.

A dash means an unavailable measure or a zero denominator. Paired differences describe these particular runs. More meetings create more chances to record a gift or conflict. Comparing three seeds cannot establish that a policy is better or that simulated relationships predict human behaviour.

## Stage 18 fixture results

The 30-day run above gave the same JSON across separate launches on this Mac. Each cell for pairs, isolation and returned gifts is ordered **rules / reflections / society**. The last two columns use only the society arm.

| Seed | Distinct pairs | Isolated adult-days out of 480 | Returned gifts | Menus changed by ledger | Kept out of kept or broken |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 71 | 34 / 24 / 39 | 46 / 33 / 36 | 10 / 12 / 15 | 13 of 134 | 39 of 63 |
| 142 | 30 / 27 / 28 | 36 / 42 / 39 | 11 / 15 / 29 | 13 of 136 | 39 of 66 |
| 213 | 29 / 25 / 32 | 36 / 34 / 34 | 9 / 21 / 21 | 18 of 148 | 43 of 65 |

Across these seeds, the society arm reached more distinct pairs than the reflection control in each village. The two arms each totalled 109 isolated adult-days. A wider set of pairings did not consistently reach isolated residents. The society arm logged 309 proposals, 121 kept commitments, 73 broken commitments and 18 retellings among 785 report transmissions. These are outcomes under seeded choices. A fresh MLX run has a different protocol and should be reported separately.

For a persistence check, `bash Mac/Research/run.sh --days 500 --seeds 71 --verify` also matched uninterrupted and daily reloaded states for all three arms. In this longer sample the society arm used 453 emergency portions against 542 in the reflection control. Its final cash Gini was higher (0.515 against 0.323) and its story diversity lower (3.049 against 3.409 bits). Track both distribution and event mix when changing policy. This single seed leaves the cause of those differences open.
