# Community

[Village Journal](Journal.md) · [Council rules](../Village/Council.md) · [Saver banners](../Saver/Feed.md#journal-layout)

Open **Village Journal → Community** from the companion’s leaf menu. Use **Refresh** or ⌘R for a new snapshot. A small window shows the circular arrow alone. The four pages share the same snapshot. Reading the minutes, visiting a family and selecting a different day leave the council and the simulation clock alone.

## Council

The [council page](JournalCouncil.swift) shows the current representatives, when their terms began and when they expire, their backers at election and their present confidence scores. A portrait opens the family record. An election link is available while those minutes are still retained. Confidence is a simulation score based on the election and subsequent outcomes. It is separate from a tally of people backing the current motion.

Follow the issue raised in the square. A nomination still needs the nominee’s consent. The coloured strip and the two lists show the people currently supporting and opposing the motion. When someone requests a recall, support means support for removing the representative.

## Policies

Choose a rule in the [register](JournalPolicies.swift) to see its terms, earlier reviews, recorded supporters and any objections. A rule listed as **Available** can be proposed. Only the rule marked **In force** affects the queue now. A debate can end without changing the rule.

Two measurements have different starting points.

- **Public target** records what the village set out to achieve. It covers three full watched days after adoption. A repeal can end the trial early. The [public record](../Village/CouncilMemory.swift) retains the original target and reports the outcome. A successful review alone cannot establish how another policy would have performed.
- **From the vote** is available for a [retained forecast](../Village/CouncilProjection.swift). The two simulated paths start with the same village at a model decision. One keeps the ordinary queue and the other assumes the proposal applies immediately. The observed path includes any delay before adoption. Its hours column shows how much of the 72-hour window has elapsed. Closed hours add up across sites and can exceed elapsed hours.

## Community health

The [daily readings](JournalCommunityHealth.swift) follow watched dates, even if the family calendar skips an entire season overnight. Choose a day or a bar to read the values. The chart includes complete dates from the past twelve recorded dates. An incomplete first date and the current date can be viewed separately. Each row uses its own scale from zero. Trust is the mean across recorded relationships, initially 50 without an observed tie. A shopping dash distinguishes a missing reading from zero shortfalls. The wealth gap is the difference between the largest and smallest household coin balances.

## Deliberations

The [minutes](JournalMinutes.swift) group turns by the original motion number. A second debate about the same rule has a separate record. Each turn identifies its source, time, decision, available alternatives and recorded reason where available. A **Changed vote** belongs to the same person reconsidering their position. The current balance of votes can differ from an earlier [dated tally](../Village/CommunityHeadline.swift). The companion retains up to 48 council entries. The first entry of a long discussion can age out.

**Society → AI Activity** links a retained council decision back to these minutes. When an accepted decision carries [comparison data](../Village/PolicyEvidence.swift), the table shows the three-day paths, with the original rule first. The strain column reports how often the household pressure test was triggered in 262,144 matched stress cases per rule. It is a sensitivity measure. It does not estimate the probability of a household missing a meal. Only the public selection and evidence travel to the journal. Private model drafts stay in the worker.

## Repeat the checks

Use the [build guide](../../REBUILD.md) on Apple silicon. Run the following from the repository root. The first command uses a disposable village only. The second adds offscreen layouts using the signed saver’s artwork. Keep the build in a separate checkout when another version is running.

```sh
bash Mac/Tests/Stage21/Community.sh
bash Mac/Tests/Stage21/Community.sh "$PWD/Build/Stillwick.saver"
```

The [simulation check](../Tests/Stage21/Community.swift) uses seed 71. It exercises non-model decisions, multiple minutes at one instant, old records leaving the history, a saved and restored snapshot, delayed delivery, holding and resuming the Live page, two-row ordering and source attribution. The [gallery](../Tests/Stage21/CommunityGallery.swift) writes **Council**, **Policies**, **Health**, **Deliberations**, **Activity** and **Live** at 976 × 708 and 820 × 560 points into `Build/Stage21/Community`. The five **Banners** images exercise the task labels. The standard model captions, choices and meter values are layout fixtures. They provide no evidence about model performance.

To view a real decision saved by the isolated [policy trial](../Tests/Stage21/PolicyTrial.swift), pass its JSON as the second argument. Use a retained snapshot containing a council decision. The two **LocalTrial** images then show the recorded decision and available evidence. The check never opens the user’s village or starts an inference service.

If a live trial also recorded a projection for a motion or term, the **LocalPolicy** images compare the proposed path, ordinary queue and any measurements made since that vote. A snapshot taken during a debate can show only a fraction of the observation period. The [trial gallery](../Tests/Stage21/CommunityTrial.swift) follows a separate copy under resident rules for up to six more dates. If the council reviews a rule with a retained forecast, it reloads the saved result and renders **LocalReview**. A defeated motion has no policy review.

### 31 December 2026 · M3 Pro

The offscreen gallery fit the standard and compact window sizes. The 18-day authored replay on seed 71 counted 74 choices, including two changes of position, and retained four policy reviews. The separate layout replay admitted 33 scripted choices. A third run used a saved trial of six Qwen3 14B decisions about rotating orders between streets. The latest response deferred a vote. Its recorded comparison had the same closure time, job count and household strain under both alternatives. This establishes that the journal can show a tie without inferring why a person waited.

The earlier Stage 13 feed replay exposed two banners competing at one instant. Preserving the priority of an existing personal commitment fixed the regression. The live journal still records both changes. The Stage 13 feed and Stage 20 journal suites then passed in separate test builds. These were offscreen tests. They do not qualify sustained playback, physical visibility or power use.

In the later [Qwen trial](../Tests/Governance.md#what-happened-to-louiss-proposal), the day 14 ballot showed a 12.5 versus 36.5 site-hour forecast. The day 18 review showed 36.5 observed site-hours and one job completed. The register retained that comparison alongside the separate public target of orders on two streets. The gallery reproduced all three views, including the reloaded review.
