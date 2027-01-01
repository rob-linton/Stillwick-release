# Stillwick asset credits

Rob’s [design brief](DESIGN.md#robs-brief) sets out the visual, sound and simulation goals. The [source code licence](LICENSE) covers first-party code. Rob Linton distributes the project artwork, audio, master files and model material with Stillwick. This page records the origins of the project’s media. It grants no separate rights to reuse the illustrations, animation, sound, artwork masters, model weights or research documents.

## From paintings to streets

- **The Morning Post**, **The Last Delivery** and the early market study were generated with ChatGPT for Stillwick. The [asset notes](ASSETS/README.md) identify each painting and the lighting and staging it contributed.
- The [street briefs](Backgrounds/Market/Street/Prompts.md) and [master assembly notes](Backgrounds/Market/Masters.md) describe the East and West streets, Skygarden and Morning. ImageGen redrew overlapping sections from the project’s own images. The notes explain how the sections were aligned.
- The [motion renderer](Motion/README.md) turns the street layers into loops. The Mac app draws residents separately. The drawing and movement notes cover the [apprentice](Motion/residents/README.md), [smith](Motion/villagers/smith/README.md), [calico](Motion/villagers/calico/README.md), [neighbours](Motion/neighbours/README.md) and [families](Motion/families/README.md).
- **Stage 09** adds twelve [seasonal paintings](Motion/seasons/README.md) to the three existing films. The [registration pass](Motion/seasons/register.cjs) compares each film with its poster. [Landmarks](Motion/seasons/landmarks.cjs) and [pigments](Motion/seasons/pigments.cjs) shape the translucent washes. Stillwick draws the [ornaments](Mac/Scenes/SeasonOrnaments.swift), [petals, butterflies, leaves and snow](Mac/Scenes/SeasonInk.swift) separately in the native app and saver.

## Stage 10 · Village trades

The [cart assembly](Motion/cart/README.md) and [work gestures](Motion/production/README.md) describe the new drawings and their registration. The [test record](Mac/Tests/Economy.md) explains how the packaged PNG and JSON files were checked against regenerated output. The model used for [the baker’s choice](Mac/Village/Help.md) is documented separately from these illustrations.

## Stage 11 · A village of stories

The [social drawings](Motion/stories/README.md) use Stillwick’s neighbour and family rigs. The [window details](Mac/Scenes/DomesticInk.swift), [passenger cabin](Mac/Scenes/PassengerCabin.swift) and [seasonal venues](Mac/Scenes/StoryFestival.swift) use original Core Graphics drawings. The [social model](Mac/Tools/StoryTraining/train.py) learns from synthetic examples generated locally.

## Stage 12 · The Morning Post

Stage 12 uses [procedural drawings](Motion/post/README.md) built from the existing Stillwick cast and [native artwork](Mac/Scenes/Postal.md) for boats, piers and occasional sightings. The [morning weights](Mac/Village/GoalWeights.swift) come from [synthetic comparisons](Mac/Tools/GoalTraining/train.py).

## Stage 13 · A village that remembers

Stage 13 uses [new poses and tools](Motion/places/README.md) painted with the village drawing sources. [Landmarks and wildlife](Mac/Scenes/Places.md) are native Core Graphics illustrations. [Additional effects](Motion/foley/places.cjs) use the project’s procedural sound sources. The [place model](Mac/Tools/PlaceTraining/train.py) fits locally generated synthetic comparisons.

## Sound

The two [ambience recordings](ASSETS/README.md) and the [fish splash take](Masters/Foley/Splash.wav) were generated with Sound. The [splash edit](Motion/audio/splash.py) prepares the take for encoding. Each ambience recording was crossfaded into a 45-second loop. The [mix notes](Motion/README.md) describe the workshop’s mechanical and air sounds, the glass bell resonances and the three splash cues. The [mix source](Motion/audio/mix.cjs) records the layers and levels.

Sound generated the [cicada and cricket recordings](Masters/Night/) separately. The [full cicada take](Masters/Night/CicadasFull.wav) supplies the [trimmed excerpt](Masters/Night/Cicadas.wav). The [edit notes](ASSETS/Rebuild.md) give the sample boundaries. The [night edit](Motion/seasons/night.py) overlaps and pans the calls. The water layer uses the existing Dusk recording with quieter bells and the original fish splashes. The forge falls silent. In winter, only the water layer plays at night. The [sound notes](Motion/seasons/README.md#sounds-after-sunset) document the 45-second, 48 kHz stereo loops and the extra gain used only in review exports.

The [post office effects](Motion/foley/README.md) use deterministic synthesis for the motors, winch, dock bells, pen, paper, water, brush and handling sounds. The original street recordings and night layers are unchanged.

## Reproducing the work

The local HTML studies and the native app use previews and resources stored in ordinary Git. The prepared seasonal PNGs and three night WAVs are included in ordinary Git. Git LFS holds high-resolution artwork under `Masters/Street/` and `Backgrounds/Market/Street/` and sound masters under `Masters/Night/` and `Masters/Foley/`. For production work, install Git LFS and run `git lfs pull` from the checkout with access to the master files. The [renderer](Motion/package.json) uses `@napi-rs/canvas`. The [rendering guide](Motion/README.md) lists the Node.js and FFmpeg requirements. Rebuilding the insect layers also needs Python 3 and NumPy.

The [tea model](Mac/Tools/TeaTraining/README.md) uses synthetic examples. Its training notes record the preference function, seed and evaluation. The [art and sound research](DESIGN/art-and-sound.md) identifies the references that informed the design. Those comparisons are research sources.

For new assets, record the creator or tool, source, permission, changes, export settings and required credit alongside the file.
