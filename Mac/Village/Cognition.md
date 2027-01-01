# Stage 15 · Individual minds

[Village engine](README.md) · [Local planning](Foresight.md) · [Core replay](../Tests/Stage15/MindCoreTests.swift)

An offer of help leaves two accounts. A recipient can become more willing to cooperate with the giver. The giver can infer that the recipient may need help again. Someone outside that encounter acquires neither account. Both inferences can be wrong.

## One profile per living person

[MindResident](MindResident.swift) uses birth IDs. Generosity, sociability and curiosity come from the family register, scaled from 0–10 to 0–100. A separate draw from the village seed and the person's ID sets loyalty, caution and ambition. These six traits stay fixed. Five values start from their combinations. Joy, loneliness, worry, grief, satisfaction and frustration can change with events and rest.

At midnight [MindVillage](MindVillage.swift) follows the living register. When a job changes hands, its successor keeps their own mind. Beliefs about people who have left expire. Older memories can still describe an absent person. A new arrival starts with no observations. An upgrade from an earlier save also starts these profiles without reconstructing earlier private experience. Existing household balances, family ties and appointments stay in the established ledgers.

## What a resident can learn

| Settled evidence | Personal update |
| --- | --- |
| A household lacks provisions after morning shopping | Members register a shortage and more worry. Other households receive no balance information. |
| A completed gift or offer of help | The giver and receiver remember different roles. At a harvest feast only the first guest receives a portion. |
| A visit, lesson, shared stop or disappointing exchange | Participants update beliefs from the encounter. A project memory also carries its site. |
| A plan chosen, completed or abandoned | The owner can remember an intention or setback. Only fulfilment gives both participants evidence of cooperation. |
| A death in the family register | The registered mourners remember the loss and gain grief. |

[MindLearning](MindLearning.swift) retains up to 32 personal memories and 23 estimates of other people. A repeated experience with the same role, person, site and purpose refreshes the trace, restores confidence and adds at least 12 strength points up to 100. A full memory drops the weakest trace, oldest first on ties. A full belief list replaces the least confident entry, oldest first on ties. Counts saturate at 999. A journal entry describes an individual score on a bounded scale. It does not assert a person's true needs or the probability of an event.

Each belief starts at 50 for cooperation and need. The latest signed error is observed cooperation minus previous trust. A disappointing exchange scores 12, a meeting or shared stop 70, a lesson 82, a fulfilled plan 94, giving help 65 and receiving help 98. If prior confidence is C, the learning rate in percent is 48 minus the integer part of C/3. Trust moves by this fraction of the error, rounded toward zero. The same rate updates estimated need only for direct help, toward 85 for its recipient or 25 for its giver. Confidence changes by 24 minus half the absolute error, bounded to 5–100. These are experimental modelling choices. They express the hypothesis that established expectations adapt more slowly and large surprises weaken confidence.

## Learning from practice

[PracticalMemory](PracticalMemory.swift) keeps two sets of counts per resident. One tracks the outcomes of their own concluded plans by purpose. The other records whether someone joined them at each place they used. A new category begins with a Beta(1, 1) prior. The estimate is (successes + 1) / (observations + 2). After 64 observations the next update first halves both counts, rounding down. These are effective sample sizes. The estimates survive the fading of an individual episode. Familiar work can influence the next plan and loneliness can make the prospect of company matter more.

## Reflection and plans

At 23:30 [MindReflection](MindReflection.swift) reviews retained experiences from that family date. A shortage can strengthen the value of security. A gift can raise the value of community. Every fourth observed night values ease one fifth of the way toward the resident's original disposition, using integer steps. Joy and satisfaction drift toward 50. Worry, frustration and grief subside. Loneliness depends on social contact. Each older memory loses 2 points of strength above 70 or 6 otherwise, and half as much confidence. An unrefreshed belief loses 3 confidence points. Traces at zero expire. A season skipped in Generations produces no extra nights of practice or reflection.

An intention has a starting date, an optional person, a progress score and a count of stalled nights. Each witnessed day can add 25 points toward one of five aims. Providing requires enough household portions for breakfast. Friendship requires contact. Learning requires a lesson or corresponding fulfilled plan. Supporting someone requires giving help or completing a matching commitment. Creating requires work on a place or completion of a related project. A visit to a bench by itself earns no credit for building one.

Without progress, residents weigh needs, values, mood and a current postal plan against the attraction of finishing work already begun. A stalled aim loses priority. A finished aim gives way at the next reconsideration. [MindChoice](MindChoice.swift) uses these preferences and personal evidence to adjust the trained rankings. [MindStrategy](MindStrategy.swift) compares pursuing a goal with waiting across four abstract seasons. This calculation depends on assumptions about risk, cost and cooperation. It cannot establish a future household balance. Real stock, attendance and payments remain subject to the village rules.

An eligible [overnight search](Outlook.md) forecasts whether each person will meet their intended or most trusted contact, or anyone if no specific contact is known. [SocialOutlook](SocialOutlook.swift) checks the forecast against actual meetings at 23:30 and carries a bounded correction to later forecasts. The forecast can itself encourage an encounter, so accuracy measures the resulting policy as well as its predictions.

## Evidence and limits

Only the actual village updates cognitive records. The owner and the saver replay the same settled half hours. Hypothetical branches skip this learning and hold current profiles fixed. [MindChecks](MindChecks.swift) checks the roster, seeded traits, bounds, dates and references. [MindChange](MindChange.swift) keeps one measured change per tick for up to eight ticks with changes. Revised intentions take precedence, followed by the largest reported score movement. A banner shows a sample of recorded differences. It cannot prove why an alternative lost.

The model represents knowledge through first-hand traces, estimated cooperation and need, work and lesson history, preferences and commitments. It has no unrestricted world knowledge, free-form dialogue or independent language model per person. The more general village simulation still uses shared facts when determining feasible offers and assessing collective consequences. Evaluating which preferences improve long-term outcomes requires comparisons across seeds and settings.
