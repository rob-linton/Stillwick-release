# Stage 22 · A village that learns to compromise

[Original council and nine policies](Council.md) · [Political memory](BeliefRevision.swift) · [Public work](Collective.md) · [Matched villages](../Tests/Research.md) · [Rebuild](../../REBUILD.md)

A resident can back a fairer rotation for the cart and worry about leaving a broken pier closed. They can ask to give closed sites an exception. The representative who proposed rotation must agree to that change. Even then, everyone else has to vote on the revised wording before it can become village policy.

## From objection to law

The [menu](CouncilBargain.swift) offers an uncommitted adult one possible change at a time, chosen from the [allowed conditions](CouncilTerms.swift). Rotation always pairs with the exception for closed sites. Other offers depend on each resident's priorities, local closures, shortages, failed projects and the season. An offer never duplicates the underlying rule's own protection.

| Condition | What changes after passage | Trade-off |
|---|---|---|
| Closed sites first | Add 64 points at wear three, alongside the underlying priority. | Another street can lose its turn. |
| Four coins after meals | A donor needs enough for meals, the one-coin pledge and four coins left over. Check again before payment. | A willing donor can become ineligible. |
| Autumn and winter only | Apply the rule in the two colder family seasons. A seasonal reserve counts only orders recorded in those seasons during the trial. | A whole trial can pass outside its season. |
| Review after two days | Shorten the trial to the adoption date plus two complete watched dates. Recalculate the public target at consent using the shorter window. | The review has fewer observations. |

The [resident's decision](CouncilDeliberation.swift) records the original tally, mover, text and deadline. The sponsor has four village hours from the opening of the half-hour slot to answer. Voting pauses in the meantime. The sponsor's acceptance discards all earlier votes, reversals and abstentions on the old wording. Only the sponsor counts in favour of the new text. Even the mover must choose again. A refusal, timeout or departure of the mover leaves the original ballot intact. Losing the sponsor or their seat closes the motion.

The [original voting rules](CouncilLifecycle.swift) still apply. One motion can have one proposed change. It must be offered with more than six village hours left. A counteroffer never extends the one-day clock. Five votes or the deadline settle the question, with at least three supporters and a majority needed to pass. A failed or stalled amendment cannot spend money or change the queue.

The [rules](CouncilAllocation.swift) apply to eligible projects through the shared [agenda](CollectiveMenu.swift), [inspection](CollectiveWork.swift) and [funding](CollectiveFunding.swift) paths. The bonus can affect ranking. Every project still needs consent, a worker with the right trade, an inspection, protected meals and an available cart. An early repeal or the scheduled review ends the rule and its condition together.

## Waiting for evidence

A resident can [defer a vote for a reason](CouncilInquiry.swift). The council accepts at most two requests from different people per motion. Only one can be outstanding at a time. A check takes at least a village hour and has a four-hour deadline from the start of the slot.

- **Access** counts built sites and closures at the new reading.
- **Cost** compares the number of homes meeting the current purse and postal safeguards with those still eligible under the proposal. These public totals never identify a household or promise its money.
- **Another view** waits for an argument from a different voter after the request. It prefers an objection. At the deadline it can pass on an actual supporting argument or record that nobody spoke.

The council reserves the last voting place while a questioner can return. Each reply can shift their local support score by −8 to +8 points. An unanswered request adds zero. The facts return to the model with the menu. The adjustment influences the resident fallback and never forces a model choice. A reply does not cast a vote. The asker can support, oppose, abstain or wait. Waiting leaves a decision open. An explicit abstention ends that person's participation on the current wording and contributes nothing to the count. The [minutes](CouncilLedger.swift) also record a closure when the sponsor leaves before a reply.

## A forecast and a review answer different questions

A [comparison](PolicyStudy.swift) distinguishes ordinary rules, the original proposal and the conditional variant. A pending offer holds its own evidence. If accepted, that evidence can become the reference for the revised ballot. Refusal discards it. A later model ballot can replace it only with a matching policy and condition. The model's comparison begins immediately and ends the hypothetical rule after two or three 24-hour intervals. The longer horizons follow the remaining effects without inventing new votes.

The [ballot observation](CouncilProjection.swift) begins with the recorded comparison, includes any wait for agreement, and follows up to 144 settled half-hours. Short trials and early repeal can leave a partial observation on the term. For an enacted rule with multi-horizon evidence, the [public archive](ForecastReview.swift) can continue sampling the same comparison after expiry. It retains up to eight forecasts and checks observed closures and jobs at 144, 336 and 672 half-hours, corresponding to three, seven and fourteen days. These readings include later decisions and events. The separate public review uses complete watched dates after adoption. It reports what happened against a stated goal. Neither observation establishes causation.

## Repeat the checks

Run from the repository root on the [documented toolchain](../../REBUILD.md).

```sh
bash Mac/Tests/Stage22/check.sh --long
```

[Directed ballots](../Tests/Stage22/CompromiseBallots.swift) steer real menus on isolated calendars. They exercise all conditions, sponsor consent or refusal, timeout, discarded votes, new ballots, explicit abstention, unanswered questions, return decisions, interrupted saves and corrupted records. [Synthetic evidence](../Tests/Stage22/CompromiseFixture.swift) gives the original and amended rows different values to catch misattribution. [Payment tests](../Tests/Stage22/CompromiseFunds.swift) vary a real eligible order and its purse. [Validation](CouncilTermsChecks.swift) checks the motion, active term and archived reviews.

The [Generations replay](../Tests/Stage22/CompromiseTests.swift) compares uninterrupted dates with half-hour steps and repeated saves. Both paths must produce identical receipts and full village state. These runs used local resident rules. They never invoked the language model or opened a personal village.

### 1 January 2027 · M3 Pro

| Seed | Watched dates | Layout | Decisions | Offers | Accepted | Refused | Amended laws | Reviewed | Questions | Answers or closures | Follow-ups | Abstentions | Largest sampled save |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 71 | 36 | Three streets | 157 | 6 | 2 | 4 | 2 | 1 | 8 | 8 | 7 | 1 | 119,144 bytes |
| 142 | 500 | Seven layouts in rotation | 2,373 | 101 | 92 | 9 | 84 | 83 | 115 | 115 | 112 | 22 | 140,582 bytes |

All four conditions appeared in the longer run. Acceptance counts agreement to revise the text. Adoption requires a separate successful ballot. Follow-ups include explicit abstentions. Save sizes refer to sampled JSON only and exclude the database, images and model. These seeds do not establish a typical agreement rate, a gain in welfare or an energy saving.
