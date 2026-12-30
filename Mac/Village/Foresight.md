# Stage 14 · A village that plans ahead

A neighbour could walk someone home or share provisions. Tonight both might look like kindness. Who has enough for breakfast tomorrow? The companion can play out each option on this Mac, using the same people, visible streets, stores, family calendar and commitments. The watcher sees one choice and, later, its effects.

## One real village

1. [VillageDecision](VillageDecision.swift) captures one of the existing menus. The trained local scorers must first return a unique primary choice. A tie leaves the normal appointment in place. If an evening visit has its own winner, compare it jointly with the tea guest.
2. [ForecastChoice](ForecastChoice.swift) scores all eligible alternatives. [VillageForecast](VillageForecast.swift) takes a value copy for each path and advances the real village rules to successive half hours. It stops at 19:30 two watched days ahead, or four for the longer morning projects. In Generations, the family calendar can move further at midnight.
3. One round tries every alternative using the same later policy. First try direct local ranking, then ordinary rules. Later rounds sample trained preferences with Gumbel noise at scale 0.65, seeded by village, half hour and round. Later decisions never launch searches of their own. The live random generator is unchanged. Simulations may coincide. Each counted future represents one completed path in a complete round.
4. [ForecastOutcome](ForecastOutcome.swift) measures changes in the simulated world. [ForecastValue](ForecastValue.swift) adds their mean value to each trained preference. The adjustments below are experimental. A tie or zero complete rounds retains the direct ranking.
5. Only [the owner](../Playback/TeaWorker.swift) can offer the winning labels to the existing agent. The agent checks the live request again. The ordinary settlement determines what actually happens. No simulated event, random draw, balance, participant, journal entry or timeline enters the ledger. The saved game remains format 8.

| Decision time | What the forecast values |
| --- | --- |
| 05:30 | A new companion at the destination and repeated visits by the same resident |
| 06:30 | Fulfilment or progress toward the proposed goal, with a penalty for abandonment |
| 09:30, 14:30, 17:30 | New meetings and stronger ties, fewer emergency portions and a smaller shortfall before breakfast. Give the first supper more weight. |
| 11:30 | Avoiding missed meals, reserve grain and unfilled market orders |
| 18:30 | A tea guest and possible evening visit that build connections, with diminishing returns for familiar pairs |

## How much work runs

**On-Device AI for Plans, Visits and Mutual Aid** in the leaf menu controls this feature. The desktop waits for 120 seconds without input. An active full saver can start after two seconds of inactivity on a confirmed renewal. Both need a moving village, external power, nominal thermal state, normal memory, motion permission, Low Power Mode off and known one-minute load below 0.85 per active processor. A demonstration without the companion runs ordinary rules.

One decision uses up to four concurrent utility tasks, capped at half the active processors with a minimum of one. The [search](ForecastSearch.swift) refills one slot per completed round. It stops at 1,536 paths or a target of 550 ms, subject to two seconds of elapsed worker time per rolling minute. It checks cancellation and the deadline at every simulated half hour. Task cleanup can finish slightly later. Results over 750 ms or older than 1.25 seconds are discarded. The owner rechecks eligibility on completion and acceptance. Pause and dismissal cancel the group. There is no extra animation callback or background loop.

The [meter](../Saver/Feed.md) and [Live journal](../App/Journal.md#local-ai) use the last accepted search. Elapsed time measures the whole group once. Several cores can work during the same interval. The optional timing message carries the count separately from the booking. See the [replay and handoff checks](../Tests/Foresight.md) for evidence and limitations.
