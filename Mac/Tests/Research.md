# Comparing synthetic villages

[Stage 23 inquiry comparison](#stage-23--what-changes-when-residents-review-decisions) · [Stage 22 compromise comparison](#stage-22--can-a-compromise-help) · [Stage 21 governance comparison](#stage-21--who-sets-the-rules) · [Stage 20 project comparison](#stage-20--what-does-collective-planning-change) · [Stage 19 local model check](#stage-19-local-model-check)

## Stage 19

Do the same starting neighbours form different relationships when they can initiate a plan, accept it and follow through? What changes once their [values and relationships](../Village/Learning.md) adapt to the outcome and they can negotiate again after a delay? The [standalone experiment](../Research/CompareVillages.swift) uses the village engine from this checkout. It creates a fresh village in memory for each seed, then starts each policy from a copy of that village. The app, saver and personal database stay outside this experiment.

## Reproduce a run

Use Apple silicon, macOS 15 or later and the Swift toolchain described in [Rebuild](../../REBUILD.md). Run from the repository root. The [launcher](../Research/run.sh) builds into a temporary directory and removes it on exit. The default comparison uses no model, downloads, GPU jobs or saved village.

```sh
bash Mac/Research/run.sh --verify
bash Mac/Research/run.sh --days 3 --seeds 71 --verify --json > /tmp/stillwick-trial.json
```

The default run covers 30 watched days for each of seeds 71, 142 and 213. Choose 1–1,000 days and 1–16 distinct positive decimal seeds. The quick three-day example exercises all arms. Every run checks small known graphs, gift returns, a rivalry, entropy, inequality, a prolonged household shortage and a recovery, then checks village validity after decisions and half-hour settlements. Each kept agreement must match a settled story by people, activity and tick. Open plus closed agreements must equal proposals.

`--verify` runs each arm twice. One run is uninterrupted. The second encodes, checks the save size, decodes and continues from the decoded state after every watched day. The two runs must have identical final states and measures. A check failure exits with an error. JSON contains aggregated counts and excludes dialogue, private memories and resident IDs.

## What changes

All arms use **Generations**, with the market and east streets visible. A watched day spans 48 half-hour slots from 06:00 to 06:00. At midnight the biographical calendar can skip to a milestone or season. Compare equal watched intervals and check the final biographical day (`familyDay`) in JSON.

| Policy | Decisions |
| --- | --- |
| `rules` | The ordinary timetable, fallback choices and settlements run without the optional planner. |
| `reflections` | A Stage 17-style control uses ranked appointment menus and the resident reflection queue, including shared experiences and replies. Proactive invitations, public lines and the Stage 18 social ledger are disabled. |
| `society` | The Stage 18 treatment admits initiatives, responses, plans, reports and commitments with actual settlement outcomes. |
| `adaptive` | Stage 19 adds learned ratings, personal values, fading estimates of relationships, new terms for delayed commitments and the possibility of an apology. |

The [replay](../Research/Replay.swift) samples one minute into each half-hour. It reserves planning slots, including the overnight outlook slot, then asks for the highest-priority eligible reflection in other slots. All three active arms rank available appointments using menu preferences and personal adjustments. A tie within 1e−10 keeps the direct choice. The controlled protocol omits time-limited searches, seasonal forecasts, MLX appointment rankings and Metal comparisons. All active policies use the current reply options, including a separate choice to postpone. The reflection control does not book that choice. The controls use current source and cannot reproduce every historical build or live scheduling delay.

Long runs use [indexed fixture responses](../Research/StudyResponses.swift). The world seed and half-hour revision seed a separate generator. Its first two draws choose a legal response and an aim. Skipping a turn in one arm leaves later draws aligned. The arms can have different menus, eligible residents and settlement times. Receipts use a valid model identifier internally to exercise the same validation as live decisions and stay in memory. These fixtures measure the mechanics of the policies. They provide no evidence of Qwen's quality or preferences.

## Stress tests with scripted replies

```sh
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --turns-per-slot 3 --verify
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --shortage-days 7 --verify
bash Mac/Research/run.sh --days 500 --seeds 71 --verify
```

The default comparison allows one turn per free slot. `--turns-per-slot` accepts 1–3 and changes only the adaptive arm. A second decision is possible 300 ticks after the first and a third another 300 ticks later. The queue excludes a resident who has already spoken in that slot. Each additional turn has its own indexed draw. There is no token or daily request limit on the scripted simulations. This tests the consequences of admitting more decisions at an assumed pace. It provides no evidence about achievable hardware throughput.

`--shortage-days N` accepts zero up to one less than the number of watched days, leaving time to observe recovery. On the first N mornings at 06:00 **in all arms**, [the research executable](../Research/AdaptationMeasures.swift) empties private stores into the ledger's cumulative returned stock and moves household cash into the co-operative wage fund. Normal wages, shopping, work and emergency meals continue. This combines loss of cash savings with loss of food reserves. It leaves the boat's food supply unchanged and cannot isolate a single cause. The intervention is compiled only for the disposable research executable with `-D STILLWICK_RESEARCH`. The launcher rejects both stress flags with `--mlx`.

## Optional short MLX run

Follow the pinned [local model recipe](../Language/README.md) for the chosen size. Quit the companion first to avoid loading two copies. Plug in the Mac.

```sh
bash Mac/Research/run.sh --mlx 14 --days 2 --seeds 71 --requests 2
```

Use `--mlx 8` for the smaller installation. This foreground experiment skips the live idle wait. Power, motion settings, heat, memory pressure and load can veto it. The [rolling allowance](../Village/PlanningHeadroom.swift) applies across arms and seeds. Waiting for headroom leaves the village clock unchanged. The local worker must load and finish all requested turns, or the run fails without substituting fixture results. Each active arm asks for the first eligible conversation in a free slot until it has accepted the specified number of turns. The default is two per active arm per seed. Increase the days if there are too few opportunities. The Stage 17-style arm sends no public dialogue cue. The Stage 18 and Stage 19 arms may retain a checked line. The report counts accepted lines, generated tokens and inference milliseconds, with the latter available in JSON. Model budgets adapt to measured speed. Run order, warm caches and load can affect results, so `--verify` applies only to fixtures. A two-turn trial checks integration and gives little evidence about long-term outcomes.

### Recorded Stage 18 local comparison

On 31 December 2026 the M3 Pro (36 GiB, macOS 27.3.1) completed a two-day Qwen3 14B trial with seed 71 and two requests per active arm. The first attempt stopped under load and reported no comparison. The retry ran with other apps open, including the installed companion. The reflection arm produced 107 tokens in 20,740 ms across a shared encounter and a reply. The society arm produced 46 tokens in 15,568 ms across an initiative and response. It retained two public lines. The commitment was deferred twice, scheduled and kept. These four calls exercise the protocol. Differences in context, timing and chosen actions make them unsuitable for comparing throughput or social outcomes.

## Reading the measures

* Re-ranking compares the direct and personally adjusted choices on each appointment menu. **Changed by ledger** counts a different winner when subtracting only the current additive social score. The people, menu and history stay fixed. This comparison isolates the immediate score's effect on a booking. Earlier meetings and promises can already have changed which options exist.
* [Social network](../Research/NetworkMeasures.swift) samples living grown residents at the end of each watched day. A tie needs at least two recorded dates and affinity of at least 15 in both directions. This shared definition includes family ties. Isolation counts adult-days without such a tie. Retention counts yesterday's ties still present among pairs whose members remain in the adult register. Clustering is the fraction of connected triples that close, summed across days. A triangle closes one triple at each of its three centres.
* [Settled stories](../Research/SettlementMeasures.swift) count distinct unordered two-person pairs, plus the Shannon entropy in bits of all completed story kinds, including group events. The rivalry measure counts a later non-rivalry story for the same two people within seven watched days. It does not establish forgiveness.
* Gift reciprocity excludes paid deliveries and counts actual portion gifts in the reverse direction within seven watched days, divided by all gifts. One gift can close at most one earlier gift. Both gift and rivalry measures track only the most recent open event per pair. Events near the end have less time to resolve.
* Household cash inequality uses the final Gini coefficient of equal per-person claims on each household's coins. It excludes the common fund. Emergency portions accumulate over the whole run.
* [Social ledger](../Research/SocietyMeasures.swift) counts transitions as they occur. Kept commitments are divided by kept plus broken commitments. Declines, deferrals and departures have separate counts in JSON. Several deferrals can belong to one proposal. Completed goals count each plan when it reaches 100% progress, split by horizon in JSON. A retold report has a sender different from its original witness. Delay runs from the witnessed event to each transmission. Mean reliability uses retained directional opinions at the end. JSON separates end-of-run records from cumulative transitions, which survive eviction from bounded histories.
* [Values and traits](../Research/AppointmentComparison.swift) compare a menu against two alternatives. First remove the additive value score. Then keep the score but substitute the original six ratings, holding the current nightly priorities constant. Each count compares its alternative with the actual winner. The two counts can overlap. Earlier effects of a changed personality stay in the history.
* [Divergence](../Research/AdaptationMeasures.swift) compares pairs of living residents who started at the same rating on a particular trait. At least five points apart at the end counts as diverging. Each pair can contribute once for each of the six traits. Two people matching on one trait can differ in every other respect. The threshold is a descriptive choice. The [paired test](Stage19/LearningTests.swift) separately controls the entire starting profile.
* Inclusion counts an adult who began the day without a tie and later took part in at least one completed non-rivalry story that day. Count each adult at most once per watched day. The end-of-day isolation statistic uses a separate sample. A meeting need not produce a lasting tie.
* A short resident-day means the household still needed provisions at 06:30 after shopping. Everybody in that household shares the exposure. A third consecutive short morning starts a prolonged episode, tracked by permanent ID across moves. Recovery is the next observed morning with adequate household provisions. Someone leaving or reaching the end of the experiment while short has no observed recovery. These counts concern reserves. Relief portions show separate, actual emergency allocations.
* A free portion covers need if the recipient household still has no spare portion immediately after delivery. The JSON field `giftsFromSavers` counts gifts from households with at least four coins per member at settlement. Neither count adjusts for the number of viable offers. More gifts alone cannot establish greater generosity.
* A revised arrangement requires agreed terms. Revised success uses kept divided by kept plus broken among those arrangements. Shortening a visit counts only on a settled greeting. A helper counts only on a completed delivery, and a fee only on actual payment. Count accepted apologies separately from later meetings and from the outcome of the original promise. A refusal by a proposed helper leaves the original promise in place. A signatory withdrawing from an agreed visit can break that promise.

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

## Stage 19 fixture results

The tables pool seeds 71, 142 and 213 across 30 watched days each. The comparison uses **scripted replies** and Generations. The first three arms retained the Stage 18 results above. Adjusting the number of turns changes only the adaptive arm. All trials used `--verify`.

| Arm | Resident decisions | Proposals | Kept / kept or broken | Cancellations / broken | Agreed revisions kept / resolved | Apologies accepted / offered |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Society | 3,481 | 309 | 121/194 | — | — | — |
| Adaptive, one turn | 3,480 | 228 | 64/146 | 80/82 | 12/28 | 21/43 |
| Adaptive, up to three turns | 6,368 | 470 | 126/340 | 183/214 | 18/68 | 65/112 |

In the one-turn adaptive arm, three revised commitments ended in a greeting and three in a delivery by another resident. The three-turn arm recorded seven greetings and three substitute deliveries. All six substitute deliveries were free. The new option of cancelling an accepted promise accounts for most broken agreements under random replies. Extra turns raised both the number kept and the number broken. These runs give no basis for concluding that negotiation improved reliability or that Qwen would choose to cancel at these rates.

In the one-turn arm all 60 residents alive at the end differed from their starting ratings on at least one trait. Among 271 pairs of people matched on a single starting trait, 26 ended at least five points apart on that trait. Removing the entire value term changed 40 of 413 menu winners. Replacing just the learned ratings with the starting ratings changed one. Much of the observed difference between policies can arise outside this narrow comparison.

| Arm and reserve conditions | Initially isolated adult-days with a story / eligible | Gifts covering need / free gifts | Short resident-days / total | Recoveries / prolonged episodes | Emergency portions |
| --- | ---: | ---: | ---: | ---: | ---: |
| Society, ordinary | 58/157 | 50/183 | 102/1,764 | 17/17 | 55 |
| Adaptive, ordinary | 54/155 | 41/149 | 105/1,764 | 19/19 | 55 |
| Adaptive, up to three turns | 67/165 | 40/194 | 117/1,764 | 18/20 | 64 |
| Society, seven mornings without reserves | 64/188 | 40/119 | 269/1,765 | 34/36 | 161 |
| Adaptive, seven mornings without reserves | 63/188 | 50/106 | 271/1,765 | 30/32 | 160 |

With the seven-morning intervention, a larger share of gifts in the adaptive arm went to households with a deficit. The two arms still had similar numbers of short resident-days and emergency portions. Two prolonged episodes in each had no observed recovery. The total number of resident-days also varied between runs.

The **500-day check** on seed 71 matched final states and measures across uninterrupted and daily reloaded runs in all four arms. The adaptive arm completed nine substitute deliveries, three for a fee, and 23 shortened greetings. Holding learned ratings at their starting values changed 40 of 2,076 menu winners. The adaptive arm finished with 463 relief portions and cash Gini 0.462, compared with 453 and 0.515 for society. The two clocks reached different family days (36,630 and 36,559). A single pair of villages cannot establish which policy is more resilient.

## Stage 19 local model check

A separate foreground run used the installed Qwen3 14B 4-bit model, two watched days on seed 71 and a limit of two conversational decisions per active policy. The timetable control made no requests. The reflections arm produced an exchange and a reply. Both society and adaptive made a proposal, deferred it twice, booked it and kept it. The two-request limit leaves no model turns for subsequent bargaining. Use the [matched negotiation cases](Adaptation.md) to exercise that path directly.

| Policy | Requests | Generated tokens | Request time | Published lines |
| --- | ---: | ---: | ---: | ---: |
| Rules | 0 | 0 | 0 | 0 |
| Reflections | 2 | 163 | 22.709 s | 0 |
| Society | 2 | 134 | 20.125 s | 2 |
| Adaptive | 2 | 92 | 17.150 s | 1 |

These are totals from one run of `bash Mac/Research/run.sh --mlx 14 --days 2 --seeds 71 --requests 2 --json`. Prompt lengths and available time differed. Wall time and the number of published sentences cannot establish which policy makes better choices.

## Stage 20 · What does collective planning change?

The four original arms still use the earlier funding policy. To add a fifth arm called `projects`, run from the root after the [usual setup](../../REBUILD.md).

```sh
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --projects --verify --json
```

With `--projects`, protocol 3 adds [project measurements](../Research/ProjectMeasures.swift) to each arm. The projects arm enables resident proposals, site meetings, contributions, order scheduling and work by volunteers in addition to Stage 19. Both learning arms use the same turns-per-slot setting. A scripted response is an indexed draw from the current legal menu. If a public question takes the available turn it can displace a private decision. The authored policy also acts in hours without an earlier public response. In an optional MLX run, civic decisions qualify for the same limited number of requests as conversations. The model cannot execute an order.

**31 December 2026.** All five arms matched their daily-reloaded counterparts, including exact final state and measures. These are fixture runs in Generations on Market and East. The totals below compare the last two arms. The first number in each pair is Stage 19. Each closed site contributes one unit for every half-hour boundary at which it is built and its wear has reached three. These are site counts summed over time, so two closed sites count twice.

| Seed | Built sites at end | Recorded repairs | Closed site half-hours | Proposals | Inspections | Orders | Completed | Closed without order | Delays agreed / requested |
| --- | --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 71 | 7 / 7 | 17 / 11 | 311 / 610 | 28 | 17 | 16 | 16 | 9 | 10 / 15 |
| 142 | 7 / 7 | 18 / 13 | 113 / 433 | 28 | 19 | 18 | 18 | 8 | 10 / 18 |
| 213 | 7 / 6 | 19 / 8 | 50 / 1,407 | 30 | 16 | 13 | 12 | 15 | 10 / 16 |

The last six columns describe the projects arm. All 47 orders followed an inspection. One paid order had unfinished work at the cutoff. Original kits, post deliveries and the opening bench can also affect the site totals. With resident proposals the villages recorded fewer repairs and more time with closed sites on all three seeds. Seed 213 also ended with one fewer built site. A previous development run before changes to eligibility and winter inspection times ended with seven built sites on every seed. These are small, coupled comparisons of the complete policies. The response generator can choose an objection or withdrawal as readily as any other available action. The results cannot establish a Qwen effect or isolate the cost of one rule. [A separate local trial](Organisation.md) measures actual model choices.

## Stage 21 · Who sets the rules?

Run from the root after the [ordinary setup](../../REBUILD.md).

```sh
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --governance --verify --json
```

Protocol 4 preserves the four original controls, the Stage 20 projects arm and two new arms. **Memory** records public outcomes and increases priority for a closed facility after prolonged closures. **Governance** gives those same neighbours elections, recall, assemblies, debate and reversible policy trials. The extra adaptive arm keeps individual negotiation separate from earlier social initiative. Without the flag, the original four-arm protocol and the `--projects` five-arm protocol remain available.

These runs use deterministic indexed choices for the selected speaker and the village’s own rules for unused opportunities. No language model runs. An added public question can displace a private judgement. The [governance measurements](../Research/GovernanceMeasures.swift) sample each half-hour, before long histories roll over. Elections count entrants into seats. Switches count changes in position. A completed review can also end a trial early. Public memory counters apply only where that ledger is enabled. Use the common [project measurements](../Research/ProjectMeasures.swift) to compare site outcomes across all arms.

**31 December 2026, M3 Pro.** All seven arms on each seed matched the rerun with daily JSON reloads in state and measurements. The three values in the first two result columns are Stage 20 projects, public memory, and governance in that order. A closed site contributes one unit per half-hour. The remaining columns refer to governance.

| Seed | Repairs | Closed site half-hours | Seats gained | Changed votes | Trials started | Reviews | Targets met |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| 71 | 11 / 9 / 11 | 610 / 730 / 566 | 7 | 12 | 7 | 6 | 3 |
| 142 | 13 / 13 / 12 | 433 / 433 / 628 | 10 | 12 | 7 | 6 | 3 |
| 213 | 8 / 7 / 9 | 1,407 / 1,212 / 1,388 | 11 | 9 | 7 | 7 | 2 |

Relative to projects, governance reduced closure by 22 and 9.5 summed site-hours in two villages, and increased it by 97.5 hours in the other. The three villages together recorded 32 repairs under each of those two arrangements. All nine policies appeared somewhere in the governance arm. The 19 reviews concerned trials with different goals and different initial conditions. These small coupled comparisons establish neither a general improvement nor a causal effect of any one rule or argument. [Separate Qwen trials](Governance.md) exercise genuine language decisions.

## Stage 22 · Can a compromise help?

Use [the same checkout](../../REBUILD.md) for all arms. Run on isolated two-street villages with one indexed response opportunity per eligible slot.

```sh
mkdir -p Build/Stage22
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --compromise --verify --json > Build/Stage22/study.json
```

Protocol 5 retains all seven earlier arms, then adds five more. **Beliefs** adds individual priorities and direct experience. **Persuasion** adds listener-specific judgements, evidence requests and abstention. **Amendments** adds conditional legislation to persuasion. **History** adds the longer public memory and teaching to persuasion. **Compromise** includes both extensions. The last two single extensions branch from the same persuasion arm. Compare each against that parent before attributing a difference to its new behaviour.

[Measurements](../Research/CompromiseMeasures.swift) count actual ballot actions in each settled half-hour. A question can close unanswered. A sponsor accepting terms resets the vote. A new majority is still needed. Time contested measures half-hours with a recorded opponent. Speaking share is the largest single resident’s share of all recorded turns up to the last full date. Daily measures include the maximum minus minimum household balance, average trust over available ties and homes short of a meal at 06:30. Retained lessons count entries in the public archive. A former sponsor may have left the village. Sparse recent records cannot establish a family-wide effect.

**1 January 2027, M3 Pro.** All 36 seed and arm pairs reproduced both final state and measures with daily JSON reloads. The table gives closed site half-hours summed over the 30 dates. One unavailable site contributes one unit per half-hour.

| Seed | Governance | Beliefs | Persuasion | Amendments | History | Compromise |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 71 | 566 | 973 | 854 | 537 | 217 | 548 |
| 142 | 628 | 802 | 781 | 1,225 | 1,095 | 1,206 |
| 213 | 1,388 | 1,040 | 1,330 | 957 | 1,176 | 1,155 |

The final combined arm produced the following records.

| Seed | Questions | Abstentions | Proposed changes | Accepted | Enacted | Lessons from a neighbour | Lessons from history | Reviews meeting target |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 71 | 10 | 14 | 7 | 4 | 2 | 24 | 24 | 2 of 6 |
| 142 | 12 | 14 | 6 | 4 | 3 | 26 | 24 | 3 of 7 |
| 213 | 5 | 9 | 3 | 2 | 2 | 26 | 26 | 4 of 7 |

Closures fell on two seeds and nearly doubled on seed 142 compared with governance. Recorded repeat charges across the three seeds rose from 10 to 14. A change in the order of opportunities can also displace a social decision. These are small paired, deterministic runs with indexed replies and the ordinary resident rules. They establish that the mechanisms change trajectories. They give no general welfare guarantee. Stress cases and forecast samples are zero here because no inference worker ran. For real local model choices see the [separate evidence](Deliberation.md).

## Stage 23 · What changes when residents review decisions?

[Verification guide](Review.md) · [Public record](../Village/Research.md) · [Measures](../Research/ResearchMeasures.swift)

Protocol 6 uses eight arms. Governance is the Stage 21 reference, compromise is the Stage 22 reference and each of the next five adds one mechanism to compromise. Research combines all five. The [runner](../Research/run.sh) uses the same Generations starting village on market and east for every arm within a seed. Replay with one indexed fixture choice per eligible slot. Do not use a personal save.

```bash
mkdir -p Build/Stage23
bash Mac/Research/run.sh --review --days 100 --seeds 71,142,213 --verify --json > Build/Stage23/Comparison.json
```

The verification pass repeats every arm with a save and reload each night. The full state and measurements must agree with the uninterrupted pass. To split the work run once per seed with the same options. The figures below sum the individual seed records once each, excluding verification passes. The response fixture chooses an index on each available menu. Neither language inference nor a forecast grid runs here. The same index can select different actions when the menu changes. See [worker trials](Review.md#metal-tokenizer-and-live-model) for the separate model checks.

The [results by seed and policy](Stage23/Comparison.csv) contain one row per uninterrupted run. A fresh run from the release checkout reproduced all 24 results, including the measurements outside this extract. To check the table, read `comparisons[].seed` and each member of `arms` from the protocol 6 JSON. The field names in the CSV match the JSON. `metTargets` and `reviews` come from `governance`, the final three columns from `works` and the remaining counts from `research`. For each policy, sum `metTargets` and divide by the sum of `reviews` minus the sum of `endedEarly`. The `research` policy is the combined arm.

### 1 January 2027 · M3 Pro

All 24 runs matched their repeats over 100 watched dates each. The largest daily save across all arms was 208,257 bytes. Every arm recorded zero cart authorisations without inspection.

| Arm | Targets met | All reviews | Ended early | Met / completed reviews |
|---|---:|---:|---:|---:|
| Governance | 37 | 69 | 10 | 37 / 59 |
| Compromise | 40 | 65 | 11 | 40 / 54 |
| Personal reflection | 37 | 65 | 6 | 37 / 59 |
| Longer archive | 37 | 67 | 12 | 37 / 55 |
| Alternate cart orders | 38 | 65 | 9 | 38 / 56 |
| Public inquiries | 34 | 62 | 9 | 34 / 53 |
| Earned expertise | 33 | 65 | 11 | 33 / 54 |
| Combined research | 24 | 63 | 15 | 24 / 48 |

The original governance measure counts all reviews, including early endings. The final column excludes early endings, as the individual estimate check does. Targets differ by policy. In these three samples the combined village met fewer targets than compromise on each seed. It recorded 51 failed projects against 71, 207 completions against 211 and 12,491 closed site half-hours against 11,128. The policy mix also changed. For example, the combined arm began seven emergency trials and eight fairness trials. Compromise began two and sixteen respectively. These small, dependent samples do not establish that the combined system improves welfare or that any individual mechanism caused a change.

| Measure | Inquiries only | Combined |
|---|---:|---:|
| Initial petitions | 57 | 55 |
| Commissioned inquiries | 31 | 32 |
| Additional witness requests | 15 | 16 |
| Recommendations reaching the agenda | 19 | 22 |
| Closed cases with a measured remedy | 4 | 4 |
| Measured remedies meeting their target | 2 | 1 |
| Lessons passed on | 18 | 16 |

An extra witness belongs to an existing case. A recommendation cannot enact a law. A lesson can also come from a dismissal. The final date can cut a case short. There are too few completed remedies to infer effectiveness.

In the combined arm, 145 of 231 individual estimates matched the outcome, and 51 estimates differed from the direction of the vote. In the reflection arm the counts were 171 of 285 and 53. These predictions are local estimates tied to actual voters. A shared trial can have many voters. Eighteen of 37 contested cart orders in the combined arm had a different first-ranked bid in at least one replay. The alternatives arm had 20 of 42. Reranking fixed bids cannot show whether an unchosen project would have succeeded.
