# Stage 12 · The Morning Post

[Watching on Mac](../../MAC.md) · [The journal](../App/Journal.md) · [Street animation](../../Motion/post/README.md) · [Flights](../Scenes/Postal.md) · [Checks](../Tests/MorningPost.md)

In a fresh Generations village with seed 71, the rules give Taro a reason to write to Jules. Watch him fold and seal the note, then drop it through the red door. Louis sorts the letter. The post boat lowers a hook, lifts its bag and flies across the street. Jules reads the letter and sends a crate back the next day. On the third day Jules and Taro meet and Taro’s family pays for the tackle. The same exchange can play out differently in an established village.

## How a plan starts

[GoalMenu](GoalOptions.swift) rotates the opportunity to plan between trades and other residents aged eight or older. The smith and apprentice keep their dedicated delivery route. A person with a plan underway waits their turn. Each option names a real neighbour and a purpose. A worker can seek materials, a young person can ask for guidance and a family member can propose a reunion or check in after a loss. Family ties, previous gifts, the current workforce and available trades all constrain the list.

At 06:30 the [shared worker](../Playback/TeaWorker.swift) can compare two to four options once. The companion must allow local choices, have power for motion, be thermally nominal and see [the required inactivity](Foresight.md#how-much-work-runs) and a normalised load below 0.85. A request can start before 06:45. A planning answer must arrive within seven seconds and before 06:50. Computation over 6.5 seconds is discarded. A [numbered answer](GoalSignal.swift) for this half-hour can reach the saver until 06:58. The receiver reconstructs the same list, checks the revision and accepts at most one answer. At 07:00 [MorningPlans](MorningPlans.swift) takes the selected entry or the first eligible option. A full roster of three active plans leaves the morning free.

The [eight inputs](GoalFeatures.swift) cover temperament, affinity, need, previous help, financial strain, a previously interrupted or completed plan of the same kind, and a vocational preference. The [training script](../Tools/GoalTraining/train.py) uses 24,576 synthetic comparisons and fixed seed 12071. Run `python3 -B Mac/Tools/GoalTraining/train.py --check` with NumPy to reproduce the [coefficients](GoalWeights.swift). The installed code uses a short dot product, with no Python, remote service or model download. The model ranks these options. It does not compose letters or learn from the owner’s data. Journal prose describes the saved facts. A comparison with three history inputs removed measures sensitivity to those inputs only. Affinity and the set of candidates still reflect past events.

## When the post moves

| Time | Who acts |
| --- | --- |
| At an hour boundary | [PostSchedule](PostSchedule.swift) reserves free people through the family appointment. Existing ceremonies, lessons, market calls, cart repairs and social meetings have priority. Ordinary post work ends at 19:00. |
| At half past | [MailDispatch](MailDispatch.swift) settles one action. The saved envelope advances from writing to posting to sorting. A carrier must be available to sort. |
| Between 07:00 and 18:00 | One sorted letter or parcel may take off. The street order is fixed for the 30-second hour. A new passenger service can defer the next departure. The arriving bag still lands. |
| After arrival | A free recipient reads the letter. A reply repeats the process and keeps the first letter’s identity. The final visit needs both people on a later watched date. |
| At midnight | If either person has left, or the plan is nine watched days old, it closes. Unread post returns. Years skipped by Generations create no backdated mail, visits or bills. |

Flight direction uses the posting street where possible. The route includes every currently participating street. A display change during a crossing leaves that dispatch intact. Later flights use the new district. The single-panel route travels between two local piers. Delivery is a clock event, independent of compositor callbacks. The [ordinary rota](Everyday.swift) can fill quieter hours with a book, gardening, shopping, feeding the fish, sweeping, play or a walk together.

## What changes

The family needs enough money to cover the price and its meal shortfall before writing and again before a paid meeting. The journal’s saved amount describes affordability at that point. No funds are held in escrow. An accepted visit spends once at the handover. The tackle and bench cost two credits, seeds and festival arrangements cost one, and visits and lessons are free. Spending goes into the existing household expense total. The post office does not run a second monetary system.

The fisher’s new rod restores two uses in the working market if the same fisher still holds the job. Lessons obey the existing training limits. Meetings affect relationships. The garden, bench and concert plans cover getting supplies or making arrangements. They do not add permanent buildings, change the street painting or schedule a musical performance.

## Save boundaries

[VillageState](VillageState.swift) writes format 7. Versions 1–6 start with empty post and retain their older upgrade paths. A pre-existing 18:00 roster finishes on its original terms. In new schedules a pupil and baker with an unshown milestone lesson can use the last daylight hour. The scene file and notification channel both identify Stage 12. Upgrade app and saver together and keep a compatible backup for a downgrade.

The saved limits are ten plans including at most three active, two letters per plan, sixty recent steps, one flight and one appointment. A completed plan can leave the journal with both its letters. The step history can lose its beginning sooner. [Validation](PostChecks.swift) checks bounded identifiers, participants, retained progress, direction, the current flight and the [booked action](PostCallChecks.swift). The projection has no separate writer. Pausing freezes the shared tick, so real elapsed time cannot trigger a late settlement.
