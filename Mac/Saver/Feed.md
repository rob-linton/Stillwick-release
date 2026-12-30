# The live journal

The full screen saver shows an occasional line from the [village record](../Village/Bulletin.swift) on the same display as the welcome scroll. It carries a village time, topic and street when known. Open **Screen Saver → Stillwick → Options** and clear **Show live journal entries** for an uninterrupted view. This preference leaves the sound setting and the [companion’s Live page](../App/Journal.md#watch-the-village) alone.

The [saver view](StillwickSaverView.swift) offers the most recent entry on its existing host callback. The [strip](FeedLayer.swift) accepts an entry under three seconds old. Each stays for eight seconds including the fades, with at least five seconds clear between entries. No queue replays old events. A portrait display can place the strip beneath the scroll. When space runs short the strip stays hidden.

The [drawing](FeedDrawing.swift) combines the seal, border and type in one small image. Core Animation lifts and fades it once. Reduce Motion keeps it still during the fades. Expiry, suspension and dismissal release the layer. The desktop and the settings preview draw neither entry nor animation.

When the companion reports a local AI decision, a small [tab](FeedPerformance.swift) tucked beneath the scroll shows how long the last accepted ranking took. The value stays still between decisions and updates on the existing callback. It stays hidden until a measurement arrives, when local AI is off, or when the two drawings would overlap. **Show live journal entries** controls both the entries and this reading.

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

The [preview](../Tests/Stage13/FeedPreview.swift) draws Live and Places at two sizes and the strip over two aspect-filled posters. Compare `CatchUp.png` with `Compact.png` to check that a page receiving its first events reaches the same view as a freshly opened page. Omit both arguments to run the checks alone. The replay uses isolated temporary registers for Places and the [owner test](../Tests/Stage13/FeedOwner.swift). It does not install software, change preferences or measure display power.
