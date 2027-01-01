# Stage 21 · Who governs public work?

[Stage 22 amendments and deferrals](Compromise.md) · [Project rules](Collective.md) · [Learning from experience](Learning.md) · [Journal](../App/Journal.md) · [Model and MLX](../Language/README.md) · [Matched villages](../Tests/Research.md) · [Rebuild](../../REBUILD.md)

Two neighbours can agree that the library needs work and disagree about giving it the next delivery. A teacher can propose priority for young readers. Another resident may point out that the only other worn site could close before the library does. A majority can change how the cart ranks orders. The teacher still needs an inspection, a volunteer and a consenting home to pay for the kit.

## What people know

The [council ledger](CouncilLedger.swift) starts empty on an upgrade. The village samples actual events on the existing half-hour clock. [Public memory](CouncilMemory.swift) retains the current watched date, twelve previous dates, at most 48 entries in the minutes and eight reviews. A midnight jump in Generations can replace a worker or a representative. It never generates unseen votes, meals, deliveries or council days.

- Closed site half-hours count built sites at wear three on each sampled boundary. Two closed sites in one half-hour contribute two units. The library and festival counters also use half-hour units. A date can be partial, including the first day after installation.
- A shortfall is a household still short of its required portions after the morning shop. A missing shopping sample is distinct from zero. The wealth gap measures the difference in coins between the richest and poorest homes. Mean trust averages recorded directed social ties. The initial value of 50 is neutral.
- The ledger counts orders by street, jobs finished, lapsed projects, repairs, participating households and speakers. Repeat payments refer to homes that contributed in any of the three preceding watched dates. The individual ledger remains private.
- The [memory control](CouncilAllocation.swift) adds six points to a closed site's priority after 48 closed site half-hours across the preceding three dates. The Stage 20 control has neither that weighting nor council sessions. Full governance adds seats, votes, meetings and rules to the memory control.

## How a motion passes

The [agenda](CouncilAgenda.swift) contains the only permitted actions. A [menu](CouncilMenu.swift) binds the voter, half-hour, motion number, revision, other participant and available alternatives. The owner and presentation recheck those facts. A resident can wait. Each half-hour admits at most one council answer. From 07:30 through 17:30 the [resident rules](CouncilVotes.swift) can fill a turn if nobody answered in the first half of the hour. Both paths use the same permissions. The minutes credit a direct selection to the answering model or the neighbours and mark later consequences separately.

A mobile adult can put forward somebody else for one of three seats. The nominee decides whether to stand. Neither the sponsor nor the candidate gets a second vote. Only the sponsor's initial vote counts before the election. A seat lasts eight watched days. Departure, expiry or a successful challenge opens a vacancy. A replacement needs a fresh nomination, consent and election. A living predecessor can pass the ledger to the new member.

Representatives can put forward a rule from a shortlist informed by [individual experience](CouncilPreference.swift), public memory and earlier tests. Private relationships affect trust in a speaker. Past votes on the same side, or on opposite sides, affect later opinions. No group membership is assigned. The effect fades when the old reviews fall out of memory. A [debate](CouncilDebate.swift) offers the supporting reason and the cost of a motion. The local model can select a [recorded public concern](PolicyArgument.swift). A voter can reverse a vote once after someone else argues the other side. The minutes identify the prior speaker and replace the earlier vote in the tally. The sequence alone cannot prove what caused a change of mind.

The [count](CouncilLifecycle.swift) closes on five votes or after one watched day. A motion requires at least three supporters and more votes for than against. Missing voters are removed. An unanswered nomination lapses. The same threshold applies to an election, a rule, repeal and recall. A representative's confidence starts from the election margin and changes after the village reviews a rule. A neighbour can challenge a low-confidence representative. A rule can outlast its sponsor until its own review.

## Which decisions change

One rule operates at a time. A full trial runs from adoption through three further complete watched dates. A resident may seek early repeal midway through the trial. An expired rule leaves the ordinary queue and public memory in place. A new vote is needed to adopt another rule. The following weights, durations, thresholds and targets are experimental choices.

