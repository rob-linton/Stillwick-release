# Stage 17 · Resident reflection

This records the Stage 17 baseline. [Stage 18](Society.md) adds direct proposals, consent, an optional public sentence and visits that can actually be scheduled. The baseline remains available to the [controlled comparison](../Tests/Research.md).

[Village engine](README.md) · [Individual minds](Cognition.md) · [Language choices](Thought.md) · [Resident tests](../Tests/Stage17/ResidentTests.swift)

Suppose the tea keeper helps the baker. The tea keeper remembers giving help and can choose to suggest a future meeting. If the baker remembers receiving that help, the baker can weigh the suggestion from their own point of view. A welcome and a refusal give the same future tea invitation different scores. Neither creates an appointment. An invitation still needs a place in the normal village schedule.

## What triggers a request

At an available half hour the [queue](CognitionQueue.swift) asks [CognitionOpportunity](CognitionOpportunity.swift) for each resident's most pressing unresolved question. It considers living people by permanent birth ID and excludes infants. Younger residents have a smaller menu without offers of material help or responsibility for supplies. Recent service lowers priority for four half hours. Ties favour the person who has waited longer. The owner can accept at most one answer per half hour across the village.

| Evidence | Possible judgement |
| --- | --- |
| Direct experience of a visit, gift, lesson, shared stop, fulfilled plan or rivalry | Seek another encounter, offer help or keep some distance |
| A proposal from the other participant and a matching personal memory | Welcome the idea, offer help another day or put off the meeting |
| A family loss or abandoned plan | Change what to pursue next |
| A current shortage or the day's personal goal | Prioritise provisions, company, learning, helping or creating, subject to the particular menu |
| A waking day's experience retained at night | Give one memory more or less weight |
| A stalled or advancing intention, worry or loneliness without a suitable episode | Set a direction for tomorrow |

[SocialReasoning](SocialReasoning.swift) keeps an event available for up to four watched hours. Family losses and failed plans can wait up to one watched day because the family register and postal service report them at midnight. A response takes precedence over opening a new exchange. The second person must remember the same event tick and counterpart in a compatible role. The recipient of a gift sees that they received help. Only the proposed preference crosses from the giver. An event can expire without a response, for example when a new observation replaces it or the daytime schedule closes.

[ResidentContext](ResidentContext.swift) uses that resident's traits, emotions, intention, household position, personal estimates, supporting memory and relevant previous choices. Another person's private estimates, balances and reasons stay out of the prompt. The shared inference worker chooses an offered response and a further aim. This models preferences in a closed set. It does not simulate an unrestricted conversation.

## How a choice survives

[NightReflection](NightReflection.swift) considers a single night from 19:00 to 05:00, including the change of date. It selects the most salient retained experience since 05:00 by multiplying strength by confidence. The resident may keep or soften the weight of that experience. The [existing nightly review](MindReflection.swift) and observed facts remain intact. If nobody has anything left to consider, the queue can be empty.

[MemoryConsolidation](MemoryConsolidation.swift) feeds the personal part of [MindChoice](MindChoice.swift). These initial weights are experimental. A matching next aim adds 0.3 and a matching personal priority adds 0.7. Retaining a helpful memory adds 0.65 on a relevant opportunity. Softening it subtracts 0.35. A rivalry or setback reverses those signs. The original trace must still be present. Shared encounters can increase or reduce a particular partner's score and a later response can modify it again. The combined change stays between −1.75 and +1.75 for each person. It cannot create food, transfer money, change a family link or authorise a meeting. A rivalry option receives no bonus. Other scoring terms can outweigh a preference.

When one person decides an appointment, [ReflectionReminder](ReflectionReminder.swift) can carry that person's recent preference into the next [language prompt](ThoughtContext.swift). A named partner must be on the current menu. When the underlying trace is missing, only the general aim is shown. A menu with several decision makers continues to use public facts. In the tea example above the baker's answer can affect the invitation score while the tea keeper's prompt stays private.

[Schema 11](VillageState.swift) adds at most 48 [records](CognitionRecord.swift) across the village, separate from the existing 24 booked language choices. A record contains the village ID, exact acceptance tick, birth IDs, topic, evidence type and tick when applicable, response, next aim and model label. Prompts and generated drafts are absent. Older schemas start with no such records and preserve their existing evidence. Only retained judgements younger than two watched days affect the score. Skipped family dates in Generations do not add watched ticks or invented experiences.

The owner rebuilds the question before applying a reply. A changed resident, stale half hour, foreign village, invalid choice or repeated slot fails admission. A display can project that receipt up to two real seconds late, including across a half-hour boundary. It performs no inference. A current-slot save can still be checked against its precise menu. Historical validation checks order, identities, model, timing and allowed combinations because a source memory may have changed or disappeared. A successor at the same counter never inherits a former worker's preferences.

## Reproduce the checks

Use the macOS build prerequisites in [REBUILD.md](../../REBUILD.md). From the repository root on Apple silicon, the isolated check needs no weights, display session or existing save.

```bash
mkdir -p Build/Stage17
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
  -parse-as-library -whole-module-optimization -O \
  Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
  Mac/Village/*.swift Mac/Village/Generations/*.swift \
  Mac/Tests/Stage17/ResidentTests.swift -o Build/Stage17/ResidentTests
Build/Stage17/ResidentTests
Build/Stage17/ResidentTests --long
```

The fixture uses seed 71, the market and east streets, Generations pace and fixed choices. It skips 00:30, 05:30, 06:30, 09:30, 11:30, 14:30, 17:30 and 18:30 on each watched day. The development Mac produced the following results.

| Watched days | Free half hours with work | Distinct residents | Initial exchanges | Corresponding replies | Night memory reviews | Final snapshot |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 304 of 320 | 18 | 51 | 50 | 98 | 45,468 bytes |
| 500 | 19,813 of 20,000 | 45 | 2,908 | 2,764 | 7,156 | 65,149 bytes |

The longer run reached family date 36,720. It covered all eight types of judgement, including five abandoned plans and 53 family losses. Its largest queue held 22 requests. The largest selected context was 663 UTF-8 bytes and the largest encoded receipt was 176 bytes. Both checks reopened the snapshot and verified the original state. The test also exercises schema 10 migration, rejection of changed evidence, receipt replay, the privacy of each side's judgement, changes to an actual tea menu and opposite responses to helpful and disappointing memories.

These counts measure available questions and accepted fixture replies. Live throughput also depends on power admission, model readiness, scheduled decisions, elapsed inference time and cancellations. This replay cannot assess language quality or measure GPU utilisation.
