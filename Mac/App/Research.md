# Research in the Village Journal

Open **Village Journal… → Research** from the companion’s leaf menu. Like [Community](Community.md), the page uses the snapshot you opened. **Refresh** brings in the latest records. **Live** follows new entries while you read. Browsing never starts an experiment or alters the village.

## Follow an inquiry

Choose **Inquiries** and select the question by its opening date. The [case page](JournalInquiry.swift) shows who raised it, the investigator when appointed, the evidence, and the outcome when known. Choose a person to inspect their record or select **Policy record** to follow the proposal in Community.

An investigator may check the same underlying review twice. Repeated reports appear separately from independent records. Where the inquiry compares two observations, each number covers two watched days. For wealth inequality the number is the largest gap in that window. The result of checking the original concern can differ from the later result of trying a remedy. A finding alone cannot enact a rule.

The village retains the current case, up to ten closed cases and 32 recent [inquiry events](../Village/InquiryLedger.swift). The case summary can outlast its detailed minutes. The saver shows a short [account of a change](../Saver/FeedResearch.swift) under the AI meter, subject to the usual banner settings.

## Read a resident’s record

**Residents** shows a person’s own predictions of whether a trial would reach its public target. The [record](JournalTrackRecord.swift) keeps the vote and the prediction separate. A resident may support a rule while doubting that it will achieve its aim. The confidence change belongs to the prediction. A trial that ends early has no final result to score.

Subject assessments ask a different question. Across completed trials in each subject, how often did the person support a successful rule or oppose one that missed its goal? The [score](../Village/EarnedExpertise.swift) adds two hits and two misses before computing the percentage. A first hit therefore earns 60 points. A dash marks a subject without evidence. The count beside each bar includes only actual decisions. The [research ledger](../Village/ResearchLedger.swift) keeps up to 48 recent individual judgements across the village. Older assessments can still contribute to the totals.

## Compare forecasts

**Forecasts → Ballots** starts with a policy adopted after a measured forecast. Pick the same checkpoint for all columns. New comparisons cover 3, 7, 14 and 30 watched days. Existing three-checkpoint records keep their original measurements.

- **Alternative** uses the path picked in the menu above the table. The ordinary queue is the first alternative. The village saved these estimates at the ballot.
- **Adopted** shows the forecast for the winning rule, including any attached condition.
- **Observed** shows the village at the checkpoint, including any delay before adoption and any later votes. An empty measurement is a dash. Only the adopted path has a real follow-up.

The [comparison](JournalBallotReview.swift) adds closure time across sites. Completed jobs and closures accumulate since the ballot. Household shortfalls, the gap between household balances, unfinished projects, average trust and council confidence describe the [checkpoint](../Village/CommunityOutlook.swift). Confidence stays fixed on paths without new votes. **Strain** is a share of GPU stress cases. It does not give the probability of a missed meal. Count the grid for each path once, even when inspecting multiple horizons. [The meter](../Saver/Feed.md#reading-the-dial) reports the most recent completed comparison in the current session.

**Errors** shows observed closures and jobs minus the original estimates. The village records [signed errors](../Village/ResearchCalibration.swift) so residents can recognise persistent overestimates and underestimates. **Carts** takes a past contested order and [replays the same bids](../Village/AlternativeTrial.swift) under different priorities. Replaying the order leaves the real allocation unchanged.

## Trace a policy over time

In **Archive**, choose a policy or leave **All policies** selected. Each [record](JournalPublicHistory.swift) identifies the sponsor, terms, and whether the trial met its target or ended early. The chart groups up to 256 retained reviews chronologically. It shows the proportion of completed trials that met their own targets. Different rules can have different targets. Bars cannot establish that changing one rule caused a village-wide trend.

**Field Notes** retains the [encounters, favours and choices](Journal.md) previously available from the top bar.

## Repeat the checks

Use the [rebuild guide](../../REBUILD.md) on Apple silicon. Run these commands from the repository root. The first uses a disposable seed-71 village in Generations. The second adds offscreen previews using artwork in the built saver.

```sh
bash Mac/Tests/Stage23/Journal.sh
bash Mac/Tests/Stage23/Journal.sh "$PWD/Build/Stillwick.saver"
```

The [replay](../Tests/Stage23/Journal.swift) checks 40 watched days, the two-banner order across reopenings, Live hold and resume, retained records, archive totals, a save round trip and meter transport. It uses no local model. In `Build/Stage23/Journal`, inspect **Inquiries**, **Residents**, **Archive** and **FieldNotes** with their compact versions. **ForecastFixture**, **ErrorsFixture**, **CartFixture**, **LiveFixture** and **MeterFixture** use scripted values for layout. The peak test covers 33,554,432 cases. Those figures are unsuitable for benchmarking.

To inspect a separate, disposable model trial, pass its saved village JSON after the saver path. **TrialInquiries** shows the retained inquiry history. **TrialForecast** requires an enacted policy with a retained four-checkpoint forecast. A trial without a qualifying ballot produces no forecast preview. Use a clean output directory to distinguish successive runs.
