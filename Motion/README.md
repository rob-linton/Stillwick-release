# Skygarden at work

Open [index.html](index.html) from the extracted folder and press Play. The 45-second film loops with stereo sound. Use the standard player controls to mute it, set the volume or go full screen. Hiding the tab pauses both picture and sound. Press Play to resume.

[![Morning in Skygarden, looking across the canal to the mill and floating shrine](sky.jpg)](Skygarden.mp4)

Look above the bakery for the mill and watch the connecting rod in the forge on the right. The small chimney on the left releases pressure every nine seconds. Swallows cross the roofs in five flights. Follow a petal downstream under the bridge. The first koi lands at 7.5 seconds.

The red post boat descends between the orrery and the floating garden, flies above the rope bridge and slips behind the tea house. Look for the swinging croissant outside the bakery and the pennants above each street. The market and both extensions share a palette of terracotta roofs and weathered copper. The hill streets and their morning light are assembled once per export.

The western windmill turns above the postal station. Across the market a smaller mill stands beside the old cherry shrine. Follow the water falling from the stone terraces to the point where it breaks into mist. The high eastern garden has two open arches and an observation beacon. A few smaller orchards drift in the distance.

The tram rounds the bend below the treehouse and passes behind the pillars on the far track. Above the baths the gold carriage makes one round trip every 90 seconds. It sets out uphill at 2.5 seconds and returns at 43.5 seconds, leaving 41 and 49 seconds between departures. In the west the green car waits under the station clock for three seconds on one visit and 5.4 seconds on the next.

The [bakery apprentice](residents/README.md) is a separate animated layer in the native Mac builds. The browser player and the three street movies show the scenery on its own.

## How playback works

The preview plays one H.264 movie with a stereo AAC track. At 24 frames per second it contains 1,080 frames. The export discards the rightmost column of the 1585 × 992 painting for an even 1584 × 992 frame. The twelve [artwork sections](../Backgrounds/Market/Skygarden/README.md) stay intact.

The [West](West.mp4) and [East](East.mp4) movies extend the street on neighbouring displays in the [native hosts](../MAC.md). Both export at 3440 × 1440. West shares the market's 1,080 frames at 24 fps. East has 2,250 frames at 25 fps so each frame can last two refreshes on the 50 Hz ultrawide. Its river and birds repeat every 45 seconds. Only the market carries audio.

The two street paintings are 1942 × 809. At export the renderer enlarges each to 3456 × 1440 with Lanczos, crops eight pixels from either side and [tightens the painted outlines](build/street-detail.cjs) once. It samples both sides of an edge with the same offset for all colour channels, bounded to 0.62 output pixels. This improves definition but cannot recover detail missing from the original. The hill streets, railway, river effects and other overlays are drawn afterwards at output resolution. Neither native host runs the filter.

The renderer runs only at export. Video decoding and display still use energy. Measure the MacBook Air with a single display first, then test each additional display separately.

## Edit a layer

[build/scene.cjs](build/scene.cjs) assembles the painting once and draws effects in a fixed order. Pass an array to `makeScene({enabled: ['engine','steam']})` to isolate the forge and chimneys.

