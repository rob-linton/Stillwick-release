# The live journal

In Stillwick’s leaf menu, choose **Screen Saver Overlays**. Each switch applies on the next full saver launch. The [menu](../App/VillageOverlayMenu.swift) stores these choices in the companion’s preferences and the [handoff](../Transport/SceneFile.swift) carries them to every street. They stay outside the family register.

- **Welcome Scroll** places the introduction on the leftmost street.
- **Live Journal Banners** shows occasional lines from the [village record](../Village/Bulletin.swift). Each includes the village time, topic and street when known.
- **Local AI Meter** shows a [brass dial](FeedGauge.swift) from launch while the companion’s local AI is enabled. Hiding the meter leaves the worker and [Live page](../App/Journal.md#local-ai) alone.
- **Show on Every Display** repeats the banners and meter across the village. Clear it to keep them on the leftmost street. One clock, one worker and one soundtrack serve all displays.
- **Hide All Overlays** clears the three visibility switches. **Show All Overlays** restores them. Neither changes which streets show the banners and meter.

The macOS saver options still control sound. When the companion is closed the demonstration uses the saver’s own journal settings and has no AI worker.

## Reading the dial

The needle measures time spent ranking choices completed in the last 60 seconds of uptime. The [rolling measurement](../Village/AIWorkload.swift) includes attempts that used the worker even when no choice was accepted. Major marks after zero run from 1 µs through 10 and 100 µs, then 1, 10 and 100 ms. Each step represents ten times as much work. The needle stops at 100 ms. The numerical readout continues above that. This scale shows very small changes and does not represent a percentage of total Mac CPU usage.

An idle worker begins with the needle at zero. The second line shows the most recent accepted decision once one is available. It remains there after earlier work leaves the rolling window. The existing renewal carries changed readings. The [meter](FeedPerformance.swift) reuses its image between changes and runs no timer of its own.

## Banner timing

The [saver view](StillwickSaverView.swift) offers the most recent entry on its existing host callback. The [strip](FeedLayer.swift) accepts an entry under three seconds old. Each stays for eight seconds including the fades, with at least five seconds clear between entries. No queue replays old events. A portrait display can place the strip beneath the scroll. When space runs short the strip stays hidden.

The [drawing](FeedDrawing.swift) combines the seal, border and type in one small image. Core Animation lifts and fades it once. Reduce Motion keeps it still during the fades. Expiry, suspension and dismissal release the layer. The desktop and the settings preview draw neither entry nor animation.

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

The [preview](../Tests/Stage13/FeedPreview.swift) draws Live and Places at two sizes and the strip over three aspect-filled posters. Compare `Skygarden1470.png` and `East3440.png` to check the timing with and without the scroll. Compare `CatchUp.png` with `Compact.png` to check that a page receiving its first events reaches the same view as a freshly opened page. Omit both arguments to run the checks alone. The replay uses isolated temporary registers for Places and the [owner test](../Tests/Stage13/FeedOwner.swift). It does not install software, change preferences or measure display power.
