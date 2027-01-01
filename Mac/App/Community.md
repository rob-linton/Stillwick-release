# Community

[Village Journal](Journal.md) · [Council rules](../Village/Council.md) · [Saver banners](../Saver/Feed.md#journal-layout)

Open **Village Journal → Community** from the companion’s leaf menu. Use **Refresh** or ⌘R for a new snapshot. A small window shows the circular arrow alone. The five pages share the same snapshot. Reading the minutes, visiting a family and selecting a different day leave the council and the simulation clock alone.

## Council

The [council page](JournalCouncil.swift) shows the current representatives, when their terms began and when they expire, their backers at election and their present confidence scores. A portrait opens the family record. An election link is available while those minutes are still retained. Confidence is a simulation score based on the election and subsequent outcomes. It is separate from a tally of people backing the current motion.

Follow the issue raised in the square. A nomination still needs the nominee’s consent. The coloured strip compares the votes for and against the motion. Abstainers appear alongside the tally and add nothing to either side. When someone requests a recall, support means support for removing the representative.

## Civic views

Choose a person in [Civic views](JournalCivicViews.swift) to see how much weight they give each of nine priorities. The scores run independently from 0 to 100. Residents with a recent change come first. An arrow shows the direction of the latest retained change for that priority. A portrait opens the family record. **Latest decision** opens that person’s last retained council choice.

Read **What changed** for the previous score, new score, watched date and evidence. The village remembers the last 40 changes across all residents. A person without a recent entry can still have strong views.

- **Personal experience** can follow a shortfall at home, a household payment or the closure of a public site.
- **From a neighbour** records a lesson. Follow the teacher’s name to see their current views while they still live in the village.
- **Village history** records a resident learning from a previous policy review. Follow the rule to its public record. Past reviews can leave the archive.

The [resident record](../Village/PoliticalMemory.swift) is an observer’s account. The council sees public outcomes. A person’s current priorities cannot establish why they cast a past vote.

## Policies

Choose a rule in the [register](JournalPolicies.swift) to see its terms, earlier reviews, recorded supporters and any objections. A rule listed as **Available** can be proposed. Only the rule marked **In force** affects the queue now. A debate can end without changing the rule.

The [negotiation](JournalCouncilTalks.swift) shows the proposed amendment, its author, cost, original supporters and opponents. The sponsor can accept, decline or let the offer expire. Accepting a change opens a fresh vote. An original supporter can subsequently oppose the new wording. Follow a deferred vote through the question, evidence or expiry and any next decision. A positive adjustment favours approval in the resident’s fallback preference. A negative adjustment favours opposition. The model remains free to choose.

Expand **Village memory** to read the [public archive](JournalPolicyArchive.swift) for this rule. It retains up to 32 reviews across all rules, including reviews that outlived their detailed records. Where a complete observation exists, forecast error is the absolute difference between predicted and observed site-hours closed.

**After the ballot** compares an adopted proposal’s forecast to measurements from the same village at three, seven and fourteen days. The village retains [up to eight records](../Village/ForecastReview.swift). A clock marks a pending horizon. A tick marks a completed one. The latest complete reading reports closed site **half-hours** and finished jobs. The observation continues after the policy ends and includes other changes in the village. It cannot establish how much of the outcome the rule caused.

Two measurements have different starting points.

- **Public target** records what the village set out to achieve. It covers three full watched days after adoption, or two for a trial with an early review. A repeal can end the trial early. The [public record](../Village/CouncilMemory.swift) retains the original target and reports the outcome. A successful review alone cannot establish how another policy would have performed.
- **From the vote** is available for a [retained forecast](../Village/CouncilProjection.swift). The two simulated paths start with the same village at a model decision. One keeps the ordinary queue and the other assumes the proposal applies immediately. The observed path includes any delay before adoption. Its hours column shows how much of the 72-hour window has elapsed. Closed hours add up across sites and can exceed elapsed hours.

## Community health

The [daily readings](JournalCommunityHealth.swift) follow watched dates, even if the family calendar skips an entire season overnight. Choose a day or a bar to read the values. The chart includes complete dates from the past twelve recorded dates. An incomplete first date and the current date can be viewed separately. Each row uses its own scale from zero. Trust is the mean across recorded relationships, initially 50 without an observed tie. A shopping dash distinguishes a missing reading from zero shortfalls. The wealth gap is the difference between the largest and smallest household coin balances.

## Deliberations

The [minutes](JournalMinutes.swift) group turns by the original motion number. A second debate about the same rule has a separate record. Each turn identifies its source, time, decision, available alternatives and recorded reason where available. A **Changed vote** belongs to the same person reconsidering their position. The current balance of votes can differ from an earlier [dated tally](../Village/CommunityHeadline.swift). The companion retains up to 48 council entries. The first entry of a long discussion can age out.

**Society → AI Activity** links a retained council decision back to these minutes. A link from a speaker’s decision opens that resident’s current civic views. **Neighbours** marks an authored decision. The local model name identifies an accepted model choice. Private drafts stay in the worker.

## Read a forecast

When an accepted decision carries [comparison data](../Village/PolicyEvidence.swift), choose **3 days**, **7 days**, **14 days** or, on newer comparisons, **30 days** in the [forecast table](JournalPolicyForecast.swift). The first row keeps the rule in force when the decision was made. The original proposal and the same proposal with an amendment can appear separately. An old three-day receipt shows only its original measurements.

**Closed h** adds up hours across sites. **Jobs** counts finished work. **Homes** counts households still short at the last simulated morning shop. **Strain** measures how often the pressure test triggered. It does not estimate the probability of a household missing a meal. The comparison count adds the measured stress cases across the displayed paths once. Each horizon reads the same grid. These paths describe possible futures. The separate review uses what happened in the village. Open [Research → Forecasts](Research.md#compare-forecasts) to compare an enacted rule with a different proposal and the observed result at the same checkpoint.

## Repeat the checks

Use the [build guide](../../REBUILD.md) on Apple silicon. Run the following from the repository root. The first command uses a disposable village only. The second adds offscreen layouts using the signed saver’s artwork. Keep the build in a separate checkout when another version is running.

```sh
bash Mac/Tests/Stage22/Community.sh
bash Mac/Tests/Stage22/Community.sh "$PWD/Build/Stillwick.saver"
```

The [Stage 22 replay](../Tests/Stage22/Community.swift) follows seed 71 in Generations across twenty watched days. It checks all three sources of opinion changes, delayed votes, amendments, retention, held pages, attribution and reloading. Look in `Build/Stage22/Community` for **CivicViews**, **CommunityLive**, **VillageMemory**, **OfferingTerms**, **FreshBallot** and **Answer**, including the compact versions. The [forecast layouts](../Tests/Stage22/CommunityFixtures.swift), **ModelReadings** and **ModelAndBanners** use scripted measurements to test layout. The [meter tests](../Tests/Stage22/CommunityMeter.swift) exercise attached and detached layouts at 1024 × 768, 1728 × 1117 and 3440 × 1440.

For recorded model output, supply the path to an isolated policy trial’s saved village as a second argument after the saver path. With a retained multi-day comparison, look for **LocalSpeaker** and **LocalForecast3**, **LocalForecast7** and **LocalForecast14**. The gallery never starts a language model. It reads the saved receipt. If the recorded proposal takes effect, a separate copy continues under resident rules until the fourteen-day mark and shows the latest comparison in **LocalFollowup**. A vote can fail. **Observation** always uses a scripted seven-day reading.

### 1 January 2027 · M3 Pro

The offscreen replay on macOS 27.3.1 recorded 92 council choices, a question and answer, an amendment accepted for a fresh ballot and four public lessons in twenty watched days. Changes from all three sources appeared in memory. Sixteen civic changes reached the top of the saver stack. The [earlier feed suite](../Saver/Feed.md#replay-offscreen) also checked five needle movements at 30 frames per second with Reduce Motion off. These checks cover drawing and ordering. They do not measure sustained power or visibility on a physical monitor.

In the [fresh Qwen3 14B trial](../Tests/Deliberation.md#one-real-negotiation), Ida accepted Aya’s request to put closed sites first. The new ballot secured three more supporters. The recorded proposal and the subsequent simulation both showed eight finished jobs and zero closed site-hours at fourteen days. The vote, forecast and follow-up are separate entries.

In a separate Qwen3 14B trial, Jules proposed protecting household savings. The forecast compared 4,194,304 cases across four paths. At fourteen days, the ordinary queue and the savings proposal each projected 219 site-hours closed. Sharing the cost projected 225.5. All four paths projected nine jobs finished and one household still short. In a continuation under resident rules the original forecast did not carry into an enacted policy. The test measured no fourteen-day outcome for this proposal.

### Earlier gallery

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
