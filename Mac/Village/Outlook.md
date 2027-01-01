# Stage 15 · A prediction before dawn

At 23:30 each resident [reflects on the day](Cognition.md). At midnight the family register advances. A new neighbour can arrive, a role can pass to a successor and people may already have met. At 00:30 the [companion](LocalDeliberation.swift) can consider a question for each living person. Will they meet someone who matters to them before the next reflection?

## Whose company counts

[OutlookRequest](OutlookRequest.swift) starts with the resident’s intended partner. Without one it looks for the highest product of trust and confidence among living acquaintances. It excludes people already encountered on this family date. If no candidate remains, any fresh contact counts. The test uses the family register’s dated relationships. Sharing a street or merely walking past someone does not count. Repeated encounters with an already recorded midnight contact cannot earn a successful prediction.

[OutlookSearch](OutlookSearch.swift) simulates to 23:30 from one snapshot. Each path covers everyone. The first two paths use direct ranking and ordinary rules respectively. Further paths sample trained choices as in [daytime search](Foresight.md). No branch learns from its own projections. For each resident the worker asks whether the fraction of paths containing the relevant contact is at least 50% minus their current correction. This gives one yes or no per resident. With no eligible search there is no prediction.

## What changes

[SocialOutlook](SocialOutlook.swift) adds 0.45 to the personal assessment for a relevant encounter predicted to be unlikely. Without a named target the bonus for a new encounter is 0.18. This lasts only until contact, settlement or the end of the day. The ordinary rules still govern who can meet. There is no appointment created by a prediction.

At 23:30 the village compares the answer with actual contact. The old correction shrinks to nine tenths, truncated toward zero. A missed positive adds six percentage points, a false positive subtracts six, and the total stays between −25 and +25. A correct forecast changes only the decay and success count. This is a bounded heuristic. Since a forecast can influence the meeting itself, the [observed agreement](../Tests/Minds.md) describes a policy with feedback.

## Ownership and storage

The [agent](VillageAgent.swift) validates the identity, half hour, current contact list and label before accepting the result. The [confirmed renewal](../Transport/SceneSignal.swift) carries the revision and one bit per resident in register order. The saver reconstructs the question locally. Duplicate or stale answers do nothing. Performance readings travel separately. A paused or ineligible worker cannot commit a late result.

Format 9 preserves the active forecast and each living person’s correction and record. Midnight clears the dated question. A departed resident leaves the calibration list. [State](VillageState.swift) has a 256 KiB encoded limit and the [scene envelope](../Transport/SceneFile.swift) allows 4 KiB more. The companion and saver use the Stage 15 channel together. Older builds require a matching backup. Neither view owns a second village or planner.
