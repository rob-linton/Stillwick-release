# Stage 18 · Plans and promises

A resident can start a conversation, get a separate answer and make an appointment on the same streets used for family visits. For example, an invitation to tea at 08:00 can get a reply at 08:30. The first eligible time to set out is 11:00. At 11:30 the two people receive credit only if the visit actually entered the story history.

## How an invitation becomes a visit

1. [SocialInitiative](SocialInitiative.swift) looks for a personal reason to make contact. The resident uses their own goals, feelings, firsthand beliefs, previous dealings and attributed reports when choosing a neighbour. A person can start one independent approach per watched day. An unanswered invitation gets priority over starting another. Existing shared encounters can also lead to an offer.
2. [CognitionOpportunity](CognitionOpportunity.swift) asks the speaker for a decision. The reply belongs to a later turn by the other resident. For an exchange about an encounter each person must remember their side of it. A new approach needs no prior encounter. [SocialCommitments](SocialCommitments.swift) records the proposer, recipient, tick, choice and any earlier evidence. The optional public sentence has no authority to book a meeting or transfer goods.
3. A request for space produces no appointment. A refusal closes an invitation. Unanswered proposals expire after a watched day. A yes can include a request for a later day. The ledger reserves separate candidate times for different arrangements. Moving a time costs no food, money or trust.
4. [SocialAppointments](SocialAppointments.swift) checks the real schedule on the hour. Both people must be grown, present, free of market shifts and available outside the workshop. Carpenter repairs, ceremonies, lessons, projects and confirmed assignments stay protected. At 08:00, noon and 16:00 a proposed postal task may wait at its current step. Independent flights keep moving. Other windows are 07:00, 11:00, 13:00 and 17:00. The meeting must settle before seasonal sunset. Existing 10:00, 15:00 and 18:00 story menus and evening visits retain their hours.
5. A booked visit has one [FamilyCall](FamilySchedule.swift) and one [StoryEvent](VillageStories.swift) on a visible street. An invitation becomes tea or a walk. A general offer of help can become a share of food when the giver has a spare portion and the recipient has room. Otherwise the pair can offer company on a walk. Food is checked again at departure, after the breakfast hour. The existing household ledger performs the actual transfer at half past, once.
6. A blocked appointment moves to a later opening. A failed attempt three watched days or more after the proposal closes it as broken. This is a scheduling failure and cannot prove deliberate misconduct. A departure closes an open arrangement without a penalty. Only an exact match in the settled story history qualifies as kept. That outcome can affect both people's future choices even while the language engine is asleep.

## Individual consequences

[SocialPlanning](SocialPlanning.swift) maintains a short aim based on the stance, a weekly aim from the decision and a longer plan from the resident's intention. Progress requires a matching personal outcome or verified household supplies after the morning shop. One, three or ten successful observations can finish the respective plans. At midnight plans older than one, seven or ninety watched days expire. Generations can advance the family calendar much faster than this. It cannot create additional work or visits between observations.

[SocialRelationships](SocialRelationships.swift) keeps each direction separately. Receiving food can increase gratitude more than giving it. A kept date builds trust and reliability. Repeated scheduling failures weaken reliability. Declining a proposal carries no automatic trust penalty. Private attraction only applies where the original [courtship eligibility](Generations/Courtship.swift) test passes. The family register retains its own mutual consent, cooldown, kinship and age rules. A score cannot create a marriage.

[SocialKnowledge](SocialKnowledge.swift) can carry one report during a conversation. A witness can share a public encounter with a third person, such as a gift or a lesson. The report retains the original witness, event tick, subject, immediate source and confidence. A retelling multiplies confidence by two thirds, rounding down. Confidence starts at most at 85 and must be at least 40 to pass the report on. A listener cannot receive the same event about the same person twice while they retain it. At midnight reports at least three watched days old expire. Personal plans, relationships and reports enter the resident's private context and can change the ranking of legal actions. Reports do not write a memory of having personally witnessed the event.

## Persistence and checks

Schema 12 adds [SocialLedger](SocialLedger.swift) to the existing village. It reads schemas 1 through 11 with empty social history and retains the old reflections. No earlier agreements, dialogue or outcomes are inferred. Back up the village before an upgrade using the [rebuild and recovery guide](../../REBUILD.md).

The ledger retains up to 32 arrangements, 64 transitions, 72 personal plans, 144 directional relationships and 64 reports. [SocialChecks](SocialChecks.swift) and [CommitmentChecks](CommitmentChecks.swift) validate chronology, participants, transitions and the overlapping portions of the bounded receipt, appointment and outcome histories. Active agreements have priority over closed entries when the ledger fills.

Everything runs on the existing owner clock. A decision is admitted once per half hour. An appointment settles once even on several displays. The renderer has no social timer, new inference loop or authority to mutate the ledger. The research replay can apply the older receipt rules to a separate disposable village with `applyBaselineReflection`.

Run the controlled checks from the repository root on Apple silicon with the macOS SDK.

```sh
bash Mac/Tests/Stage18/check.sh
bash Mac/Tests/Stage18/check.sh --long
```

[SocialTests](../Tests/Stage18/SocialTests.swift) uses seed 71 on the market and east streets in Generations. It covers consent, postponed and expired offers, corrupt saves, schema migration, reciprocal relationships, source attribution, transfer accounting and the visible cast. It compares an owner with a second copy receiving the same decision 120 ticks later, then encodes and reloads once per watched day. The default run spans ten watched days. The long run spans 160. The choices are fixed test inputs. These checks measure the resulting village state and cannot establish model speed, GPU utilisation or human judgements about the animation.
