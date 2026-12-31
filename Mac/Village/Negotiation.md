# Stage 19 · When a promise gets difficult

An invitation to tea can turn into a brief greeting if both people agree. A neighbour can bring the food someone else promised, even if the first person has to work. Follow the original invitation through the [Society journal](../App/Journal.md) to see which terms changed and who actually met.

## What can change

[Stage 18](Society.md) provides the two signatories and an agreed time. [SocialAppointments](SocialAppointments.swift) checks the street, daylight, job assignments, repairs, lessons, ceremonies, projects, postal work and household resources at departure. A failure records the first obstruction that prevented the booking. The next available time remains in the diary. An ordinary food offer leaves at least two village hours before another attempt to allow independent replies.

The [menu builder](NegotiationOptions.swift) sends the local worker a concrete set of possibilities conditional on that arrangement. A separate public topic excludes anyone’s private reasoning, household balance and reserve counts. The simulation owns the identity, price, time and street behind each option. Generated sentences cannot alter those fields.

| Decision | What happens in the village |
| --- | --- |
| Find another time | The proposer offers an unoccupied slot within three watched days of the original invitation. The slot stays clear while the answer is pending. |
| Meet elsewhere | Offer another street only if it is visible. If the agreed street later disappears, check again before sending anyone out. |
| Shorten the visit | Either tea or a walk can become a greeting. The original invitation stays in the ledger. The story records a wave and uses the same protected calendar hour. |
| Ask for help | A third adult can volunteer their own spare portion, ask one coin or decline. A price needs separate approval by the original donor. The intended recipient chooses whether to accept the new supplier. |
| Wait or decline | Waiting leaves the previous terms in place. Turning down a substitution also leaves the original promise intact. |
| Call it off | A signatory cancelling the arrangement loses standing with the other person. A fresh invitation can still be declined without penalty. |

Only [accepted replies](NegotiationDecisions.swift) revise the appointment. A missing reply, a pause in playback or an unavailable model cannot give consent. Returning to the same round offers only the next unanswered question. The planner counts a pending request for help towards the limit of two simultaneous obligations. It avoids requesting the same person for two deliveries at once. A person who has already agreed to supply food cannot be replaced by a fourth person.

## At the handover

[VillageStories](VillageStories.swift) books one street and two performers. An agreed substitution puts the supplier and recipient on the street. The original donor remains free to work. The scheduler checks all three household identities again. A departure from the register closes the affected arrangement.

The [household ledger](HouseholdEconomy.swift) checks the giver’s protected meals, space at the receiving home and any agreed payment. It moves one spare portion to the recipient and the agreed zero or one coin from sponsor to supplier in the same settlement. The gift records the giver, recipient, sponsor and price. A failure changes neither balance. A duplicate settlement has no effect. Comparing a provisional time or forecasting an outcome cannot spend real goods.

After three watched days, the next blocked attempt breaks the agreement. Timetable conflicts carry less weight than cancelling a promise. For one watched day after a broken agreement, a resident may apologise. The listener may choose distance. Accepting an apology reduces resentment and restores a little trust. Reliability still depends on later conduct. [SocialRelationships](SocialRelationships.swift) keeps these changes directional. Credit for a completed handover goes to the actual participants, with separate acknowledgement of the organiser.

## Storage and checks

[VillageState](VillageState.swift) migrates schema 12 offers, commitments, relationships and histories into schema 13. It starts new learning and negotiation tables empty. It invents no past reasons, replies or fees. New saves require those tables. An older app cannot open the new format, so preserve the [village backup](../Recovery/README.md#preserve-a-village) before installing a new writer.

The owner retains 32 arrangements, 64 changes of commitment status and 64 negotiation turns. Each turn identifies both its invitation and the particular delay or break it answers. [NegotiationChecks](NegotiationChecks.swift), [CommitmentChecks](CommitmentChecks.swift) and [StoryChecks](StoryChecks.swift) cross-check the overlapping records, including supplier consent and the actual street handover. Older evidence eventually leaves these bounded histories. Each decision still runs through the live legal menu before it can be recorded.

The [Stage 19 checks](../Tests/Stage19/check.sh) include the [fixed-input trial](../Tests/Stage19/NegotiationTests.swift) and [safety checks](../Tests/Stage19/NegotiationSafety.swift). To run those two files alone, start at the repository root on an Apple silicon Mac with the [project’s command line tools](../../REBUILD.md).

```sh
trial=$(mktemp -d)
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
  -parse-as-library -whole-module-optimization -O \
  Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
  Mac/Village/*.swift Mac/Village/Generations/*.swift \
  Mac/Tests/Stage19/Negotiation*.swift -o "$trial/negotiation"
"$trial/negotiation"
"$trial/negotiation" --long
```

The trial uses seed 71, Generations and all three streets. Each half hour it takes up to three decisions separated by 121 ticks. It favours offers, alternates responses to blocked plans and exercises both volunteer and paid deliveries. Independent copies test refusals, an unpaid request, a shortened visit, a street disappearing before departure and a receipt arriving 120 ticks late. The test reloads each watched day and checks the 256 KiB snapshot limit.

The model name is a fixture field. The trial deliberately accepts every apology in the main run and takes the alternative in a separate copy. The counts describe these fixed inputs. They cannot establish what a language model would choose or how often an observer will see each outcome.

| Watched days | Revised promises kept | Of those, brief greetings | Paid deliveries | Volunteer deliveries | Peak daily encoded bytes |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 12 | 7 | 0 | 3 | 2 | 101,642 |
| 160 | 112 | 17 | 30 | 28 | 122,855 |

These two rows come from the same starting village. The independent greeting and hidden-street checks passed in both runs. Their effects stay out of the main counts.
