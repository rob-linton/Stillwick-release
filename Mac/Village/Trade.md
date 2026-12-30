# Stage 10 · The broken cart

Start a fresh test village with seed 71 and all three streets. At 06:00 the cart leaves with two sacks of flour. At 10:00 it sets out again, carrying grain to the mill. The pin fails. Watch for the waiting fruit stall, the glow at the forge and a carpenter at the wheel. By 13:30 the mill has its grain. The baker can buy the new flour the next morning.

## Follow one order

A market hour lasts 30 seconds of admitted playback. At opening, the [market](Neighbourhood.swift) reserves the available goods and coins. After the [family appointments](FamilySchedule.swift), the [dispatcher](CartDispatch.swift) and [production rota](TradeProduction.swift) select a route and available workers. A half-hour later, the market settles each booking once. The same scene then shows the end of that action for another 15 seconds. If every view rests, the market waits. Showing another street adds no extra elapsed time.

The first axle has one good journey left. Each replacement is good for nine to thirteen successful journeys, drawn from the village seed and repair number. An empty shop, a previous booking and a scheduled fifth-day delay can all prevent a trip without wearing the axle.

| First day, seed 71 | What changes at half past |
| --- | --- |
| 06:00 | The bakery receives the opening two sacks. Two coins move to the merchant. A spare board rides with the first load. |
| 07:00 and 08:00 | The grower sows a new plot and reaps the older one. The baker consumes one sack and puts three loaves on the shelf. |
| 10:00 | The axle fails. The field still holds the two measures awaiting delivery. The mill cannot use them. |
| 11:00 | The fruit stall keeps its money and waits. The smith consumes the forge's one iron blank to make a pin. |
| 12:00 | The carpenter fits that pin. The baker can offer a loaf to an eligible neighbour. |
| 13:00 | The cart delivers two measures. The mill now has three including its opening stock. |
| 14:00 | The miller grinds two measures into four sacks. The bakery continues using its existing flour. |
| 15:00 and 16:00 | The merchant replenishes the forge. The smith can repair the fisher's tackle. The tailor turns one bolt into two sack linings. |

A later failure can strand iron, fruit or flour instead. If the forge is empty, a carrier brings an emergency blank from the quay on foot. The smith can wait for daylight or a family gathering to end. The carpenter gives the pin priority over ordinary work and a stroll. The next successful delivery marks the return to service. Missed purchases pay nothing and wait for a fresh order. A stranded grain run can retry in an otherwise free slot. Routes stay on the original street for a repair while that street remains visible. When the layout changes mid-hour, only a future appointment can use a different street.

## What is scarce

- **Grain.** Spring, summer and autumn yield up to one, two and three measures per plot. In winter the village draws on stored grain. When both grain stores are empty and flour is low, the supply boat brings two raw measures. Each measure ground supplies two sacks. A flour trip needs two sacks and one serviceable lining. The existing forge order can still use a counted outside tray if the bakery runs out.
- **Tools and clothing.** The cart pin and fishing tackle draw on the same iron stock. Every five completed bakes wear an apron. A tailor can spend a bolt at 15:00 to mend it, saving cloth for a needed sack lining. On wedding mornings a bolt can go to embroidery. The boat replenishes at most one bolt each morning.
- **Market stall.** Eight actual transfers of fruit and fish wear out a counter board. The carpenter needs a plank from an ordinary flour, fruit or iron trip and a free 17:00 shift. The [wear counters](TradeWear.swift) skip cancelled bookings. Excess wear carries over.
- **Supper.** Households share spare portions first. A remaining shortfall calls for porridge. A measure of grain gives four dry portions, with the unused portions kept for another evening. The co-operative takes available grain from the field before importing extra measures. The cook cannot take grain reserved for a stranded cart.

The grower, miller and tailor are secondary shifts for existing adults. The florist, clockmaker and musician have first claim respectively. An available neighbour can take a shift when its regular worker is busy. Deaths and retirements can close a station until lunchtime. A booked ceremony always has priority. The family register keeps the same people, occupations and kinship. Raw supplies from the quay are cooperative provisions. Existing market purchases use the eight household purses.

## Interruption and evidence

[TradeBook](TradeBook.swift) carries current stocks, wear, assignments, totals and up to 36 recent facts. Each fact has a watched tick and a family date. The [repair log](RepairLog.swift) retains up to 64 linked entries in the companion. An eligible flour run prevented by the cart can explain a missed batch on that day. A fifth-day closure can also delay a delivery, so a coincident breakdown alone cannot establish that connection. A noon provision enters the record only when the recipient actually receives the loaf. The [choice](HelpPlan.swift) is separate from stock and payment rules.

[Balance checks](TradeChecks.swift) reconcile fields, grain, milling, cloth, iron blanks, stall boards and dry portions. Pending work must still be feasible. After settlement, [the drawing and ledger must agree](TradeEvidence.swift). A Stage 09 village keeps its current reservations through the end of the hour. Schema 5 opens the new trading book at the following full hour. The simulation uses the existing market deadlines and shared scene. No additional timer, storage writer or worker per resident is required.

Run the focused headless checks on Apple silicon from the repository root.

```sh
mkdir -p Build/Stage10/Supply
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization \
    Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage10/Supply*.swift \
    -o Build/Stage10/Supply/check
Build/Stage10/Supply/check
```

[The first repair](../Tests/Stage10/SupplyTests.swift) also checks a later failure of the iron cart across a night. [Recovery](../Tests/Stage10/SupplyRecovery.swift) covers 36 SQLite restarts, duplicate commits, four prior-version reservations, invalid snapshots and a week of rest. [The seven-layout comparison](../Tests/Stage10/SupplySeasons.swift) replays each schedule uninterrupted and in half-hour steps. Across 364 watched dates it observed 92 pin fittings, 514 sacks of flour delivered, 224 boards replaced, 103 aprons mended, 90 loaves shared by rule and 3,640 suppers. Those are simulated dates on the development Mac. The check does not measure installed playback, memory use or power.
