# Post office sounds

[Effects](effects.cjs) synthesises the airship motor, dock bell, winch and steam, paper, wood, water and brush textures. [Bake](bake.cjs) uses a fixed seed to put 44 seconds of mono 48 kHz signed 16-bit PCM into one 4,224,044-byte file. Use `node Motion/foley/bake.cjs` to rebuild and `node Motion/foley/bake.cjs --check` to compare every byte. Keep the sample offsets aligned with the [score](../../Mac/Playback/NightPostScore.swift).

[PostAmbience](../../Mac/Shared/PostAmbience.swift) translates the current appointment and dispatch into a compact cue. The market’s existing audio tap [mixes](../../Mac/Playback/NightPost.swift) that cue into the stereo pair using source time. The wings carry no audio players of their own. Pan runs from the dispatch side to the arrival side. Silence clears the cue. Pausing, seeking or looping cannot advance an independent effects clock.

The bank loads once off the audio thread on the first audible booking. A missing or malformed file leaves the soundtrack playing without these effects. The mix has no extra player or wake-up timer. [The review film](../post/README.md) isolates the new sounds so the handling and timing are easy to hear.
