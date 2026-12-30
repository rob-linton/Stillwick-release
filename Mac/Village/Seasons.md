# Stage 09 · The market through the year

[VillageSeason](VillageSeason.swift) reads the saved family date. Spring begins on day 0, summer on 90, autumn on 180 and winter on 270. Day 360 starts the next spring. In Village Life a full year takes 360 watched days. In Generations the calendar stops for family milestones between seasons. Only days actually watched earn food, receipts and meetings. A change of pace keeps the current date and stock.

## What to watch for

[DailyRounds](DailyRounds.swift) chooses calls at the existing hourly boundary. [SeasonalRounds](SeasonalRounds.swift) supplies the quantities and the baker’s decision. The figures below describe a normal working day. A ceremony, closure, empty tackle box, full stall or short purse can change the result.

| Season | Orchard | Order a fruit cart at 11:00 with at most | River |
| --- | --- | ---: | --- |
| Spring | One fruit at 06:00 | 3 left | Cast at 07:00 and noon |
| Summer | Two fruit at 06:00 | 3 left | Cast at 05:00 and noon |
| Autumn | Two fruit at 06:00, another picking at 15:00 if there is space | 1 left | Cast at 07:00 and noon |
| Winter | Use stored fruit and buy supplies | 5 left | Cast only at noon |

The seller can hold eight fruit. A paid cart brings up to two. A morning cast can bring fish to market at 09:00. In winter the elder checks the cottage pantry again at 10:00 and can buy fruit instead of waiting for a morning catch.

After supper the baker may take a loaf to the cottage at 20:00. The baker must be friendly with the pupil, have five loaves available and know that the cottage has at most two portions. An earlier gift today or yesterday rules out another. Normally the baker must remember teaching the pupil that day and pass a seeded generosity draw. In winter the baker acts on a lesson remembered from today or the previous three watched days without the extra draw. This is an authored rule using the baker’s own memories. The local guest ranker is separate.

## Rest and recovery

The last family stroll begins at 18:00. Tea and the child’s journey home start at 19:00. Newly chosen social calls at 20:00 are between adults. A pending Stage 08 invitation keeps the original guest, even if removing a pupil from the candidate list would have changed the order. The baker heads home at 21:00. From 22:00 through 04:59 the streets are quiet. The first market calls begin at 05:00.

[WorkshopHours](WorkshopHours.swift) stops new departures at 16:00 in spring and autumn, 17:00 in summer and 15:00 in winter. The smith and apprentice finish their round. The next round carries the wait until 06:00 in its saved schedule. A resumed delivery keeps its original transfer times. A Stage 08 save may already have a late call or a tray in transit. That final commitment can still settle, without recording a personal handover between absent workers.

The optional [season book](SeasonRecord.swift) lives with the market in the same snapshot. It retains this season and the previous three. Each handover counts the actual quantities added to the stall or cottage after capacity limits. The four counters cover local fruit, fruit from carts, fish landed and loaves given. A Stage 08 save starts counting at its next full hour. Its first season may therefore be partial. No extra timer, database table or frame callback is needed.

## Checks

Run `bash Mac/test.sh` from the project root. The [season tests](../Tests/Stage09/SeasonLifeTests.swift) compare one uninterrupted year of Generations with a temporary SQLite ledger reopened on both sides of each half-hour boundary. Seed 1 reached the next spring in 464,400 ticks with identical state and receipts. The [overnight test](../Tests/Stage09/SeasonLifeOvernight.swift) also ran 360 Village Life days for seed 1. All 3,600 portions were served with no missed suppers or overnight workshop receipts. Each season’s first night included a simulated display change, a restart at dawn and one before each transfer.

The [paired check](../Tests/Stage09/SeasonLifeRecovery.swift) changes one observation. On the tenth watched date in Generations, seed 1, the baker remembers a lesson from the day before. Removing just that account leaves the pupil’s memory, friendship, dinner and seed intact. At 20:30 the cottage has three portions with the account and two without. The bakery holds one fewer loaf in the first run and every purse agrees. This example tests the rule and its accounting. It does not estimate how often winter help occurs.
