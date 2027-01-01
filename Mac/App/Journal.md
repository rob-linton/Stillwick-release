# Village Journal

Open **Village Journal…** from the companion’s leaf menu. **Live** follows the running village. The other pages stay still until you refresh or close the journal. Browsing never advances the clock, starts a player, calls the local model or changes a resident’s memory.

## Watch the village

Choose **Live** to follow the last twelve village reports alongside up to twelve recent reflections, negotiations, changes of character or civic views, changes to arrangements, council minutes, inquiries, research updates and public projects. The newest line sits at the foot of the page in indigo. Each report gives the village time and family date, with the street when known. A visit, delivery or new project can share a moment with other activity. The [report](../Village/Bulletin.swift) selects one fact at that moment. It leaves quiet intervals blank.

The [timeline](JournalLiveHistory.swift) keeps a report, a public project, council minutes and a personal decision together when they coincide. An accepted council choice appears once, with the source recorded at the time. A map marks project entries. Live keeps the last project update at a given tick. The separate [Proposals page](#follow-a-proposal) shows all retained turns. A brain marks an accepted reflection or a change to an arrangement. When a decision creates, accepts or declines a proposal, the change takes that line. It gives the watched day and time, since the family calendar can move faster in Generations. A reflection can record somebody’s preference even when the meeting they want never takes place.

Scroll back or choose **Hold page** to keep reading without losing your place. **New entries** appears when the village has moved on. **Follow latest** returns to the current reports and reflections. The running village can replace older entries while you read.

The [Live page](JournalLivePage.swift) listens to the [companion](../Playback/VillageRuntime.swift) only while visible. It receives the recent entries and family date when you return, then changes as they arrive. A paused village stays still. The [full saver](../Saver/Feed.md) uses the space below the meter for applied AI decisions and changes to relationships, supplies, memories and goals. The Live page keeps its broader view of village events. The desktop stays clear.

### Local AI

The [reading](JournalPerformance.swift) beside **Around the village** shows how long the [local worker](../Playback/TeaWorker.swift) spent ranking options and planning the latest decision the village accepted. A [forecast](../Village/Foresight.md) also shows how many futures the worker compared in complete rounds. **µs** means microseconds, or millionths of a second. Hover over it for the number of decisions and their mean duration since the companion started. Holding the page keeps your place while this reading continues to update.

**Awaiting first decision** is normal. The worker needs a scheduled choice, external power and enough spare capacity. It waits two seconds without input in the full saver and two minutes on the desktop. Turning off local decisions shows **Off**. Ordinary schedules, ties without a winner, cancellations and discarded results add no samples. The last measurement stays in place between choices. [Session totals](../Village/AIPerformance.swift) live in memory and clear when you quit the companion.

When the companion reports a [local language model](JournalLanguage.swift), **Planner** stays beside the heading. During a search its count shows the CPU futures completed so far. The total elapsed time for a decision can include ranking, forecasting and language model work that overlap. A separate row below gives the model name and its status. **Thinking** means the model is processing a request. **Ready** can show the last measurement between requests. The row also reports loading, paused and unavailable states.

**Live** labels show the current request. **Last** labels show the most recent completed request. **Speed** measures draft tokens generated per second. **Prompt** gives the number of tokens sent to the model and **Output** counts draft tokens generated so far. **Elapsed** runs from the prompt to the latest sample. **Last inference** gives the completed duration. Both times exclude model loading.

While the model is thinking, the [status line](../Village/CognitionDisplay.swift) identifies its current subject. Between requests it gives the reason for waiting and, when known, the time since the last completed run. **Queued** counts remaining candidates for this village half hour. The village reconsiders them at the next boundary. **Runs today** counts completed requests in the current model session on this watched day. A completed request can still fail the village’s admission checks.

**LLM active** gives the [share of the past sixty seconds](../Village/InferenceTelemetry.swift) spent processing requests, including ongoing and interrupted work. It excludes loading the model. The saver’s GPU dial measures separate forecast batches. Neither reading gives system-wide GPU utilisation.

**MLX active** shows memory allocated by MLX at the latest sample. **MLX peak** shows the highest allocation since this local worker started. Both use mebibytes (MiB) and cover only the worker’s MLX allocations. Older recordings with only a peak measurement omit the active column. A dash marks an unavailable reading. The journal requests no model work and stores no transcript.

## Research

Choose [Research](Research.md) to follow an inquiry, see how each resident judged an earlier policy, compare forecasts with observed results and browse the public archive. **Field Notes** is now the last section of Research. Links from Chronicle still open the relevant account.

## Community

Choose **Community** for representatives, deliberations, policies, forecasts, reviews and changes in household conditions across watched dates. [Civic views](Community.md#civic-views) shows how a person’s experiences, neighbours and earlier public decisions shaped their priorities. Select a policy to see its amendments, questions, evidence and public record.

During a research task, the status line gives the [current phase](../Village/ResearchLedger.swift), the number of completed reviews used and, when available, the forecast horizon. **Latest policy forecast** on Live reports how many GPU stress cases the worker compared. The **Personal goals** time measures a separate Metal batch. [Read the council pages](Community.md) for the difference between a target and a model forecast, the dates of each measurement and the reproducible offscreen check.

## Follow village life

Open **Society** and choose a section. The [seven pages](JournalSociety.swift) use a single snapshot, including the measurement on AI Activity. Press **Refresh** or ⌘R to bring them up to date. Day and time here refer to the watched clock. A leap in the family calendar cannot by itself complete an arrangement.

- **[Conversations](JournalConversationPage.swift)** groups public sentences by the two residents who exchanged them. Read in time order, with the speaker and model beside each turn. This is a partial transcript from the newest 48 personal decisions. A valid decision can arrive without a sentence. In that case the decision stays on record and no sentence appears. The heading follows the latest arrangement linked to a retained turn.
- **[Decisions](JournalDecisions.swift)** puts negotiated arrangements first. Select two neighbours to follow the [sequence of events](JournalDecisionTrail.swift) in time order. Each person can have a different aim. Read the other options that were available, the obstacle that disrupted the plan, any counteroffers and what actually happened. A missing goal or menu may have left the recent record. A stated aim or memory cannot establish why the model chose an option.
- **[Personal Plans](JournalResidents.swift)** shows the chosen resident’s immediate, weekly and seasonal aims, who else is involved and progress credited to events in their life. Longer plans can survive a change of mind. Scroll down to see [seven current priorities](../Village/PersonalValues.swift) including fairness, independence and belonging.
- **[Commitments](JournalCommitments.swift)** follows each proposal through the reply and any attempts to find time. The most recent change appears first. An accepted invitation may still be postponed or fall through. A kept appointment shows the [recorded meeting](../Village/VillageStories.swift) with a street and date while those details remain available.
- **[Relationships](JournalConnections.swift)** places one resident in the centre. Choose an outer portrait for the central resident’s view of that person. **Reverse** swaps their roles when the other perspective is known. Arrows page through groups of six. The [scores and shared history](JournalTie.swift) show the current values and recent arrangements. Trust, affection, reliability and respect start at 50. A dash beside attraction means the pair is ineligible for courtship. Under **Current expectations**, [estimates](../Village/SocialInference.swift) of caution, willingness to repair a relationship, affinity and reliability move back towards neutral between encounters.
- **[Knowledge](JournalKnowledge.swift)** traces a report to the original witness and the person who passed it on. Each date belongs to the corresponding event. The confidence score can fall on retelling. It describes how much weight the listener gives the report.
- **[AI Activity](JournalActivity.swift)** pairs the latest available planner, GPU forecast and model measurements with a separate account of the retained decisions and their outcomes. Counts cover a moving window, up to 48 decisions, 32 arrangements and 64 reports. The GPU time covers one Metal forecast batch. The percentage beside it estimates how many goals may be reached within four seasons. For measurements during a request, choose **Live**.

For an example, open the [paid delivery preview](../Scenes/Cooperation.md). Nora promised Noel a meal. The post needed the hour, so Nora asked Aya for help. Aya named a price, Nora agreed and Noel accepted the change of supplier. The [household records](JournalHousehold.swift) show a portion from Aya to Noel and a coin from Nora to Aya only after the delivery. Follow the agreement in Decisions, the actual handover in Chronicle and the three accounts in Families.

To reproduce the views, follow the [offscreen replay](../Saver/Feed.md#replay-offscreen). The scripted conversation tests use a disposable village. A [local model recording](../Saver/Feed.md#local-model-gallery) supplies separate previews with actual generated dialogue when available.

## Explore one mind

Open **Mind** and choose a current resident in the left column. The selection is shared with **Families**. Use **Refresh** to read a new snapshot. This [page](JournalMind.swift) runs no worker, clock or live subscription. A new resident has a separate mind even after taking over someone else’s trade.

- **Outlook** shows the current intention, its start on the family calendar and the progress recorded so far. A night without progress counts once even when Generations advances the family calendar by a season. When available, the [overnight forecast](../Village/OutlookText.swift) shows an expectation of contact and the record of previous forecasts. Look below the six feelings for recent recorded changes.
- **Plans** shows [choices recorded for this resident](JournalMindPlans.swift) from the local language model, newest first. A bookmark by a name marks a resident with a plan. Each entry gives the watched day and time, selected action, model, suggested follow-up and whether the model changed the planner’s choice. A follow-up may influence a later opportunity. A meeting or delivery can still fall through. Memory times identify experiences supplied to the model and cannot establish why it chose an option. Details can fade while the time remains on record.
- **Reflections** shows [personal judgements](JournalMindReflections.swift) by the selected resident among the village’s [last 48 records](../Village/CognitionRecord.swift). A brain marks a resident with an entry. Each one gives the model, watched time, decision, follow-up aim and any cited experience. Choose the other resident to see whether they reflected on the same encounter. Entries that require the name of a departed neighbour are omitted.
- **Beliefs** shows this resident’s [estimates](JournalMindBeliefs.swift) of other people. Choose a name to see that neighbour’s own estimates. The latest prediction error compares cooperation observed in an encounter with the previous expectation. The other person may remember the same event differently. An initial need score of 50 can simply mean no relevant evidence.
- **Memories** lists up to 32 retained [personal experiences](JournalMindMemories.swift), newest first. A repeated encounter can strengthen an existing memory. Counts belong to the retained trace and can restart after a memory fades. [Lessons from experience](JournalMindPractice.swift) shows estimates for completed plans and finding company at a place. The effective counts halve after 64 trials when a new observation arrives.
- **Character** shows six current personality ratings and five values. [Changes through experience](JournalLessons.swift) shows the before and after ratings, the experience and the other person involved, when known. A meeting can contribute to learning without moving a whole point. Trust, confidence, need, emotion and value scores each run from 0 to 100. They describe the state of the model. The progress ring and the estimates under Memories use percentages.

The [offscreen checks](../Saver/Feed.md#replay-offscreen) include the smallest supported journal window for Outlook. Separate optional recordings supply real local plans, reflections and performance samples for the language model previews.

## Follow a proposal

Open **Places → Proposals**. This [index](JournalProposals.swift) includes ideas that have no building yet. Choose one of the competing projects or a recent outcome. The heading shows who raised the issue and what they observed. Check the support, objections, volunteer, two kinds of contribution and remaining obstacle. An offer of money only becomes a payment when the village approves an order. A contributor can request another day. The order waits for a reply or the release of that pledge. The payment line gives the watched day and time. The leadership figure is the organiser’s current standing across retained proposals. Older results eventually leave that record. A completed project includes [current trust and reliability](JournalProjectTrust.swift) where the village still retains those opinions. Other experiences can affect the ratings too.

The [history](JournalProposalTrail.swift) gives each speaker, the available alternatives, pledges and withdrawals, inspection, charges, shifts and outcome where recorded. **Neighbours** is the local fallback, **Village** marks a change recorded by the simulation and a model name marks an accepted model choice. A displayed goal belongs to that decision. The timeline holds up to 48 events across 10 recent proposals. The oldest entries can leave before a project closes. **Society → AI Activity** links a retained civic choice to its proposal. A resident can also wait without opening one.

Use [the offscreen check](../Tests/Stage20/CivicJournal.sh) after [building the saver](../../REBUILD.md). With no arguments it tests the synthetic village alone. The first argument adds PNGs of the journal, Live page, AI Activity and the two banners. The second adds views of a saved local trial in the same folder. Use only the disposable test export.

```sh
bash Mac/Tests/Stage20/CivicJournal.sh "$PWD/Build/Stillwick.saver"
# Optional after recording a local run with STILLWICK_CIVIC_PROOF
bash Mac/Tests/Stage20/CivicJournal.sh "$PWD/Build/Stillwick.saver" "$PWD/Build/Stage20/LocalTrial.json"
```

Inspect `Build/Stage20/CivicJournal/Proposals.png`, `ProposalsCompact.png`, `ProposalsLive.png`, `ProposalsActivity.png`, `ProposalsBanners.png` and the matching `Delay` and `Outcome` files. These [scripted choices](../Tests/Stage20/CivicJournal.swift) use the Qwen3 14B label to check the layout and make no model requests. Only `LocalTrial` files use the supplied trial. A village save contains no live meter sample, so the banner layout uses an idle meter.

## Follow a place

Choose **Places** and select a landmark by name and street. The illustration uses the saved state, season and clock. **Projects** shows progress, the initial contributors, the latest parcel if one was used, and any remaining materials. **Legacy** follows the keeper, previous keeper and surviving memories. Each [entry](JournalPlaceEntry.swift) reads the same snapshot as the other reference pages. Use **Refresh** to bring them up to date.

## Follow the morning post

Choose **Stories** and open a plan. Pick a person from **All residents** to see just the plans they made or helped with. **Families** links back to the same stories. Each [timeline](JournalStoryPage.swift) follows one plan from its first surviving entry. Steps at the same time appear together. Select a letter or parcel to follow it across the streets.

**Post Office** shows who sent each item, who should receive it and how far it got. The [envelope](JournalEnvelope.swift) carries the writing or packing date. The stamp uses the current season’s picture. The [route](../Village/MailDispatch.swift) appears at takeoff. Delivery and opening are separate entries. Links between letters require a [recorded reply](JournalPostFacts.swift) with the same plan and reversed correspondents. The journal keeps no invented dialogue.

**Ambitions** puts open plans first. The [account](JournalAmbitionPage.swift) shows the quoted price until the visit settles the purchase. A family with enough saved when they write can still need that money for a meal later. Delays count recorded overnight deferrals. The log cannot explain every wait. **Research → Field Notes** links to the latest plan. Its source describes the [morning choice](../Village/MorningPlans.swift) alone. Rules handle the post and visits.

The village keeps ten plans, including up to three underway, with their letters and replies. The [post log](../Village/PostOffice.swift) holds up to 60 steps shared across all ten. The journal flags missing beginnings. When an old plan leaves, its letters leave too. A [bookmark](JournalPostLinks.swift) for a missing entry leads to a notice and a way back to recent entries.

## Follow a favour

Choose **Chronicle → Favours**. Pick an entry with a return gift or a gift passed on to a third neighbour. The prose links the two dates only when the earlier transfer survives in the record. Select **On-device model** or **Village rules** beside the entry to open its [Field Notes](JournalChoice.swift). A longer sequence appears in gift order, with the giver, recipient and source of each choice. A visit between the same two residents is insufficient evidence of a link.

- **Chronicle** interleaves family milestones with the [32 most recent completed encounters](../Village/VillageStories.swift). Browse all years or choose a year and season. **Gatherings** includes arrivals by airship. A harvest feast also appears under **Favours** because the host shared one portion with the first guest. The four latest recorded quarters include fruit picked and delivered, fish landed and loaves given. Earlier quarters can still show family events.
- **Families** lets you find someone by name or follow links from the chronicle. **Household** shows who shares a home, its balance and pantry, income and spending since midnight, relatives and teachers. The 12 most recent household transfers supply the individual’s list of exchanges. These credits circulate separately from the market tills. **Company** shows the resident’s three strongest surviving ties, their own market memories and recent encounters. **Life & work** includes public milestones and a filter for lessons, succession and retirement.
- **Market** shows grain at the field and mill, sacks ready to travel, flour at the bakery and loaves on the counter. Choose **Recent work** for the last 36 entries or a repair number to follow the recorded steps in order. The [repair log](../Village/RepairLog.swift) keeps 64 linked entries in total. The oldest repair can be incomplete. The running village saves at short intervals. A tool advancing more than 36 market events between commits can lose older details.
- **Research → Field Notes** shows each recent encounter, [the baker’s midday choice](JournalHelp.swift), the latest recorded tea choice and surviving eyewitness memories. The source describes how the village selected an action. Model inputs alone cannot establish which input changed the decision. A separate rule controls [winter gifts](../Village/Seasons.md).

## What the records mean

[Profiles](JournalProfiles.swift) describe sociability, generosity and curiosity from the resident’s own traits. Closest ties use that person’s affection, then distinct dates of contact. Affection can be one-sided. Only current role holders can see the corresponding market memories. A market day counts a day watched. The family date can move to another season overnight in Generations.

[Stories](JournalStories.swift) use saved identities, times and street assignments. An appointment first appears when it settles. Earlier encounters may disappear when the record fills. The family register keeps older milestones and names. Archived profiles never borrow a new resident’s finances or memories. Upgrades start new records at the migration date without reconstructing earlier gifts or meals.

[JournalWindow](JournalWindow.swift) takes a snapshot from the companion and asks a cancellable task to gather history and prepare the seasonal picture. [JournalArchive](JournalArchive.swift) uses the [owner’s storage queue](../Transport/VillageStore.swift) for at most 64 records per page. Decoding happens after the queue is released. There is no second SQLite connection. Current residents and recent events take precedence over the archive. A missing, invalid or unrelated archive leaves the current snapshot available with a warning.

[JournalView](JournalView.swift) connects the [chronicle](JournalChronicle.swift), [family browser](JournalFamilies.swift), [market ledger](JournalMarket.swift), [morning post](JournalMorningPost.swift) and [research notes](JournalResearch.swift). [JournalArt](JournalArt.swift) uses the bundled artwork. No journal page runs inside the screensaver.

## Check the pages

On Apple silicon, after building the companion, run the [post replay](../Tests/Stage12/JournalChecks.swift) from the repository root. Over 64 watched days it uses direct rankings on eligible even days and ordinary rules otherwise. It checks [links and attribution](../Tests/Stage12/JournalLinks.swift), in-flight mail, payments, expiry and reopening the register. This comparison bypasses physical idle admission. It does not measure installed energy use.

```sh
d=Build/Stage12/Journal
mkdir -p "$d"
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -whole-module-optimization -parse-as-library -Onone \
    Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Playback/TeaWorker.swift Mac/Transport/VillageStore.swift \
    Mac/App/Journal*.swift Mac/Tests/Stage12/Journal*.swift -o "$d/Check"
"$d/Check" "$PWD/Build/Stillwick.app" "$PWD/$d/Proof"
```

Review the PNGs in `Build/Stage12/Journal/Proof`. The [offscreen renderer](../Tests/Stage12/JournalPreview.swift) uses an unordered window and never opens the installed companion. Omit both arguments to run the checks alone.

Replace `Stage12` with `Stage11` in both paths to check the [earlier replay](../Tests/Stage11/JournalChecks.swift). It checks that pending meetings are absent, cause links stay ordered, people keep the correct homes and accounts, and reopening the register gives the same snapshot. See [the earlier verification record](../Tests/Seasons.md) for the temporary register, concurrent save and offscreen window checks.
