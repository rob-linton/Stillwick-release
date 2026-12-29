# Skygarden at work

Open [index.html](index.html) from the extracted folder and press Play. The 45-second film loops with stereo sound. Use the standard player controls to mute it, set the volume or go full screen. Hiding the tab pauses both picture and sound. Press Play to resume.

[![Morning in Skygarden, looking across the canal to the mill and floating shrine](sky.jpg)](Skygarden.mp4)

Look above the bakery for the mill and watch the connecting rod in the forge on the right. The small chimney on the left releases pressure every nine seconds. Swallows cross the roofs in five flights. A few fallen leaves catch the same breeze as the carp streamers.

## How playback works

The preview plays one H.264 movie with a stereo AAC track. At 24 frames per second it contains 1,080 frames. The export discards the rightmost column of the 1585 × 992 painting for an even 1584 × 992 frame. The twelve [artwork sections](../Backgrounds/Market/Skygarden/README.md) stay intact.

The renderer runs only at export. The player uses no animation timer, game engine, generative model or live audio graph. Video decoding and display still use energy. MacBook Air power measurements, system-wide idle detection and native screensaver integration are future work.

## Edit a layer

[build/scene.cjs](build/scene.cjs) assembles the painting once and draws effects in a fixed order. Pass an array to `makeScene({enabled: ['engine','steam']})` to isolate the forge and chimneys.

| Source | Change here |
| --- | --- |
| [engine](effects/engine.cjs) and [brass](effects/brass.cjs) | Gear pairs, connecting rod, piston and metal finishes |
| [mill](effects/mill.cjs) and [water](effects/water.cjs) | Paddles, falling water and glints on the canal |
| [clock](effects/clock.cjs) | Astronomical clock and rooftop planets |
| [wind](effects/wind.cjs) and [petals](effects/petals.cjs) | Streamers, wind bells, petals and leaves |
| [steam](effects/steam.cjs) | Chimney billows and pressure releases |
| [birds](effects/birds.cjs) | Swallow routes, banking and wing beats |
| [mix](audio/mix.cjs) | Source files and volume of each sound layer |

The soundtrack combines [morning birds and water](../ASSETS/Stillwick-Morning.mp3), [clockwork and steam](audio/workshop.mp3) and [glass bells](audio/wind-bells.mp3). The workshop uses generated mechanical and air sounds. The bell strikes use decaying glass resonances. Each stem decodes to 45 seconds. Keep the release near 1.9 seconds and then every nine seconds if you replace the workshop track. There are no voices or music.

## Build locally

Viewing the supplied movie needs no tools. For a new export install Node.js 20 or newer and FFmpeg with libx264 and AAC. Run these commands from this folder with the rest of the repository present.

```sh
npm install
npm test
node build/render.cjs --still 18 /tmp/sky-test.png
node audio/mix.cjs /tmp/sky-mix.wav
npm run render -- /tmp/sky-review.mp4
```

Use fresh output names. The audio and movie exporters refuse to overwrite files. Review the render before replacing the bundled preview. Tests compare each effect at zero and 45 seconds, check for visible movement, reassemble the artwork and verify the stereo mix length and peak. The movie ends one frame before 45 seconds so playback does not show the starting frame twice.

## Large files

The [Git LFS rules](../.gitattributes) cover layered art, video and uncompressed audio. Put large masters of any other type under `Masters/` at the repository root. Keep the single playback copy at `Motion/Skygarden.mp4` small. It has a specific exception so ordinary ZIP downloads contain a playable video.

With Git LFS installed, initialise a clone and inspect staged masters from the repository root.

```sh
git lfs install --local
git lfs pull
git check-attr filter -- Masters/Skygarden/Morning.wav
git lfs status
```

[GitHub's LFS guide](https://docs.github.com/en/repositories/working-with-files/managing-large-files/configuring-git-large-file-storage) covers additional file types.
