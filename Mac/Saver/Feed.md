# The live journal

In Stillwick’s leaf menu, choose **Screen Saver Overlays**. Each switch applies on the next full saver launch. The [menu](../App/VillageOverlayMenu.swift) stores these choices in the companion’s preferences and the [handoff](../Transport/SceneFile.swift) carries them to every street. They stay outside the family register.

- **Welcome Scroll** places the introduction on the leftmost street.
- **Live Journal Banners** shows the latest two decisions, state changes, mind updates or forecasts, with the watched day and village time of each. The family calendar can advance faster than the watched days in Generations.
- **Local AI Meter** shows one [brass dial](FeedGauge.swift) beneath the welcome scroll while the companion’s local AI is enabled. If you hide the scroll, the dial stays in the upper-left corner of the same street. Hiding the meter leaves the worker and [Live page](../App/Journal.md#local-ai) alone.
- **Banners on Every Display** repeats journal entries across the village. By default they stay on the leftmost street. The meter always appears on one display. One clock, one worker and one soundtrack serve all displays.
- **Hide All Overlays** clears the three visibility switches. **Show All Overlays** restores them. Neither changes which streets show the banners.

The macOS saver options still control sound. When the companion is closed the demonstration uses the saver’s own journal settings and has no AI worker.

## Reading the dial

The needle measures elapsed time spent ranking and planning choices completed in the last 60 seconds of uptime. The [rolling measurement](../Village/AIWorkload.swift) includes attempts that used the worker even when no choice was accepted. Major marks after zero run from 1 µs through 10 and 100 µs, then 1, 10 and 100 ms, followed by 1 and 10 s. Each step represents ten times as much elapsed time. The needle stops at 10 s. The numerical readout continues above that. This scale shows very small changes and does not represent a percentage of total Mac CPU usage.

An idle worker begins with the needle at zero. The second line shows the most recent accepted decision once one is available. For a [planned choice](../Village/Foresight.md) it includes the number of simulated paths in complete comparisons. Parallel tasks share the same elapsed interval. It remains there after earlier work leaves the rolling window. The existing renewal carries changed readings. The [meter](FeedPerformance.swift) reuses its image between changes and runs no timer of its own.

## Journal layout

An **AI decision** appears when the village applies a [ranked choice](FeedDecision.swift). For example, the model can select Otto from five candidates for tea with Bea. A single reply can also select an evening visitor. A suggestion that expires, a rule choosing the same person and a timing sample are all insufficient evidence for a decision banner.

A **State change** follows the effects of those decisions. The [comparison](FeedEffects.swift) can show Bea’s affinity for Otto rising from 7 to 14 after tea. The reverse relationship has its own value. Other changes include food in a recipient’s pantry, lessons and memories of a place. For [a goal the model selected](FeedPlan.swift), the rules can defer the plan, change its status or charge the household on completion. A banner describes the recorded outcome. It cannot say how a different guest or plan would have changed the village.

A **Mind update** reports a recorded learning or reflection event, including changes to trust, expected need, confidence, grief, worry or personal intentions. People can learn from ordinary encounters on days with no planning work. An **AI forecast** at 01:00 can show a predicted meeting from that night’s accepted outlook. Predictions can be wrong. Both [new entries](FeedLearning.swift) use the two existing rows. Applied choices and their measured effects take precedence at the same time. Open [Mind](../App/Journal.md#explore-one-mind) for a resident’s own estimates and memories.

The [saver view](StillwickSaverView.swift) shares one [comparison](FeedChange.swift) across the displays. It runs on the existing callback when the village crosses a half hour. It keeps a previous snapshot and two lines in memory. On launch or after a gap it recovers available decisions and plan records, leaving out numerical changes without consecutive observations. The [worker](../Playback/TeaWorker.swift) needs two seconds of input inactivity in a confirmed full saver session or two minutes on the desktop. Both require suitable power, temperature and load. A short preview can show earlier decisions. A fresh demonstration without an AI history starts with no cards.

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

The [preview](../Tests/Stage13/FeedPreview.swift) draws Live, Places and Mind at two sizes, the additional Beliefs, Memories and Character sections, and the strip over three aspect-filled posters. The separate `Skygarden1728Overnight.png` shows the two retained rows and a fresh measurement from the [overnight search](../Tests/Stage13/FeedOvernight.swift). The backdrop is the day poster used for layout proofs. Compare `Skygarden1470.png` and `East3440.png` to check that the first street shows the meter and both entries and the other street stays clear. Compare `CatchUp.png` with `Compact.png` to check that a page receiving its first events reaches the same view as a freshly opened page. Omit both arguments to run the checks alone. The replay uses isolated temporary registers for Places and the [owner test](../Tests/Stage13/FeedOwner.swift). It does not install software, change preferences or measure display power.
