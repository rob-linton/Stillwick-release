# The live journal

In Stillwick’s leaf menu, choose **Screen Saver Overlays**. Each switch applies on the next full saver launch. The [menu](../App/VillageOverlayMenu.swift) stores these choices in the companion’s preferences and the [handoff](../Transport/SceneFile.swift) carries them to every street. They stay outside the family register.

- **Welcome Scroll** places the introduction on the leftmost street.
- **Live Journal Banners** shows the latest two inquiry updates, research findings, commitments, negotiations, council decisions, civic views, local plans, reflections, decisions, state changes, mind updates or forecasts, with the watched day and village time of each. The family calendar can advance faster than the watched days in Generations.
- **Local AI Meter** shows one [brass dial](FeedGauge.swift) beneath the welcome scroll while the companion’s local AI is enabled. If you hide the scroll, the dial stays in the upper-left corner of the same street. Hiding the meter leaves the CPU planner and [Live page](../App/Journal.md#local-ai) alone.
- **AI Meter on Every Display** repeats the same readings at the top left of the other streets. The welcome scroll stays on the leftmost street. One clock, one worker and one soundtrack serve all displays.
- **Banners on Every Display** repeats journal entries across the village. By default both the meter and the banners stay on the leftmost street. You can repeat either independently.
- **Hide All Overlays** clears the three visibility switches. **Show All Overlays** restores them. Both preserve the display choices for the meter and the banners.

The macOS saver options still control sound. When the companion is closed the demonstration uses the saver’s own journal settings and has no AI worker.

## Reading the dial

The [header](FeedModel.swift) names the local model selected by the companion. **Loading**, **ready**, **paused** and **unavailable** describe the model session. With **no LLM** the local planner still runs. When the model is absent, loading or stopped, **planner time** totals the elapsed time of planning attempts that ended in the last minute, including rejected work.

- **Live** means the model is processing a request. **Reading…** appears before the first generation speed sample. **tok/s** gives the average rate of draft tokens generated so far, excluding prompt processing.
- **Last run** keeps the completed request visible between decisions, even if the CPU is still comparing futures. **In** counts prompt tokens, **out** counts draft tokens and the time in seconds includes the prompt and any final selection work. Model loading is excluded.
- **MLX** gives active memory in MiB at the latest sample. The last sample follows release of the draft cache. Older recordings show **peak** when that is the only available measurement. Open [Village Journal → Live](../App/Journal.md#local-ai) to compare active and peak allocations.
- The [status line](../Village/CognitionDisplay.swift) names the subject under consideration. During a request the owner can identify [resident reasoning, community deliberation, policy forecast, outcome evaluation or memory consolidation](../Village/CognitionTaskTitle.swift). A policy forecast can begin before the model receives its prompt. The dial continues to measure the separate four-season forecast. Between requests it shows the reason for waiting and, when available, how long ago the last run finished. Its token count and speed stay fixed until another request starts.
- **Queued** counts remaining candidates in the current village half hour. **Runs today** counts completed model requests in this session on the current watched day. A request can finish without changing village state.
- **LLM active** measures the [share of the last sixty seconds](../Village/InferenceTelemetry.swift) spent processing model requests. This includes an ongoing request and time spent on interrupted work. It excludes loading, idle time and the separate Metal forecast.

**GPU batch** shows how many milliseconds the Mac’s GPU spent on Stillwick’s most recent [batch of forecasts](../Village/GPUIntentions.swift). The needle uses a fixed scale. The first major mark after zero is 8 µs, each successive mark doubles the time, and the midpoint is 64 µs (0.064 ms). The needle stops at 1.024 ms. The number continues above that. These measurements cover Stillwick’s Metal command alone. They cannot tell you how busy the whole GPU is.

When [research telemetry](../Village/ResearchLedger.swift) is available, the meter shows the current phase and how many past reviews informed the work. The history line replaces the personal outlook while research is in progress. **30 days** is the forecast horizon. The personal forecast still drives the dial. A [recorded model trial](../App/Research.md#repeat-the-checks) and a scripted meter layout serve different purposes.

**Last policy** appears when the session has a completed policy comparison. Its count comes from the [validated evidence](../Village/PolicyEvidence.swift). Each path contributes one grid of GPU stress cases shared across the three, seven, fourteen and, when available, thirty-day horizons. It stays in place between comparisons. Open [Community → Deliberations](../App/Community.md#read-a-forecast) to compare households, finished jobs and time closed across the paths at each horizon. The model’s token speed, recent activity, the policy count and the GPU time for personal goals have distinct units. The dial follows only the last of these.

The [needle and green arc](FeedSweep.swift) show the recent trend. The number and graph report each measured batch immediately. The [filter](FeedGPUTrace.swift) works in dial coordinates. Starting from the first batch, a running estimate moves one quarter of the way to each new reading. The needle target moves one quarter of the way to that estimate, capped at 5% of the arc per batch. Repeated packets and CPU-only changes add no samples. A missing batch reading or rewind resets the history.

Core Animation eases the needle and arc together over half a second. If another sample arrives early, the next sweep starts where the last one is on screen. Layout changes and Reduce Motion use the target directly. No animation timer or additional GPU forecast is needed.

Underneath the needle, **#** gives the batch number within the current village half hour. The [small graph](FeedGPUTrace.swift) shows the last twelve batches received, oldest to newest. It magnifies the recent range so you can see small differences even when the needle barely moves. A fresh CPU count adds no GPU points. A dash by **GPU batch** means there is no recent measurement. This includes a paused worker, a missing Metal device or a village with no open goals.

**Goals in 4 seasons** estimates the share of currently open intentions the villagers could complete within four seasons. The [companion](../Village/IntentionMeter.swift) combines simulated paths from all batches for that village half hour. This percentage is a prediction about the residents. Drawing a forecast never changes their goals, selects an action or generates a banner.

**CPU** counts simulated paths completed so far during a [search](../Village/Foresight.md). Afterward it shows the last accepted decision’s elapsed time and the number of futures compared, when available. Parallel tasks share that interval. The [meter](FeedPerformance.swift) receives measurements on the existing half-second renewal, reuses its image between changes and runs no timer of its own. Hiding the meter suspends the optional GPU forecast. The CPU planner can still make decisions.

**Plan** shows the number of futures compared and elapsed time for the whole decision, including any overlapping language model work. Model updates leave the needle and journal entries in place.

## Journal layout

[Inquiry and research entries](FeedResearch.swift) report published actions and outcomes. They include inspections, proposals for remedies, forecast errors, cart replays and changes in a resident’s confidence. A recorded investigation takes priority over a research update at the same instant, then the usual ranking applies. Two distinct watched times still occupy the two slots. Reopening restores the same priority order. Neither heading implies that a language model ran. The [Research pages](../App/Research.md) retain the fuller record.

A **Council AI** entry is an accepted language-model choice on a public question. **Council** covers a later consequence such as an election result or a review when the motion involved a model decision. The tally comes from that moment. Residents can subsequently change their votes. Rule-based decisions appear in [Community](../App/Community.md) and the Live page. The saver uses the existing two-row stack, with no new clock or per-display worker.

An amendment can pause voting until the sponsor accepts, declines or lets the offer expire. A resident can also wait for evidence or abstain. The [minutes](../App/Community.md#deliberations) preserve the question, any answer and each person’s recorded choices. Each **Civic views** entry gives a changed priority, the earlier and later scores and the recorded reason. These changes can follow shopping, public work, a lesson or a policy review without a language model. An applied decision or its recorded effect takes priority at the same instant. See [Civic views](../App/Community.md#civic-views) for the history.

A **Commitment** announces a change in a [recorded arrangement](../Village/CommitmentText.swift), from an invitation and a reply to an appointment kept or missed. The saver leaves public dialogue in the [Society pages](../App/Journal.md#follow-village-life) of the companion.

A **Negotiation** reports a [specific response](../Village/DecisionText.swift). A request for one coin and an agreement to pay it are separate decisions. A payment appears only when the agreed delivery succeeds. A **Mind update** can report a recorded change of character with the two ratings. The two rows share their existing position beneath the meter. For the whole sequence open **Society → Decisions**.

An **AI reflection** reports a [personal judgement](../Village/CognitionRecord.swift) the village has accepted. For instance, after receiving help a resident may decide to return the favour. A second resident can reach their own conclusion about the same encounter. Open [Mind → Reflections](../App/Journal.md#explore-one-mind) to see the model, follow-up aim and any cited memory.

A **Local plan** appears when the village accepts a [language model choice](../Village/ThoughtRecord.swift). **Next** gives the proposed action and **Follow-up** gives a purpose for a later opportunity. For example, Taro plans to check in on Flora and his follow-up is to help a neighbour. A plan alone never confirms that a visit took place. You can inspect the resident’s [Plans](../App/Journal.md#explore-one-mind) in the companion.

An **AI decision** appears when the village applies a [ranked choice](FeedDecision.swift). For example, the model can select Otto from five candidates for tea with Bea. A single reply can also select an evening visitor. A suggestion that expires, a rule choosing the same person and a timing sample are all insufficient evidence for a decision banner.

A **State change** follows the effects of those decisions. The [comparison](FeedEffects.swift) can show Bea’s affinity for Otto rising from 7 to 14 after tea. The reverse relationship has its own value. Other changes include food in a recipient’s pantry, lessons and memories of a place. For [a goal the model selected](FeedPlan.swift), the rules can defer the plan, change its status or charge the household on completion. A banner describes the recorded outcome. It cannot say how a different guest or plan would have changed the village.

A **Mind update** reports a recorded learning or reflection event, including changes to trust, expected need, confidence, grief, worry or personal intentions. People can learn from ordinary encounters on days with no planning work. An **AI forecast** at 01:00 can show a predicted meeting from that night’s accepted outlook. Predictions can be wrong. Both [new entries](FeedLearning.swift) use the two existing rows. Applied choices and their measured effects take precedence at the same time. Open [Mind](../App/Journal.md#explore-one-mind) for a resident’s own estimates and memories.

The [saver view](StillwickSaverView.swift) shares one [comparison](FeedChange.swift) across the displays. It runs on the existing callback when the village crosses a half hour. Between those boundaries it checks only the latest plan, reflection and negotiation timestamps and the latest changes to personal arrangements, civic views, council minutes and public projects. At a shared timestamp the last commitment change takes precedence, followed by a negotiation, a council entry, a shared project, an accepted plan and then a reflection. Repeated updates never add a duplicate. It keeps a previous snapshot and two lines in memory. On launch or after a gap it recovers retained changes, including character and civic ratings recorded at the time. It leaves out comparisons of household balances without consecutive observations. The [worker](../Playback/TeaWorker.swift) needs two seconds of input inactivity in a confirmed full saver session or two minutes on the desktop. Both require suitable power, temperature and load. A short preview can show earlier decisions. A fresh demonstration without an AI history starts with no cards.

A **Shared project** entry uses a recorded model choice or a later change to work that involved an accepted model decision. It names the site, distinguishes an offer from a payment and includes [the recorded vote count](../Village/CollectiveHeadline.swift) where available. Ordinary rule-driven projects stay in [the companion’s journal](../App/Journal.md#follow-a-proposal). Several project changes at one tick share one banner. The most recent eligible entry wins. The project history keeps the individual contributions.

The [column](FeedLayer.swift) uses the meter’s exact edges and the same gap below the meter and between entries. A short display can keep only the newest entry when needed.

Both entries stay visible through quiet periods. A new event slides in at the top. The [stack](FeedStack.swift) moves the former top entry down a single row and clips the departing entry at the lower edge. The motion lasts 0.48 seconds. There is no opacity animation or expiry timer. Reduce Motion, a fresh launch or a jump past several entries brings the pair into place directly.

Each [drawing](FeedDrawing.swift) fits up to three lines. The saver keeps the previous drawing while it moves and only typesets new entries. Suspension and dismissal clear both layers. The desktop and the settings thumbnail stay clear.

## Replay offscreen

From the repository root on Apple silicon, supply a built saver bundle and an output directory to the [replay](../Tests/Stage13/FeedChecks.swift).

```sh
d=Build/Stage13/Feed
mkdir -p "$d"
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -whole-module-optimization -parse-as-library -O \
    Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
    Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift \
    Mac/Playback/{SaverActivity,SaverHost,TeaWorker,VillageRuntime}.swift Mac/Transport/*.swift \
    Mac/App/Journal*.swift Mac/Saver/{VillageScroll,Feed*}.swift \
    Mac/Tests/Stage13/Feed*.swift -o "$d/Check"
"$d/Check" "$PWD/Build/Stillwick.saver" "$PWD/$d/Proof"
```

The [preview](../Tests/Stage13/FeedPreview.swift) draws Live, Places, Mind and all seven Society sections at two sizes, the additional Beliefs, Memories and Character sections, and the strip over three aspect-filled posters. Compare `CatchUp.png` with `Compact.png` to check that a page receiving its first events reaches the same view as a freshly opened page.

- `SocietyDecisions.png`, `SocietyDecisionsCompact.png`, `DecisionsLive.png` and `Skygarden1728Commitments.png` follow the same [paid delivery](../Scenes/Cooperation.md). `Learning.png` shows a child’s record of learning. These use [scripted choices](../Tests/Stage13/FeedAgreements.swift). The model name in this layout fixture tests the label, without running language inference.

- `Skygarden1470Searching.png` captures a real intermediate count from the [planner replay](../Tests/Stage13/FeedPlanning.swift) if a renewal observes one. The planner has yet to make the decision that will produce the two banners.
- `Skygarden1470.png` and `Skygarden1470Detached.png` show the completed search with both banners and the scroll on and off. The GPU readings come from the same replay. Without a supported device the GPU time shows a dash.
- `Skygarden1470Waiting.png` shows the planner before its first reading. `East3440.png` checks that the second street stays clear.
- `Skygarden1728Overnight.png` shows the two retained rows and a fresh CPU measurement from the [overnight search](../Tests/Stage13/FeedOvernight.swift). The backdrop is the day poster used for layout proofs.

Omit both arguments to run the checks alone. The replay uses isolated temporary registers for Places and the [owner test](../Tests/Stage13/FeedOwner.swift). It does not install software, change preferences or measure display power.

The `Society*.png` and `*Commitments.png` layouts use [scripted choices and sentences](../Tests/Stage13/FeedSociety.swift) in a fresh village. The script checks that a public sentence cannot leak into a saver banner, that holding the page survives a new commitment and that the graph keeps the two directions separate. The layouts provide no evidence of model output or inference speed.

### Local model gallery

To record an actual proposal and possible reply, connect external power and install the [local model](../Language/README.md). Build both bundles and compile the offscreen checker above. Choose a fresh directory under `Build/`. The [minute-long trial](../Tests/Stage18/SocietyTrial.swift) uses the market and east streets in a disposable Generations village. The checker replays the saved measurements without starting another model.

```sh
run="$PWD/Build/Stage18/SocietyGallery"
mkdir -p "$run"
STILLWICK_TEST_LLM=14 STILLWICK_SOCIAL_PROOF="$run/social.json" bash Mac/Tests/Stage18/check.sh
STILLWICK_LANGUAGE_PROOF="$run/social.json" Build/Stage13/Feed/Check "$PWD/Build/Stillwick.saver" "$run/Proof"
cmp "$run/Proof/Compact.png" "$run/Proof/CatchUp.png"
```

Inspect `ActivityProof.png`, `ActivityProofCompact.png`, `Skygarden1440Language.png` and `West3440Language.png` in `Proof`. `ConversationProof.png` and `ConversationProofCompact.png` appear only when the model produced a retained public sentence. Timing, wording and outcomes vary. The recorded snapshot can precede the appointment and its settlement.

To capture a new reflection, connect external power, install the [local model](../Language/README.md) and build both bundles. Choose an unused output directory. The [gallery script](../Tests/Stage16/recreate-gallery.sh) runs a disposable village, records both sides of the handoff, then renders those measurements offscreen.

```sh
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Stage18/ReflectionGallery --mlx 14 --reflect
```

Use `--mlx 8` for the compact model. Omit `--reflect` to capture a plan. Under `Proof`, compare `ThinkingCompact.png` with `LanguageCompact.png` to see the report before and after the request. Check the narrow meter in `Skygarden1024Language.png`, the detached meter in `Skygarden1470DetachedLanguage.png` and the subject during inference in `West3440Thinking.png`. `Plans` and `Reflections` appear when the corresponding record exists.

To reuse an existing run, set `STILLWICK_LANGUAGE_PROOF` to the path of its [JSON recording](../Tests/Stage13/FeedLanguageProof.swift) before running the offscreen check above. Include the saved `village`, the completed `sample` and optionally the `active` measurement and matching `activeVillage` taken while generating. Include `futures` and `microseconds` for a completed planning decision, `activeFutures` for progress while searching and the ordered `gpuPackets` from the same run to draw the trace. The active preview stops at the matching sample, before the new record arrives. Missing timings stay empty. The replay starts no language model itself.
