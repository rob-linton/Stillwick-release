# Seasons on the three streets

The original 3168 × 1984 Skygarden and 3440 × 1440 wing films remain the moving backgrounds. Each gets one current translucent painting at half those dimensions. A wash changes the palette without scaling the film or repainting the moving tram, post ship or water. The two [ornaments](../../Mac/Scenes/SeasonOrnaments.swift) on each street sit behind the people. The [breeze](../../Mac/Scenes/SeasonBreeze.swift) moves in front of them, below [daylight](../../Mac/Scenes/Daylight.md).

## Rebuild the paintings

Use the [Motion dependencies](../README.md), Node.js and FFmpeg from the repository root. Ordinary Mac builds use the prepared PNG and WAV files and need none of these tools.

```sh
work=Build/Stage09
node Motion/seasons/register.cjs "$work/Registration"
node Motion/seasons/paint.cjs "$work/Registration" Motion/seasons/plates "$work/Scenes"
```

- [Registration](register.cjs) samples each full film twice per second at native resolution. It counts differences from the corresponding poster. Repeat registration if a poster, animation or film changes.
- [Landmarks](landmarks.cjs) gives the broad shapes of roofs, roads and the river on each street. Coordinates start at the top left of a 1150-point-wide study.
- [Pigments](pigments.cjs) uses both maps and the source colour and luminance. Look for the individual lines in tiles and leaves, clean moving silhouettes and the absence of a second tram. Tune regions independently. The proof sheets in the scratch directory show the still paintings.
- [SeasonInk](../../Mac/Scenes/SeasonInk.swift) creates three small shared stamps per season. The compositor moves petals, butterflies, leaves or flakes along independent paths. [SeasonStage](../../Mac/Scenes/SeasonStage.swift) replaces the current paint and moving details as the saved date changes. Sunrise, lamps and the first fireflies follow the same date.

## Sounds after sunset

Sound generated the separate cicada and cricket recordings in [Masters/Night](../../Masters/Night). The cicada master is a trimmed excerpt. [The offline edit](night.py) overlaps and pans the calls on a circular timeline. The water layer uses the existing [Dusk recording](../../ASSETS/README.md) with a quieter bell layer and the original [fish landing edits](../audio/mix.cjs). The night cut leaves out the forge. The day mix in the market film is unchanged.

To rebuild, fetch the two WAV masters with Git LFS. Use Python 3 with NumPy for the insect beds. FFmpeg and Node.js produce the water bed. The mixer refuses to overwrite an existing file, so compare a new export in the scratch directory first.

```sh
mkdir -p Build/Stage09
python3 Motion/seasons/night.py
node Motion/audio/mix.cjs Build/Stage09/NightWater.wav --night
cmp Build/Stage09/NightWater.wav Motion/seasons/NightWater.wav
```

Each layer has a 44-byte header and 2,160,000 stereo frames of 48 kHz signed 16-bit PCM. The [market fader](../../Mac/Playback/MarketAmbience.swift) brings in dusk water and cicadas, then leaves the crickets until dawn. Winter uses the water bed alone. The [tap](../../Mac/Playback/NightTap.swift) uses the time of the market audio buffers, including seeks and queue rollover. One output carries the result. Missing or incompatible recordings leave the existing soundtrack available.

`bash Mac/review-seasons.sh --panel all` records a separate review per street. The 30-second films have 6 dB of review gain. `Summer-Night.wav` covers 21:00 to 22:30 with a 26 dB boost for listening, short fades and peak limiting. Both playback hosts use the normal, quieter level.
