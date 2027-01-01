# Stage 07 · Memory and personality

The [village](README.md) still has ten people, eight households and a calico. Watch the same people for several days. The child can visit the oven, take a different way home to fetch fruit and later receive bread at the cottage. At the tea shop, see who takes the other stool.

## What changes during the day

| Village time | What to look for | What changes |
| --- | --- | --- |
| Throughout the day | The apprentice brings rolls. Later the smith can be ready sooner and the apprentice can take the bridge. | [WorkshopHabits](WorkshopHabits.swift) reads their accounts on the next round. An active route, hammer stroke and pickup stay intact. |
| 12:00 | The elder and child walk together, turn and talk by the river. | Each keeps an account of the visit. A familiar greeting can last longer. |
| 14:00 | When the baker can bake, the child may come to watch. | The baker remembers teaching. The child remembers learning and can recognise a mentor. |
| 18:00 | A child who learned at the oven may stop for a pear to share. | [DailyRounds](DailyRounds.swift) changes the threshold for the household errand. Normal payment, stock and shortage rules apply. |
| 19:00 | The tea keeper and a guest greet each other, sit, alternate listening and drinking, then rise. | The visit is booked once and remembered at half past. A previous invitation can affect a later one. |
| 20:00 | On some evenings the baker gives a loaf to the elder. | A lesson today, a familiar child, a low pantry, at least five loaves, generosity and a day between gifts all matter. The market reserves one loaf. The household receives one portion at half past, free of charge. |

A day takes twelve minutes of active viewing. A stop holds the town clock, including a half-finished exchange. The two participants use the same street. A changed display layout takes effect at the next booking. Different streets can carry other work at the same time.

## Who remembers

[Personality](Personality.swift) assigns stable traits, a favourite place and an activity to each resident. The apprentice and smith have their own identities alongside the eight neighbours. Characteristics are authored with the cast. They remain stable across a restart.

[SocialLife](SocialLife.swift) records only witnessed events, at the same settlement or pickup that changes the goods. The two accounts carry the same tick and event slot. A giver and receiver can remember different things about the same loaf. The next occurrence of a familiar event replaces the older one. [Recollections](Recollections.swift) keeps up to six per person. When full, age and significance decide what to drop. At dawn, ordinary meetings older than three days fade. A gift or lesson can last twelve days.

[Friendships](Friendships.swift) keeps the longer meeting record. [Acquaintance](Acquaintance.swift) reads affection and one person's memories to derive familiarity, trust, gratitude, rivalry and mentorship. A disappointment can cool a greeting. Enough trust and affection after tea can suggest tentative interest between unrelated adult shopkeepers. This stage leaves courtship, households changing membership and later generations for future work.

## One local choice

The leaf menu's **On-Device AI for Plans, Visits and Mutual Aid** is on by default. Switch it off for the usual seeded rules. A recorded invitation stands. The standalone saver and a read-only projection have no worker.

1. The owner checks the existing moving clock between 18:30 and 18:44. The [worker](../Playback/TeaWorker.swift) considers one attempt per day in that runtime. It needs normal motion permission, nominal thermal state, [the current idle interval](Foresight.md#how-much-work-runs) and one-minute load below 0.85 per active processor. Unknown load prevents a start.
2. The [request](Invitation.swift) describes five adults free for tea, using the host's own observations, relationships and traits. Only the resulting numbers reach the CPU scorer. The [trained network](TeaRanker.swift) has 192 values. It needs no download, new framework, network service or model per person. See [training and limitations](../Tools/TeaTraining/README.md).
3. The owner can compare the [possible consequences](Foresight.md) of each invitation before returning a label. The [agent](VillageAgent.swift) checks the village, day, revision, evidence and options again. The next ordinary sample can accept it before 18:50. The worker rejects planning over 6.5 seconds or a planning result older than seven seconds. A pause cancels the attempt. Ties, stale results and missed opportunities leave the ordinary invitation in place at 19:00. There is no retry timer.
4. The accepted guest, date, provider and supporting event identifiers enter the same snapshot as the market. A [compact signal](TeaSelection.swift) travels on existing numbered confirmations to an active projection. The saver accepts only a matching day and open request. A new projection starts with the owner's saved decision. No display casts a second vote.

## Saving and drawing

[Version 3](VillageState.swift) reads version 1 from Stage 05 and version 2 from Stage 06. The existing clock, workshop receipts and any market booking in progress carry through. Personal history starts empty. Keep the original reservations through the current hour. Never infer past lessons from an old balance. A version 2 file with populated history is inconsistent and is rejected. Older apps cannot read version 3. Quit the old app, back up its support folder and update both components together.

[SocialMeeting](../Scenes/SocialMeeting.swift) selects the marks and finite gestures. [TeaTable](../Scenes/TeaTable.swift) owns the separate service layer. The [drawings](../../Motion/neighbours/README.md) reuse the existing loader, occlusion and resting cells. A renderer can replay an exchange at any tick without changing either person's memory or stock.

See the [test record](../Tests/Memory.md) for the preview, paired trials and power limits.
