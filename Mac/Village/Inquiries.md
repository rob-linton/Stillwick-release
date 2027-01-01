# Stage 23 · Public inquiries

[Council](Council.md) · [Amendments and reviews](Compromise.md) · [Rebuild](../../REBUILD.md)

A resident sees that the same households keep paying for the village cart. They can ask the council to look into it. An elected member can decline or commission a review. A third resident examines conditions, checks earlier decisions and hears an independent assessment. They can report that a trial is worth proposing, find no case for change or ask once for more evidence. The council still has to propose and pass a rule.

## What can start an inquiry

The [menu](InquiryMenu.swift) rotates through eligible residents outside the council and [concerns](InquirySubject.swift) visible in the last two complete watched dates. Each date must contain all 48 half-hours. The household calendar can advance faster without filling any missing dates. Only one case can be open, and another can start on a later date. A current trial cannot be proposed again as the remedy.

| Concern | Threshold across both dates | Trial to consider |
|---|---|---|
| Access | 24 closed site half-hours | Reopen closed sites |
| Contributions | One repeat payment | Share the cost |
| Food | One household shortfall after shopping | Winter stores |
| Household inequality | A closing wealth gap of at least 24 coins on either date | Protect household savings |
| Unfinished work | One failed proposal | Repair reserve |
| Reliability | One missed target at a scheduled review | Maintenance first |
| Distribution | Both orders went to the same street, with multiple streets visible at the request | Rotate between streets |

These are prototype thresholds and proposals. They cannot identify who caused a problem. The [public review](CouncilMemory.swift) measures the trial's stated goal, which can differ from the original concern. For example, a savings trial measures household shortfalls, even when a large wealth gap prompted the inquiry.

## What residents can learn

The [case record](InquiryLedger.swift) links each decision, inspection, witness and eventual trial. The [evidence](InquiryEvidence.swift) distinguishes a field observation, a prior review and a further two-date tally. A second copy of the same minutes adds no source. A second opinion on the same day's tally likewise adds no source. Later windows can overlap. The count is an aid to tracing the evidence and carries no statistical independence guarantee.

The investigator cannot be the reporter or the commissioning member. A fresh assessor must also be outside that group and cannot repeat a prior witness's testimony. A prior objector gets a chance to contribute when available. Residents can inspect a public site, review household totals or look into project outcomes. No private model draft enters the record.

The [lifecycle](InquiryLifecycle.swift) advances at existing council boundaries. A commissioned case waits for a later morning. A field check at 07:30 precedes an archive check at 12:30 and an assessment the following morning. The investigator gets at least four village hours to consider the record. Asking for another witness reopens evidence gathering once. A finding has a morning or afternoon to be presented before the agenda changes. The simulation continues even when a meeting cannot be staged.

The [decision checks](InquiryDecisions.swift) apply to both the local model and the resident rules. Each menu has a wait option. An investigation receives the same [policy comparison](PolicyStudy.swift) machinery as a council motion. Alternative simulations cannot open cases, change votes or earn expertise. The decision window, actor, partner, revision and legal choices are checked again before a model reply takes effect.

Unresolved steps expire after three watched days. A listed remedy has seven days to find a sponsor. The proposed remedy appears on the [shortlist](CouncilMenu.swift). The [local ranking](CouncilPreference.swift) gives each distinct source six points when proposing and two when voting, with an adjustment for the investigator's record. A sponsor can prefer another proposal. On adoption, the normal trial, amendment, repeal and review rules apply. A defeated proposal closes without a trial. An early repeal leaves the verdict unknown. After a completed review, sharing the result shifts a listener's priority for the rule's main value by two points, up for a met target and down for a missed one.

## Earned trust

An [expertise record](EarnedExpertise.swift) belongs to one resident and one subject. A completed trial credits those who backed a rule that met its goal or opposed one that missed. It also records when a voter changed to the side consistent with the eventual result. Repeal before a scheduled review yields no score. The current test is alignment with the observed goal. A vote does not reveal what a resident predicted, so the separate [personal forecasts](ReflectionStudy.swift) track that question.

Scores are integer percentages with a prior of two matches and two misses. An untested subject starts at 50. The record affects investigator selection, the [weight of an argument](CivicInfluence.swift) and what listeners hear about a speaker. Citing one public measure repeatedly on the same wording does not create additional corroboration. Distinct measures can still be correlated. Jobs and family ties confer no expertise, and a successor starts with their own record.

The [validator](InquiryChecks.swift) checks dates, identities, roles, decisions, references and bounds. The save holds one live inquiry, up to ten closed cases, 32 field and decision events and at most 24 living residents' scores. Older saves can omit this ledger. The research controls can enable inquiries or expertise separately. The full village enables both.

## Repeat the checks

From the repository root on the [documented macOS toolchain](../../REBUILD.md), run the stage checks.

```sh
bash Mac/Tests/Stage23/check.sh --long
```

The [directed tests](../Tests/Stage23/InquiryBranches.swift) use an [isolated calendar](../Tests/Stage23/InquiryFixture.swift) with a controlled two-date closure count. They exercise commissioning, refusal, timeout, independent witnesses, one extra pass, no case for change, a defeated proposal, a successful ballot, review, learning, duplicate citations and corrupted records. The [resident test](../Tests/Stage23/InquiryChoices.swift) runs all six inquiry choices plus waiting through the ordinary cognition receipt, save, reload and replay protections. It supplies model-shaped selections without running inference.

The [Generations replay](../Tests/Stage23/InquiryTests.swift) advances fresh villages under the resident rules. It compares complete dates with half-hour steps and repeated saves. Receipts and full village state must match. The rotating layout cycles through seven screen configurations, including no visible street. The shorter command without `--long` uses 60 dates for the second seed.

### 1 January 2027 · M3 Pro

| Seed | Watched dates | Layout | Petitions | Extra passes | Findings | Recommended trials | Trial outcomes | Lessons | Largest sampled ledger |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|
| 71 | 120 | Three streets | 15 | 10 | 14 | 7 | 2 | 9 | 11,780 bytes |
| 142 | 500 | Seven layouts | 52 | 38 | 51 | 41 | 25 | 35 | 12,494 bytes |

Outcomes include early endings. Lessons include findings that required no change. Counts cover events created in the replay, regardless of which could be staged on a screen. Ledger size is the JSON for the inquiry module sampled on event boundaries. These runs do not estimate an average effect on welfare, power use, GPU throughput or the quality of a language model's reasoning.
