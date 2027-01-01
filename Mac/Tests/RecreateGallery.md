# Recreate the appointment and reflection galleries

Stage 18 requires the matching `infer.py` and `dialogue.py` in the companion bundle. A second prompt can increase the input token count during a conversation. The [meeting review and the three-policy study](Initiative.md) use separate fixtures. Use the timed relay capture below for a movie of the meter.

Use [recreate-gallery.sh](Stage16/recreate-gallery.sh) to generate a new saver, journal and dial preview from the checkout. The script compiles the test programs itself. No previous build, capture, helper binary or personal village needs to survive.

## From a fresh checkout

Use a logged-in desktop session on an Apple silicon Mac with macOS 15 or newer, the Apple command line developer tools, Metal and external power. The regular checkout contains the media needed for [both native bundles](../build.sh). Run these commands from the repository root.

```bash
bash Mac/build.sh
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Gallery
```

This runs the CPU and Metal planner without loading any language model. It needs no Python, FFmpeg or network access once the checkout and developer tools are present. A successful run prints `Gallery passed`. Open `Build/Gallery/Proof` and `Build/Gallery/Meter.png`.

The first argument is the directory containing both `Stillwick.saver` and `Stillwick.app` from this checkout. For example, use `Build/Stage16/Companion` for a pair built there. The second argument must name a **new directory under this checkout's Build/**. Use a fresh name on every attempt. Absolute paths work too. The renderer reads the saver posters and scroll from the supplied bundle and compiles the interface from the current Swift sources. It does not install or launch either bundle, start a screen saver session, change settings or access the live village.

## Include a local model

The [model setup guide](../Language/README.md) covers the online and offline installers. Prepare one size once, with the companion closed. For example, on a Mac with at least 32 GiB of unified memory, use the following commands.

```bash
bash Mac/Language/setup.sh 14
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Gallery14 --mlx 14
```

Use `8` in both commands for the 8B model on a Mac with at least 16 GiB. Skip setup if the matching runtime and weights are already available in `~/Library/Application Support/StillwickModels`. The gallery checks that the companion's bundled inference script matches the checkout and runs it locally. It never downloads a model. It requires a measured in-progress reading with output, a completed reading and one accepted plan. If the model fails to load within 32 seconds or the planner gets no valid reply in time, free up memory and CPU/GPU resources and retry in a new directory. Omit `--mlx` to run the other checks independently.

## A resident thinking between appointments

```bash
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Reflection14 --mlx 14 --reflect --movie
```

Use `--mlx 8` for the smaller model. The relay advances the synthetic village to a shared event, checks the accepted record against the owner and keeps both the thinking and completed snapshots. Inspect `Proof/ThinkingCompact.png`, `Proof/LanguageCompact.png`, `Proof/Reflections.png`, `Proof/Skygarden1024Language.png` and `Proof/West3440Thinking.png`. The Live view must first show the previous report. The new entry can appear only after acceptance. The journal and dial share recorded readings. When replaying a saved capture with `--recording`, omit `--reflect` and `--mlx` since the file determines the type of decision.

## Recordings and motion

Add `--movie` to any run to retain the dial frames and encode a looping GIF and silent H.264 MP4. This option needs FFmpeg on the path with `libx264`, `palettegen` and `paletteuse`. For example, replay a saved test capture with no model installation.

```bash
bash Mac/Tests/Stage16/recreate-gallery.sh Build Build/Replay \
    --recording Build/Gallery14/recording.json --movie
```

`--recording` replaces fresh relay capture and cannot be combined with `--mlx`. Use only a trusted, disposable test recording from compatible sources. It contains an entire village snapshot. Keep it private and out of Git. Retain a separate copy with its source revision if the exact readings matter. Repeating the experiment can produce different timings, counts and selections.

[GalleryRelay](Stage16/GalleryRelay.swift) starts an owner and a separate reader on a unique channel using a temporary seed 71 village in Generations mode on the market and east streets. Like [PlanningRelay](Stage14/PlanningRelay.swift), it advances village time and admits the planner explicitly for the test. Keep the Mac on power throughout. The owner and reader must agree on the accepted plan, pending appointment, count and elapsed time. The reader records changed performance packets and their monotonic arrival times. The temporary ledger is removed on exit.

[GalleryDial](Stage16/GalleryDial.swift) replays those packets through the saver's [actual meter layers](../Saver/Feed.md) in a hidden window. It starts the clock at the first received packet, samples Core Animation at 30 frames per second and holds the final reading for 42 frames (1.4 seconds). Reduce Motion follows the current macOS setting. A GIF player can round frame delays. Use the MP4 or individual frames for timing. **Older PlanningRelay recordings without timestamps** use an approximation. The renderer divides the measured decision time among the packet count minus two (initial idle and search start), rounds to the nearest whole frame with a minimum of one and spaces packets evenly. The chosen interval appears in `dial.log`.

## What to check

| Output under the new directory | Content |
| --- | --- |
| `recording.json`, `relay.log` | The test snapshot, measured packets and results of the handoff. Replay copies the input JSON and skips the relay log. |
| `Meter.png`, `dial.log` | Final reading, packet count and Reduce Motion setting. |
| `Frames/*.png`, `Relay.gif`, `Relay.mp4` | Optional animated dial and its source frames. |
| `Proof/Skygarden1470.png`, `Proof/West3440.png`, `Proof/East3440.png` | Saver compositions with the scroll, meter and journal on the first street, and a clear second street. Detached, searching, waiting and overnight variants cover other states. |
| `Proof/Live.png`, `Proof/Compact.png`, `Proof/Mind.png`, `Proof/Places.png` | Companion views. The script checks that `CatchUp.png` and `Compact.png` match byte for byte in the same run. |
| `Proof/Language.png`, `Proof/Thinking.png`, `Proof/Plans.png` | Live and completed model readings and the accepted resident plan, when included in the recording. |
| `Proof/West3440Thinking.png`, `Proof/Skygarden1728Thinking.png` | The same live reading on the first street below the scroll and on a second street with just the meter. |
| `Proof/Skygarden1470Language.png` | The completed local plan on the saver. The earlier reading excludes the new plan card. |
| `gallery.log` | Feed checks, planner measurements and preview diagnostics. |

For a new model run, compare the **Live** and **Last run** headers against the `active` and `sample` objects in `recording.json`. The active allocation is `activeMB` in MiB. Check that it is no larger than `memoryMB`, the session peak. An older recording can omit `activeMB`. Its meter labels the peak explicitly. During prompt processing, look for **Reading…** and zero output in the movie before any rate appears. A fast prompt may complete between two renewals.

The [standard gallery](Stage13/FeedPreview.swift) also runs separate disposable scenarios for day, night and journal history. Its counters can differ from the relay. Only the dial and [language-specific previews](Stage13/FeedLanguageProof.swift) use the supplied recording. The images check composition offscreen. Testing macOS activation, actual multi-display playback and sound still requires a separate hardware run.