| Trial | Effect on eligible work | Review target |
|---|---|---|
| Maintenance first | Add 24 points to repairs. | Meet or exceed the previous rate of repairs, at least one. |
| Reopen closed sites | Add 48 points at wear three. | Reduce closed site half-hours where possible. |
| Rotate between streets | Add 18 points outside the street of the last order. | At least two streets receive orders. |
| Share the cost | Exclude payers from the previous two retained orders. | Place an order with no repeat payments in the three-date measure. |
| Repair reserve | Earmark one credit per ordinary order during the trial, capped at two. A later closed-site repair can use an available credit. | Reimburse at least one repair. |
| Protect household savings | Require four coins left after meal needs and the pledge. | Fewer post-shopping shortfalls where possible. |
| Winter stores | Add 18 points to the pier or bakery. In autumn and winter require three coins left after meals and the pledge. | Fewer post-shopping shortfalls where possible. |
| Protect the lantern festival | Add 24 points to the festival site. | Another 24 open half-hours, capped at all 144. |
| Support young readers | Add 24 points to the library. | Another 24 open half-hours, capped at all 144. |

The [allocation rules](CouncilAllocation.swift) affect which concerns reach the [project agenda](CollectiveMenu.swift), the order of [site inspections](CollectiveWork.swift) and which eligible bid wins the [delivery](CollectiveFunding.swift). A bonus counts in full in the order comparison, at one third when proposing a site and at half on urgent project questions, capped at 107 for those questions. New priorities cannot displace the earlier right to answer a donor's delay request.

The reserve is a claim on existing voluntary contributions recorded among retained orders. The co-operative keeps at least 24 coins after a reimbursement. The donor first pays for the actual order. If eligible, one credit returns to that same home in the same settlement. Subsequent orders can use only unspent credits. A reimbursement adds no coins to the economy. On expiry any unspent claims lapse. All nine policies preserve meal protection, voluntary contributions and the limit of one collective order per watched day.

## How to interpret a review

The public target is fixed when a representative opens a motion. Count-based targets use up to three earlier watched dates, scaled to three dates if fewer are on record. The review records the observed result against that target and adjusts confidence. An early repeal records an incomplete comparison. Neither a met goal nor a missed one establishes the effect of a policy. A single-screen village might never have two streets available to receive orders.

The [model comparison](PolicyStudy.swift) has a separate clock. The last model ballot carrying relevant evidence preserves the ordinary queue and selected proposal rows. The [observation](CouncilProjection.swift) counts closed sites and completed collective jobs at the next 144 settled half-hour boundaries. Each sample becomes visible one boundary later. The model projection assumes immediate action. The observation includes any delay before a vote passes, later decisions and changes of display. An early repeal can leave a shorter observation and a rule can pass without model evidence. The stress count in [the evidence](PolicyEvidence.swift) describes the tested inputs. It is not a calibrated probability.

## Repeat the checks

Use the Apple silicon toolchain specified in [Rebuild](../../REBUILD.md). Run from the repository root.

```sh
bash Mac/Tests/Stage21/check.sh --long
```

[Ballot cases](../Tests/Stage21/CouncilProtections.swift) force a refusal or an acceptance on copies of one nomination. They exercise a low-confidence recall, speaker and time checks, corruption, expiry, repeal and an independent count over the forecast horizon. [Funding cases](../Tests/Stage21/CouncilFunds.swift) replay an actual order with different wear and purse balances. They test duplicate charges, emergency reimbursement, seasonal limits, repeated payers and protected meal money under all nine rules. The [long replay](../Tests/Stage21/CouncilTests.swift) compares daily steps against half-hours with periodic saves and reloads. [Validation](CouncilChecks.swift) refuses to accept a hypothetical forecast as a village.

### 31 December 2026 · M3 Pro

| Seed | Watched dates | Layout | Decisions | Elections | Handovers | Rules adopted | Reviews | Goals missed or trial repealed | Early repeals | Vote switches | Reserve repayments | Largest sampled save |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 71 | 36 | Three streets | 141 | 13 | 10 | 9 | 9 | 3 | 1 | 3 | 0 | 101,306 bytes |
| 142 | 500 | Seven layouts in rotation | 1,820 | 176 | 168 | 126 | 125 | 46 | 11 | 19 | 15 | 122,752 bytes |

These are rule-driven Generations trials. All nine policies were enacted in the 500-date run. One trial was still open there. Neither seed showed a spontaneous refusal to stand or successful recall. Those branches passed with directed choices. Handovers count ledger transfers even when no animation can be scheduled. Save sizes measure sampled encoded state. They exclude the database, images and language model. The replay does not establish improvements in welfare, language quality or power use.
