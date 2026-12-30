# Lighting the three streets

`VillageStage` adds `DayStage.stage` above the residents using the movie's crop and the same transform as the walking routes. `VillageDate` reads the saved village ticks. A fresh day begins at 06:00 and each village minute takes 30 ticks. The clock travels through a full day in twelve minutes of active playback. Changing screens or reopening a paused village restores the same light.

[SeasonLight](SeasonLight.swift) maps village minutes onto that colour ramp using the season’s sunrise and sunset. Windows and ovens still follow household time. The noonday sky stays clear. A separate [seasonal layer](../../Motion/seasons/README.md) handles the trees, roofs and moving air below the lighting.

## Editing a street

Use [DayMarket.swift](DayMarket.swift), [DayWest.swift](DayWest.swift) or [DayEast.swift](DayEast.swift). Measure from the **upper left of the uncropped poster**. Divide each pixel coordinate and size in the current `Motion/*.jpg` by two.

| Street | Poster pixels | Lighting points | Route points |
| --- | --- | --- | --- |
| Skygarden | 3168 × 1984 | 1584 × 992 | 1584 × 992 |
| West and East | 3440 × 1440 | 1720 × 720 | 3440 × 1440 |

- Place a `lamp`, `jewel` or `pool` at its centre. Allow only the soft falloff to spill beyond the painted frame. Keep stationary lights off the moving tram.
- For a `window`, measure the upper left and outer size of the glass bounding box. The fifth argument is the vertical drop from left to right across the top edge. A rising roof takes a negative value. Then give the pane count across and down. Keep the painted lintels and balcony rails visible.
- Pick a schedule in [DayPalette.swift](DayPalette.swift). Panes in the same room share a group from 0 through 5. Later groups keep their lights on longer. A matching `water` reflection uses the same schedule. Place its whole footprint inside the river, allowing about three points for motion.
- Check the mist at dawn and the insect paths after dusk. Keep star stamps inside gaps in the canopy. At noon the daylight overlay should be clear, leaving the seasonal painting visible.

## Cost and lifecycle

The existing village alarm supplies updates. No lighting timer runs. A seven-stop native gradient runs from sky to road. Its colours change at village minute boundaries with short Core Animation transitions. From 10:30 through 13:28 the whole layer is hidden and further samples skip layer writes. No second movie or scene-sized lighting texture is loaded.

[DayInk.swift](DayInk.swift) draws each distinct local stamp on first use and shares it within a street. [DayMotion.swift](DayMotion.swift) gives only reflections, mist and insects repeating position and opacity keyframes. Pause replaces these with a pose sampled from the saved tick. Hidden lamps release their layer contents. On desktop rest, visible layers retain the stamp they need and the stage's cache goes away. Dismissing an active stage also clears any outstanding animations.

[DayTests.swift](../Tests/Stage06/DayTests.swift) totals each distinct stamp's row stride times its height while sampling every ten village minutes. On this Mac the measured totals were 744,832 bytes for West, 899,840 for Skygarden and 766,464 for East. The one MiB per street regression check covers these pixels only. It excludes the gradient, Core Animation and GPU allocations, the poster, the movie and resident textures.

## Reproduce the preview

From the repository root, run the following in Bash or zsh. The final argument requests full-size JPEGs of dawn, noon, dusk, night and late night over the original posters. Without it the executable just runs the checks. These static frames show alignment and colour. Motion, audio and power draw require separate checks.

```sh
mkdir -p Build/Stage06/light
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library Mac/Shared/StreetPanel.swift Mac/{Resident,Village,Village/Generations,Scenes,Routes}/*.swift \
    Mac/Tests/Stage06/DayTests.swift -o Build/Stage06/light/DayTests
Build/Stage06/light/DayTests Build/Stage06/light
```
