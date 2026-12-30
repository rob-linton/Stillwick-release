# Stage 08 · Life in Stillwick

Follow Pip at the bakery. At nine, Pip lives with Nora and starts learning from Otto. At eighteen, Pip leaves Nora's home and a younger neighbour takes the child's place in the square. When Otto can retire, Pip takes over the oven. The same ID, birth date, name and ribbon colour follow Pip through the handover. In the population trials this happened at twenty-one. A second retirement on the same date can delay a handover by a season.

## What advances

[VillageLife](../VillageLife.swift) gives [Lineage](Lineage.swift) an absolute date. Day zero is the start of the family record. Four 90-day seasons make a year. The next milestone is the next season or an earlier appointment, death or eighteenth birthday. The first three dates establish the oven lesson and the florist's visits to the school. Changing pace preserves the date. These modules have no clock, timer, display or database connection.

A call to `advance(to:)` collects the facts from every crossed milestone in order. Repeating the same date changes nothing. The live record carries the current cohort, appointments, active ties and events from the most recent crossing. [FamilyRegister](../FamilyRegister.swift) keeps the long history. A ceremony has a persistent source, such as the accepted courtship for a wedding or the death for an inheritance and funeral. A replay can show the guests again without making another transfer.

## Where to change a rule

| Concern | Modules and current behaviour |
| --- | --- |
| Identity and appearance | [Founders](Founders.swift), [Villager](Villager.swift) and [Names](Names.swift) start 18 residents. IDs 0 through 9 hold the original ten positions. Children inherit a household accent. Every arrival gets a new ID. |
| Encounters | [LifeBond](LifeBond.swift) records both directions separately. A meeting counts once per pair per date. A helpful act can add credit for each recipient once more. Casual ties fade at seasonal reviews. |
| Courtship | [Courtship](Courtship.swift) checks age, kin, care history, household, partnership, grief, repeated encounters and reciprocal interest. Two seeded decisions are required. A refusal starts a year's cooldown. Two witnesses are booked. The partnership starts at the wedding. |
| Family and care | [Families](Families.swift) plans a birth or adoption, preserves the family accent and assigns a carer. Each partnership can make one such plan. Parents, grandparents, great-grandparents and carers remain in the close-kin check after a move or death. |
| Education and succession | [Apprenticeship](Apprenticeship.swift) counts supervised sessions on distinct dates. The first and eighth sessions are milestones. Taking a counter requires an adult. Retirement waits for a trained successor. An experienced arrival can cover an unexpected loss. |
| Death and grief | [Farewell](Farewell.swift) transfers keepsakes, secures care, ends current ties and schedules one funeral for the next date. A surviving partner has priority, followed by an adult child, adult relative or neighbour. Friends and relatives mourn for half a year. |
| Population | [FamilyHomes](FamilyHomes.swift) reserves room for planned arrivals and reviews travel opportunities for independent adults. A household can adopt a school-age child if the last pupil grows up. Itinerant households can restore services after a severe loss. |
| Recovery | [LifeEvent](LifeEvent.swift) defines the archive facts. [LineageChecks](LineageChecks.swift) verifies references, age, appointments, trade holders, care, event order and the keepsake balance. |

The fourteen working positions include the apprentice and smith. Elder and child are age-dependent roles. The population tests count a trade as covered when a living adult holds it. The street can still close a shop temporarily. Each new resident brings one personal keepsake. Inheritance transfers the full balance once. A departing resident takes their keepsakes with them. The market accounts separately for bread, tools, money and other goods.

## Headless checks

From the repository root on Apple silicon, run the isolated population tests with the release optimiser.

```sh
mkdir -p Build/Stage08
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O \
    Mac/Village/Generations/*.swift Mac/Tests/Stage08/Lineage*.swift \
    -o Build/Stage08/LineageTests
Build/Stage08/LineageTests
```

[LineageTests](../../Tests/Stage08/LineageTests.swift) checks the first lesson, retirement, duplicate meetings, decline and acceptance, care after a loss, a full town of 24, recovery from one remaining resident and damaged checkpoints. It compares daily steps, milestone steps and complete quarters over 200 years. It reloads JSON on both sides of eventful crossings.

[LineageTrials](../../Tests/Stage08/LineageTrials.swift) ran seeds 1 through 100 for 200 years each, without market visits or model choices. The trials covered 99,623 dates and 16 to 23 residents. All 100 saw the first oven lesson on day one and the bakery handover on day 4,320. The checks found zero uncovered trade-years, prohibited partnerships, unattended minors, negative keepsake balances or duplicate effects.

| Committed facts | Count |
| --- | ---: |
| Births | 1,227 |
| Adoptions | 2,102 |
| Courtships | 3,504 |
| Weddings | 3,466 |
| Lesson milestones | 11,421 |
| Retirements | 5,534 |
| Successions | 5,605 |
| Deaths | 5,274 |
| Inheritances | 5,274 |
| Funerals | 5,274 |
| Other arrivals | 2,257 |
| Departures | 12 |

The largest annual live population sample was 6,394 JSON bytes. The average grew from 2,535 bytes at founding to 5,131 at year 50 and 5,247 at year 200. The largest complete array of 200 years of events encoded to 43,313 bytes. The full scene, SQLite register and artwork have separate storage costs. The [calendar checks](../../Tests/Stage08/CalendarTests.swift) exercise actual market registrations and the [register checks](../../Tests/Stage08/RegisterTests.swift) interrupt the SQLite writer.
