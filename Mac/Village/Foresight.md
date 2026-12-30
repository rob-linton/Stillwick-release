# Local planning in Stages 14 and 15

A neighbour could walk someone home or share provisions. Tonight both might look like kindness. Who has enough for breakfast tomorrow? The companion can play out each option on this Mac, using the same people, visible streets, stores, family calendar and commitments. The watcher sees one choice and, later, its effects.

## One real village

1. [VillageDecision](VillageDecision.swift) captures one of the existing menus. The trained local scorers must first return a unique primary choice. A tie leaves the normal appointment in place. If an evening visit has its own winner, compare it jointly with the tea guest.
2. [ForecastChoice](ForecastChoice.swift) scores all eligible alternatives. [VillageForecast](VillageForecast.swift) takes a value copy for each path and advances the real village rules to successive half hours. It stops at 19:30 four watched days ahead, or seven for the morning destination and project. The original Stage 14 trial used two and four days respectively. In Generations, the family calendar can move further at midnight.
3. One round tries every alternative using the same later policy. First try direct local ranking, then ordinary rules. Later rounds sample trained preferences with Gumbel noise at scale 0.65, seeded by village, half hour and round. Later decisions never launch searches of their own. The live random generator is unchanged. Simulations may coincide. Each counted future represents one completed path in a complete round.
4. [ForecastOutcome](ForecastOutcome.swift) measures changes in the simulated world. [ForecastValue](ForecastValue.swift) adds their mean value to each trained preference. Stage 15 also includes a [personal assessment](Strategy.md) evaluated once per option from the real village. The adjustments below are experimental. A tie or zero complete rounds retains the direct ranking.
5. Only [the owner](../Playback/TeaWorker.swift) can offer the winning labels to the existing agent. The agent checks the live request again. The ordinary settlement determines what actually happens. No simulated event, random draw, balance, participant, journal entry or timeline enters the ledger. Stage 15 saves [real experience](Cognition.md) in format 9.

| Decision time | What the forecast values |
| --- | --- |
| 05:30 | A new companion at the destination and repeated visits by the same resident |
| 06:30 | Fulfilment or progress toward the proposed goal, with a penalty for abandonment |
| 09:30, 14:30, 17:30 | New meetings and stronger ties, fewer emergency portions and a smaller shortfall before breakfast. Give the first supper more weight. |
| 11:30 | Avoiding missed meals, reserve grain and unfilled market orders |
| 18:30 | A tea guest and possible evening visit that build connections, with diminishing returns for familiar pairs |

## How much work runs

**On-Device AI for Plans, Visits and Mutual Aid** in the leaf menu controls this feature. The desktop waits for 120 seconds without input. An active full saver can start after two seconds of inactivity on a confirmed renewal. Both need a moving village, external power, nominal thermal state, normal memory, motion permission, Low Power Mode off and known one-minute load below 0.85 per active processor. A demonstration without the companion runs ordinary rules.

During the Stage 14 trial a decision used at most four tasks, 1,536 paths, 550 ms per decision and two seconds of elapsed work per rolling minute.

In Stage 15 one [batch](ForecastBatch.swift) uses up to eight concurrent utility tasks, with two fewer tasks than active processors on smaller machines and a minimum of one. The [search](ForecastSearch.swift) refills one slot per completed round. It stops at 8,192 paths or a target of 5.5 seconds, subject to 16 seconds of elapsed worker time per rolling minute and the remaining appointment window. The [overnight forecast](Outlook.md) shares the worker and the same limits. It checks cancellation and the deadline at every simulated half hour. Task cleanup can finish slightly later. Planning results over 6.5 seconds or older than seven seconds are discarded. The owner rechecks eligibility on completion and acceptance. Pause and dismissal cancel the group. There is no extra animation callback or background loop.

The [meter](../Saver/Feed.md) counts complete CPU paths while a search is running. Between searches it shows the last accepted result, also available in the [Live journal](../App/Journal.md#local-ai). The separate [GPU calculation](GPU.md) estimates goal completion and never adds to the CPU path count. Elapsed time measures the whole group once. Several cores can work during the same interval. The optional timing message carries the count separately from the booking. See the [replay and handoff checks](../Tests/Minds.md) for evidence and limitations.