| Source | Change here |
| --- | --- |
| [engine](effects/engine.cjs) and [brass](effects/brass.cjs) | Gear pairs, connecting rod, piston and metal finishes |
| [mill](effects/mill.cjs) and [water](effects/water.cjs) | Paddles, falling water and glints on the canal |
| [current](effects/current.cjs) | River cross sections, ripples and petals on each reach |
| [fish](effects/fish.cjs) and [koi](effects/koi.cjs) | Swimming routes, jumps, markings and tail motion |
| [splashes](effects/splashes.cjs) | Rings, droplets and landing times shared with the sound mix |
| [clock](effects/clock.cjs) | Astronomical clock and rooftop planets |
| [wind](effects/wind.cjs) and [petals](effects/petals.cjs) | Streamers, wind bells, petals and leaves |
| [steam](effects/steam.cjs) | Chimney billows and pressure releases |
| [birds](effects/birds.cjs) | Swallow routes, banking and wing beats |
| [Hillsides](effects/village/roofs.cjs), [gables](effects/village/gables.cjs), [towers](effects/village/belfry.cjs) and [foliage](effects/village/foliage.cjs) | Streets behind the market, baths and post office, with separate silhouettes and atmospheric depth |
| [Bakery](effects/village/bakery.cjs) and [pennants](effects/village/bunting.cjs) | Hanging sign, moving shadow and three spans of cloth |
| [Post boat](effects/post/boat.cjs), [enamel](effects/post/enamel.cjs) and [drive](effects/post/drive.cjs) | Hull, fittings, wings and propeller |
| [Flight](effects/post/flight.cjs) and [wind](effects/post/wind.cjs) | Flight path, tea house roof, pennant and vapour |
| [Sky](effects/aerial/sky.cjs), [islands](effects/aerial/gardens.cjs) and [shrine](effects/aerial/shrine.cjs) | Island positions, scale and drift in each painting. Cache the stationary part of each garden during export |
| [Terraces](effects/aerial/terrace.cjs), [falls](effects/aerial/falls.cjs) and [mill](effects/aerial/mill.cjs) | Cistern, exposed bedrock, crystal light, streams, sails and pump |
| [Arcade](effects/aerial/arcade.cjs), [tree](effects/aerial/tree.cjs), [vines](effects/aerial/arcade-garden.cjs) and [high walk](effects/aerial/walkway.cjs) | Eastern ruins, canopy, hanging gardens and swinging glass pendants |
| [Carriage](effects/rail/car.cjs) and [timetable](effects/rail/timetable.cjs) | Shared tram artwork and independent departure and stop times |
| [Market](effects/rail/market.cjs), [East](effects/rail/east.cjs) and [West](effects/rail/west.cjs) | Track alignment, perspective and visibility along each route |
| [Eastern pass](effects/rail/east-pass.cjs) | Distant hills behind the original painted tram |
| [Eastern track](effects/rail/east-track.cjs) | Continuous curve above the baths, brasswork, reflections and the shadow on the rail |
| [Eastern motion](effects/rail/east-motion.cjs) | Travel along the curve, speed over the crest and tilt from the two wheel positions |
| [Station](effects/rail/west-station.cjs), [track](effects/rail/west-track.cjs), [trees](effects/rail/west-trees.cjs) and [palette](effects/rail/west-style.cjs) | Independently drawn layers of the post office stop |
| [west](effects/west.cjs) | Postal beacon, flywheel, canal and chimney |
| [east](effects/east.cjs) | Bathhouse steam, canal reflections, lanterns and forge |
| [street](build/street.cjs) | Shared bird and petal timing for the two [neighbouring paintings](../Backgrounds/Market/Street/Prompts.md) |
| [street detail](build/street-detail.cjs) | Definition of the painted outlines in both side movies and their still posters |
| [mix](audio/mix.cjs) | Source files and volume of each sound layer |

The soundtrack combines [morning birds and water](../ASSETS/Stillwick-Morning.mp3), [clockwork and steam](audio/workshop.mp3) and [glass bells](audio/wind-bells.mp3). The workshop uses generated mechanical and air sounds. The bell strikes use decaying glass resonances. Each of these three stems decodes to 45 seconds. Keep the release near 1.9 seconds and then every nine seconds if you replace the workshop track. There are no voices or music.

Three short cuts from a [fish splash](audio/splash.mp3) generated with Sound play at 7.5, 19.75 and 34.5 seconds. Each cut has its own pitch, fade and level. The market shows all three landings. East and West share a cue with the market, but their independent players can start a little apart.

## Build locally

Viewing the supplied movies needs no tools. For a new export install Node.js 20 or newer and FFmpeg with libx264 and AAC. Fetch the two PNG masters with Git LFS before testing or rendering them. Run these commands from this folder with the rest of the repository present.

```sh
npm install
npm test
node build/render.cjs --still 18 /tmp/sky-test.png
node audio/mix.cjs /tmp/sky-mix.wav
npm run render -- /tmp/sky-review.mp4
node build/render.cjs --panel East --still 0 /tmp/east-review.jpg
npm run render -- --panel East /tmp/east-review.mp4
node build/render.cjs --panel West --still 0 /tmp/west-review.jpg
npm run render -- --panel West /tmp/west-review.mp4
```

Use fresh output names. The audio and movie exporters refuse to overwrite files. Review the render before replacing the bundled preview. Tests check loop closure at each panel's duration, check for visible movement, reassemble the artwork and verify the stereo mix length and peak. Each movie ends one frame before its loop boundary so playback does not show the starting frame twice.

## Large files

The [Git LFS rules](../.gitattributes) cover the new street paintings, layered art, video and uncompressed audio. Put large masters of any other type under `Masters/` at the repository root. Keep the Skygarden, East and West playback copies small. These three MP4s have specific exceptions so ordinary ZIP downloads play offline.

With Git LFS installed, initialise a clone and inspect staged masters from the repository root.

```sh
git lfs install --local
git lfs pull
git check-attr filter -- Masters/Skygarden/Morning.wav
git lfs status
```

[GitHub's LFS guide](https://docs.github.com/en/repositories/working-with-files/managing-large-files/configuring-git-large-file-storage) covers additional file types.
