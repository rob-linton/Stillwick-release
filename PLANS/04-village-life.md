# 04 · Village life across generations

A child brings the smith a loaf. Years later the same blue scarf appears under a leather apron. One morning the shutters stay closed, neighbours carry flowers past the forge and the apprentice opens up alone the next day. That sequence should be possible from a handful of remembered events. A viewer should recognise it without a caption.

Start with 8–12 people, a baker, a smith and a market stall in the square. Grow to 16–24 people across mixed-age households. Add a butcher, a tailor, a carpenter, a cobbler, growers and a carrier. Give people reasons to cross the square, turn into the distant lanes and climb the treehouse steps. Keep the funeral route visible from the square.

The [Stage 05 trial](../Mac/Village/README.md) is smaller. It exercises the apprentice, smith and calico, the twelve-minute date clock, task choices, occluded crossings, real bread stock and interruption recovery. The films still show daylight. The bakery automatically replaces an exhausted batch. Money, household demand, inheritance and generations remain on this plan.

The [Stage 06 prototype](../Mac/Village/README.md#the-market-day) now reaches ten people in eight households. Visits start on the hour and goods change hands at half past. The merchant supplies flour and iron, the smith’s tools affect the catch, the fruit seller handles produce and fish, and a few meetings influence the next invitation. The baker produces batches for the standing order. An outside batch covers a shortfall and is counted. Windows, lamps and sound follow the same calendar. Inheritance and generations remain open.

[Stage 07](../Mac/Village/Memory.md) adds fixed dispositions and a bounded account of each person's own encounters. The child can learn at the oven, the baker can give a loaf and the tea keeper can choose a guest locally. Keep the calendar, trade and social effects together at settlement. Derive the next gestures from that state across all views.

The [Stage 08 implementation](../Mac/Village/Generations/README.md) starts with 18 people. The first succession follows Pip at Otto’s oven. Six new occupations have their own work gestures. The original eight household accounts still handle the market, while family households track care, relationships and personal property. An inheritance transfers keepsakes. A new shopkeeper assumes the existing counter and stock. The [Stage 10 market](../Mac/Village/Trade.md) now connects grain, flour and bread, cloth and sack linings, aprons and wedding embroidery, iron and repairs, timber and stall boards. Existing adults take spare shifts. Household meals draw on shared reserves. Outside supplies are recorded. The claims below about other trades, a wider price system and private ownership remain proposals.

[Stage 23](../Mac/Village/Inquiries.md) follows a public question from petition to independent assessment, recommendation or dismissal and review. Keep individual [predictions, votes and later evidence](../Mac/Village/Research.md) distinct. Check the same village after a generation changes and after a save is restored.

[Stage 22](../Mac/Village/Compromise.md) adds conditional proposals, new ballots, abstention and timed requests for evidence. [Nine civic priorities](../Mac/Village/Beliefs.md) develop through private experiences, public reviews and lessons across generations. Test the outcomes against the same village without each mechanism.

[Stage 21](../Mac/Village/Council.md) adds elections, eight-day terms, a public history and reversible rules. Cover independent nominations and refusals, opposing arguments, changed votes, expiring seats, transfer of responsibility and the end of a trial. Compare observed closure and completed work with the forecast captured at the ballot. Test the original policy, public memory alone and governance separately.

[Stage 20](../Mac/Village/Collective.md) puts proposals for new sites and repairs on the same calendar as work, meetings and correspondence. Require a majority, three supporters, an inspection, a volunteer in the right trade and affordable contributions. Compare the original funding policy with independent votes and one shared cart. Check delay requests, broken pledges, missing streets and a change of worker after payment.

[Stage 19](../Mac/Village/Negotiation.md) gives an interrupted appointment a reason and a new round of consent. Check proposed changes of time, street and duration, volunteers, fees and apologies. Trace a kept delivery through the giver’s own stock, the household receiving it and any sponsoring household. Compare [learned and original traits](../Mac/Village/Learning.md) on identical options.

[Stage 18](../Mac/Village/Society.md) follows proposals from separate points of view through acceptance, delay, refusal or completion. Test conflicts with work, food and changes of generation. Track goals at three horizons, directed trust and the confidence of public reports. Compare later visits using the [same starting people](../Mac/Tests/Research.md).

[Stage 17](../Mac/Village/Reflection.md) adds responses to shared events, reviews of personal and household priorities and overnight decisions about memories. Compare two possible replies to the same meeting against a later legal menu. Require both people to remember their side. Do not count an intention as a delivery, a debt or a visit.

[Stage 16](../Mac/Village/Thought.md) retains an accepted proposal and a follow-up purpose for the deciding person. Check later action selection with and without that intention. A remembered plan must never create an appointment, claim a transfer or give private knowledge to a successor.

[Stage 15](../Mac/Village/Cognition.md) attaches memories, beliefs, feelings and intentions to the person across changes of household or work. Verify that a successor inherits no private observations, a predicted meeting adds no experience, and a day skipped by the family calendar teaches no lessons.

[Stage 13](../Mac/Village/Places.md) keeps eight fixed addresses, a bounded set of place memories and a short record of events. Test the death of a founder, a remembered companion, an absent display, a delayed repair and an interrupted build. Reserve meals first. Live entries follow recorded facts while the longer journal sections remain snapshots. Use the saver’s two banners to distinguish applied model decisions from their effects. Check the same schedule with the model disabled, with delayed answers and after a break in viewing.

[Stage 12](../Mac/Village/MorningPost.md) links a named pair over several watched dates. Follow a goal through a decision, delivery, optional reply and meeting. Compare choices under pressure on the household purse and verify the final cost, effects and unfinished plans after a calendar jump. Keep skipped dates free of invented letters.

[Stage 11](../Mac/Village/Stories.md) adds joint family purses and provisions for the actual living cohort. The old counters and their reservations keep their existing balances. [The co-operative](../Mac/Village/Households.md) funds wages and supplies provisions. The two books reconcile the same supper once. Inheritance now follows the named heir for savings and provisions as well as keepsakes. Generations moves families on a calendar boundary and charges meals only for watched days.

## One calendar

The Village Agent owns the only world clock and database writer. Advance by **admitted time in Living**. Use a monotonic delta, reset its origin at every transition and discard long scheduler gaps. Presenters interpolate published motion segments. They cannot advance the world, even when several displays show it.

- **Settling** freezes the calendar at entry. A last footfall, a lean against a post or a nap changes only the pose. Preserve the journey, its exact route position and any reserved goods.
- **Resting, Suspended and Waking** add nothing to age, grief, pregnancy, food demand, production, appointments, weather or daylight. Rejoin the saved journey before resuming. Sleeping for a week costs the village zero days.
- **Village Life** uses one day per 12 minutes of Living, including night. Trial dawn at 05:00, deliveries from 06:00, market at 09:00, quieter work after lunch, shuttering at dusk and a few late lamps. Vary starts by household.
- **Generations** can turn the page at night to the next season. Test four 90-day seasons, one watched day per season. At that pace a year takes about 48 minutes of Living before extra ceremony days. Age derives from dates on the same calendar in both modes.

Stage 08 advances the biographical date at midnight and stages public gatherings on the resulting day. A date change and its event IDs commit together. Merchants reserve time off before promising goods. Market orders, meals and trips follow the watched days. Seasons between them resolve care, training and relationships, without inventing unseen transactions. Stage 09 uses that date for [the painted streets](../Motion/seasons/README.md), daylight, fishing, orchard yields, winter provisioning and an occasional gift. The [seasonal ledger](../Mac/Village/Seasons.md) holds the most recent four quarters. New appointments keep the streets quiet from 22:00 to 04:59. A previously promised delivery or invitation can still settle after an upgrade.

The [companion journal](../Mac/App/Journal.md) reads archived milestones and the current register on demand. A remembered lesson can change how the baker shares food in winter. Keep that rule separate from the local model’s ranking of guests and evening calls. The paired test changes one remembered encounter and checks the saved pantry and purses.

For a future model of household spending on skipped dates, at a page turn, inspect the next significant date before advancing. Stop early for a birth, wedding, death or funeral. Resolve uneventful intervals with bounded household totals, work attendance and sparse social encounters. Handle at most one household or scheduled event per admitted slice. Stage a complete interval against its starting revision, then publish date and effects atomically. On interruption, discard uncommitted work. Keep showing the last night scene until a consistent dawn is ready. Never calculate an interval from time away from the Mac.

## A working market

Use a priority queue ordered by village time, priority and stable event ID. Process arrivals, shift changes, deliveries and appointments when due. Reserve doors, workbenches and seats by time slot. Only changing behaviour needs 2–5 updates per second. Cache routes between named anchors and skip invisible footstep simulation. Avoid a timer per person.

| At the start of a job | At completion | Evidence in the street |
| --- | --- | --- |
| Grower reserves a market bay and two baskets | Transfer both from farm to stall | The carrier returns with an empty barrow |
| Baker reserves one flour sack and an oven | Make six loaves and set aside existing orders first | A shorter row of loaves after each sale |
| Butcher reserves one prepared crate | Make four wrapped parcels | A customer carries one home |
| Carpenter reports a broken cart | Smith spends one iron blank on a pin, carpenter fits it | Cart leaves the forge and deliveries resume |
| Cobbler accepts worn boots and a leather offcut | Return repaired boots to the owner | A familiar pair appears outside the door |

These are tuning quantities. Stock uses integer units. On booking, move available units to reserved stock. On completion, consume them once and credit the output. On interruption by illness or closure, release the booking or reassign the job. A resource pause preserves it. Aggregate household orders each dawn with a cap per home. A weekly visiting cart covers missing essentials, tools and raw materials. Record imports explicitly and let shortages alter routines gently.

When free, a resident scores feasible tasks by need, promises, role, affection and travel cost, with a repetition penalty. Use seeded tie-breaking. A booked delivery outranks a stroll. A discretionary visit may use a [local choice](05-local-ai.md). Nobody waits at a door for inference.

## People and consequences

- **Meeting.** Match people sharing a stall, lane or doorstep. Store directed familiarity and affection separately. Credit a given pair and occasion once a day. A helpful act can matter more to its recipient. Let casual ties fade at season boundaries. Retain kinship and milestones.
- **Courtship.** Require unrelated, unpartnered adults, reciprocal interest, repeated encounters on different dates and two independent acceptances. Exclude close kin, guardians and their dependants. A decline ends the invitation and starts a cooldown. A wedding reserves a venue and witnesses. Commit the partnership once at the ceremony.
- **Families.** A household can plan a child if care and space are available. Schedule a dated arrival through birth or adoption. Derive appearance from a stable seed and authored infant, child, adolescent, adult and elder variants. Keep a recognisable accessory. Only adults take on hazardous work.
- **Succession.** Accumulate supervised sessions towards qualification. Retirement hands a workshop to a qualified successor. On death, retain the person's record, end present commitments, secure care for dependants and transfer goods under a recorded succession rule. Schedule one funeral linked to that death. Close the shop briefly and invite actual friends and family. Grief changes subsequent visits.
- **Balance.** Review vacancies and homes each season. Below 16 residents, invite one household if it fits. Near 24, defer new arrivals and offer independent adults voluntary moves. Honour existing commitments. An itinerant worker covers an empty trade. Keep a reserve foster household and an arrival path even if the last resident dies.

## Durable events and recovery

Use [SQLite transactions](https://www.sqlite.org/lang_transaction.html) through the Agent. Persist facts independently of their animation.

| Record | Minimum durable fields |
| --- | --- |
| World | ID, schema and rules versions, calendar instant, revision, random generator state |
| Person, household, place | IDs, revisions, life dates, appearance, home, care, trade, skills, route and anchor IDs |
| Relationship | Directed pair, kinship, affinity, partner and mentor intervals, source event IDs |
| Booking and stock | Job ID, owner, place, time, available and reserved quantities, status |
| Scheduled intent | Stable ID, occurrence key, due time, participants, prerequisites, status |
| Committed event | Unique world and occurrence key, ordered revision, date, cause, participants and roles, effects, decision source |
| Presentation | Event ID, phase, route segment, offset, completed flag |
| Memory | Person, event ID, importance, people and place tags |

Create the occurrence key once from the cause, kind and ordinal. A funeral uses its death ID, a birth its planned arrival ID, a wedding its accepted engagement ID. A new attempt or presenter must reuse that key.

1. In a short write transaction, check for the committed key first. A duplicate returns the stored outcome. Revalidate the intent, participant revisions, bookings and stock.
2. Insert the event under a uniqueness constraint. Apply effects, update affected rows, consume the intent, schedule dependants and save calendar, random state, revision and first presentation phase in that transaction.
3. Publish only after commit. On failure roll back and retain the last consistent scene. Never hold a transaction open for animation or inference.
4. Resume a procession from its last safe phase. A repeated step cannot repeat inheritance. Checkpoint journeys at boundaries, compact completed routine records after a verified snapshot and retain milestone history and deduplication keys for replayable causes.

## What to test and why

Run 100 seeded, headless 200-year trials. Report population bands, years without a trade, kinship violations, unattended dependants, negative stock, duplicate ceremonies and storage growth. Require zero impossible relationships, lost dependants, negative quantities and duplicate effects. Interrupt each ceremony before and after commit, switch displays and sleep across an appointment. Compare against uninterrupted runs using recorded choices and the same amount of Living time.

Three precedents inform these decisions.

- [Talk of the Town's routine code](https://github.com/james-owen-ryan/talktown/blob/master/routine.py) distinguishes work, errands and visits. [Ryan and colleagues](https://alumni.soe.ucsc.edu/~jor/publications/ryanLightweightSocialNetworkGeneration.pdf#page=4) sample interactions and extrapolate affinity. Use place-based meetings here, but require witnessed or dated encounters before advancing a relationship.
- [Neighborly's simulation paper](https://ieee-cog.org/2022/assets/papers/paper_122.pdf) and [promotion implementation](https://neighborly.readthedocs.io/en/latest/life_events.html) show how roles, selection and effects can form reusable life events. Add durable occurrence keys because a saver can disappear mid-event.
- [Generative Agents](https://research.google/pubs/generative-agents-interactive-simulacra-of-human-behavior/) demonstrates social coordination around an invitation. Here an invitation travels through specific encounters. The resulting guest list explains who comes to the square, even with all model work paused.
