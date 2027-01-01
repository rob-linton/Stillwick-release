# Run Stillwick on your Mac

The desktop app and screen saver share three local movies and the [Stage 23 village engine](Mac/Village/README.md). Once you have the source and Apple developer tools, building requires no Node.js, FFmpeg, account or network access.

For a new Mac or a lost build directory, start with [Rebuild from source](REBUILD.md). To preserve an existing village, use [the backup and recovery procedure](Mac/Recovery/README.md) before launching a different build.

## First build

Use an Apple silicon Mac with macOS 15 or later. Install Apple's [Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools) with `xcode-select --install` if you do not have a working toolchain.

From the project folder, double-click **Build-Stillwick.command** in Finder or run the following in Terminal.

```sh
bash Build-Stillwick.command
```

This builds and locally signs both bundles, opens the build folder and starts the menu bar app. It leaves installation of the system saver to you. To compile and test without opening the app use `bash Mac/build.sh && bash Mac/test.sh`. Use `bash Mac/test.sh --bundles-only` for just the signatures, media, layout and playback checks. Quit any running copy before rebuilding.

The local build packs full-resolution drawings for each visible movement and verifies them against the source. The prototype retains the original artwork for comparison and recovery. On the [test Mac](Mac/Tests/Playback.md) the extra files for the apprentice, smith and calico took about 251 MiB per bundle, bringing each to roughly 550 MiB in Stage 05. Stage 06 adds separate travel and work drawings for eight neighbours, plus compressed resting poses. Stage 07 adds separate social and seated drawings. Stage 08 adds [family outfits and Pip’s work shifts](Motion/families/README.md). Stage 09 includes [twelve seasonal paintings and three night recordings](Motion/seasons/README.md). See the [neighbourhood](Mac/Tests/Neighbourhood.md) and [memory](Mac/Tests/Memory.md) measurements.

### Before trying a new build

The build uses ad hoc signatures. Review the source before opening the app or installing the saver. The [idle check](Mac/Shared/InputAge.swift) asks Quartz how long ago input occurred. It reads neither key contents nor pointer locations.

Use a separate macOS account for a disposable village. If you already play Stillwick, quit the menu app and back up `~/Library/Application Support/Stillwick` before launching a newer build. Stage 23 writes format 17 on the first save and reads formats 1 through 16. [Rehearse the upgrade](Mac/Tests/Review.md) on a copy. Keep the backup for the matching older build if you plan to revert. Remove saves, local paths and unrelated desktop content from public bug reports.

## See the animation

1. Connect power and open the leaf menu. Choose **Animate While I Work** to enable the background and play immediately on every visible desktop. Typing and changing apps leave the village running. **Show Desktop Background** hides or restores it and remembers your motion preference. Sound is separate under **Desktop Sounds**.
2. With **Animate While I Work** off, the default desktop waits for 60 seconds without input with Finder in front. Returning to work pauses playback. **Try Motion for 30 Seconds** enables the background and skips that wait for one preview. Quitting restores the normal desktop immediately.
3. Choose **Install Screen Saver…** or double-click **Build/Stillwick.saver**. Follow the macOS installation prompt and select Stillwick in **System Settings → Screen Saver**. To hear the full saver, choose **Options… → Play screen saver sounds → OK**. The small settings thumbnail stays still and silent. The macOS inactivity delay is separate from the desktop app's timer.

The village clock advances one hour in 30 seconds of living time. The full twelve-minute day starts at 06:00. Look for a flour delivery after 15 seconds and the letter at 45 seconds. The lights come on street by street towards the end of the afternoon. For an edited review without opening either host, run `bash Mac/review-neighbourhood.sh` after building. FFmpeg is needed only for the review.

For an optional local LLM, follow [model setup](Mac/Language/README.md) once. **Local Language Model → Automatic** chooses Qwen3 14B on a 32 GiB or larger Mac when installed, or 8B with at least 16 GiB. Choose **Off** here to keep the existing simulation and GPU comparisons. The [Local AI Meter](Mac/Saver/Feed.md#reading-the-dial) names the model and shows its status, generation speed, input and output tokens, elapsed time and active MLX memory. During a request, look for the resident or village task being considered. Between requests, **Last run** reports the age of the most recent completion. The number of queued residents can change at each half hour. **LLM active** measures the fraction of the last minute spent inside model calls. Runs count successful requests during this session and village day. Some finish without an accepted change. See [timings and examples](Mac/Tests/Initiative.md). **Village Journal → Live** also reports peak memory. The needle measures GPU time for the separate four-season forecast. A hidden meter has no effect on model decisions.

In **Village Journal → Society**, start with **Conversations** and follow an invitation into **Commitments**. A resident may decline, ask for another day or agree. Look for the host waving as the visitor arrives. **Personal Plans**, **Relationships** and **Knowledge** show what each person has carried forward. **AI Activity** records the latest measurements when the page opens. A missing public sentence leaves the accepted choice intact. [Reproduce the checks](Mac/Tests/Initiative.md).

Look for a shared walk at noon, a possible oven lesson at 14:00, tea at 19:00 and an occasional gift at 20:00. The leaf menu’s **On-Device AI for Plans, Visits and Mutual Aid** starts enabled. Turning it off leaves future plans, offers of bread, guest choices and social visits to the village rules. A neighbour can still remember a gift and return the favour. The [64-second review](Mac/Tests/Memory.md) uses a private village and FFmpeg. Run `bash Mac/review-social.sh` after building.

Open the leaf menu’s date and resident count to choose a calendar. **Village Life** is the default. It advances one day in twelve minutes of active viewing. **Generations** advances to the next season at midnight, stopping sooner for a milestone. Four seasons take about 48 minutes plus any extra watched days. A change takes effect at the next midnight. Under **Residents and Families**, look for Pip, his lessons and the change of baker. The menu also shows the last eight events.

Choose **Village Journal…** in the leaf menu. [Chronicle](Mac/App/Journal.md) covers earlier events and the four most recent seasons of recorded trade. Follow a name into **Families**. In **Market**, choose a cart repair to follow the delays, the new pin and the next delivery. Look up the baker’s most recent offer or the tea keeper’s invitation in **Field Notes**. Use **Refresh** to take another snapshot.

Choose **Mind** and select a resident. **Reflections** links their recent preferences to personal experiences and later intentions. **Plans** shows accepted local language proposals, their follow-up intentions and whether the model changed the planner’s choice. **Outlook** shows their intention and any overnight prediction. **Beliefs** shows what that person has inferred about other people. **Memories** includes lessons from visits and projects. **Character** follows feelings and values. The [personal history](Mac/Village/Cognition.md) grows from actual events even when the planner is switched off. For a new profile, let the village run through a full night on external power.

Choose **Community** for representatives, public rules, health history and deliberations. Compare an earlier goal with the actual outcome under **Policies**. The task label on the AI meter distinguishes a policy forecast from a resident’s decision. [Reproduce a council session](Mac/Tests/Governance.md) without changing your installation.

Choose [**Research**](Mac/App/Research.md) to follow a complaint through inspection, witness accounts, findings and any subsequent vote. **Residents** compares votes with earlier expectations. **Forecasts** shows the original paths and subsequent observations through day 30. **Archive** retains earlier trial results. **Forecasts → Carts** replays a contested order. **Field Notes** retains encounters and favours.

Choose **Live** to follow the last twelve entries. Scroll back or choose **Hold page** to read, then **Follow latest** to catch up. The count beside **Planner** or **Local AI** shows how many possible futures the [planner](Mac/Village/Foresight.md) compared for the latest accepted search. Hover over [**Local AI**](Mac/App/Journal.md#local-ai) to see how many decisions the village accepted this session and how long they took on average.

In the leaf menu, open **Screen Saver Overlays**. Switch **Welcome Scroll**, **Live Journal Banners** and **Local AI Meter** on or off separately, or use **Hide All Overlays** for an uninterrupted view. One meter sits beneath the welcome scroll. The two latest journal entries stay underneath it, newest first. Use **AI Meter on Every Display** to show the same readings in the top left of the other streets. **Banners on Every Display** repeats the journal entries independently. Both share the one simulation, language model and sound mix. Choices take effect when the saver next starts. The [dial](Mac/Saver/Feed.md) follows the trend in GPU execution time. The short graph and numerical readout show individual batches. **Goals in 4 seasons** estimates the share of unfinished intentions that could succeed. The CPU row counts completed futures during a search, then holds the last accepted result. Hiding the meter stops this separate [Metal forecast](Mac/Village/GPU.md) and leaves village decisions and sound settings alone.

**Places** opens the village map index. **Projects** shows who contributed and **Legacy** follows changes of care and shared memories. Open [Stage 13 checks](Mac/Tests/Places.md) for the replay and preview commands.

In **Stories**, select a resident’s plan. **Ambitions** shows the choice, price, delays and outcome. **Post Office** follows the letter and any reply. The first plan can start at 07:00. The [street review](Motion/post/README.md) shows the hand movements up close. After building, run `bash Mac/review-post.sh` with FFmpeg installed to make a private sample.

At 10:00, 15:00 and 18:00 there can be a social meeting. Look for a parcel, a shared walk, a visit after a loss or a gathering in the first week of a season. Choose **Chronicle → Favours** or **Gatherings**. The **Families** page shows a resident’s household, company and working life. **Field Notes** follows linked gifts. For the [reproducible silent films](Motion/stories/README.md), run `bash Mac/review-stories.sh` after building with FFmpeg available.

At dusk the morning birds give way to quiet water and cicadas. Crickets continue into the night. Winter keeps the water and fish without the insect sounds. Both sound switches still work independently. The last baker heads home at 21:00. New schedules keep the streets quiet between 22:00 and 05:00.

For an accelerated look without changing your own calendar, run `bash Mac/review-families.sh` after building. It uses a fresh village and FFmpeg to make a silent, 30 fps review in `Build/Stage08/Review/Families.mp4`.

A new village opens with the apprentice on her way to the forge. The rolls arrive about ten seconds in. The smith picks them up, and the cat watches from the bakery wall. A single 30-second preview shows only part of a round. Watch a little longer to see trips along the outer streets.

Keep the menu app open for saved progress, even if **Show Desktop Background** is off. The app owns the village in `~/Library/Application Support/Stillwick`. The shared saver requests the current scene from it. On the [tested M3 Pro](Mac/Tests/Playback.md), both the earlier and updated Stage 05 pairs resumed the same errand on both displays. Other systems still need verification. The desktop pauses its movies and sound when the saver takes over. Dismissing the saver returns the same village to visible desktops when power and motion settings permit. Keep the app running for hot corners. macOS can start a saver without a separate `ScreenSaverEngine` process, in which case the companion confirms the start. Without confirmation the streets stay still and silent. A separate full-screen engine can run an unsaved demonstration with the app closed. Stage 04 walking bookmarks stay untouched.

**Upgrade the app and saver together.** The current build numbers each request to keep playing. Earlier builds used a different notification channel. If one component still uses the older channel, the shared saver stays on its silent painting. Stage 23 uses a new channel and format 17. [Research](Mac/App/Research.md) shows public inquiries and personal forecasts as they happen. The upgrade preserves old ballot records without filling in unobserved predictions. To return to Stage 22, restore the matching format 16 backup and both Stage 22 bundles. Stage 22 uses its own channel and save format 16. Existing seats, terms, votes and records carry over. [Civic priorities](Mac/Village/Beliefs.md) begin on the next watched half-hour. To go back, restore the verified format 15 backup and both Stage 21 bundles. Stage 21 used its own channel and save format 15. The [council](Mac/Village/Council.md) starts with no votes or invented history. To return to Stage 20, restore its format 14 backup with the matching app and saver. Stage 20 introduced save format 14. [Public projects](Mac/Village/Collective.md) start with an empty proposal ledger. Existing sites and paid orders survive. To go back to Stage 19, restore its format 13 backup with the matching pair. Stage 19 introduced save format 13. It keeps Stage 18 arrangements, plans, relationships, reports and reflections. Negotiations and learning begin at upgrade. Returning to Stage 18 needs the original format 12 backup. Stage 18 preserved Stage 17 reflections and started the social ledger. Returning to Stage 17 needs the original format 11 backup. A Stage 16 save keeps every existing plan and begins with no resident reflections. A Stage 15 save keeps its private histories and begins with an empty list of local language plans. In older saves each living resident begins a new private history at upgrade. Earlier meetings stay in their original records. Existing families, funds, stories, correspondence and bookings carry over. For saves from before Stage 13, projects and the live feed start empty. For saves from before Stage 12 the [post office](Mac/Village/MorningPost.md) opens with an empty ledger. Saves from before Stage 11 gain [family accounts](Mac/Village/Households.md) at the saved tick. Stage 10 reservations, roles and trade history survive the upgrade. When it opens a Stage 08 or 09 village, existing family records stay in place. The old market finishes its current hour before the [new trading book](Mac/Village/Trade.md) opens. Earlier apps cannot read the upgraded save. Existing reservations and invitations retain their original terms. For Stage 05 through 07 saves, the family calendar begins at upgrade and preserves earlier market progress and personal memories. Quit the app and back up the Stillwick support folder before upgrading if you may want to go back. Restore the matching backup before reverting to an older app. The [installed retest](Mac/Tests/Playback.md#installed-pair-with-numbered-confirmations) covers two launches on one M3 Pro.

## The village scroll

The full saver shows one introduction in the upper left. It follows the leftmost street if the displays change sides. The desktop and System Settings thumbnails stay clear. [ScrollText](Mac/Tools/ScrollText.swift) holds the words, [PackScroll](Mac/Tools/PackScroll.swift) typesets them on the [paper](Mac/Resources/ScrollPaper.png) during the build and [VillageScroll](Mac/Saver/VillageScroll.swift) places the image above the changing light. The scroll adds no timer, network request or model call.

The two latest [journal entries](Mac/Saver/Feed.md) stay under the AI meter. When a new entry arrives, the previous one moves down a row. Turn off **Live Journal Banners** in the companion’s **Screen Saver Overlays** menu to hide both. This leaves sound, the introduction and the companion journal unchanged.

Review the wording as the village logic evolves. Explain what the current experiment explores in everyday language. The local models can compare morning destinations, plans, possible offers of bread, guests, evening visits and social opportunities including returned favours. A shared memory can prompt two [independent judgements](Mac/Village/Reflection.md). [Public inquiries](Mac/Village/Inquiries.md) can prompt another assessment, a proposal or a dismissal. The journal compares [earlier expectations](Mac/Village/Research.md) with recorded results. Families, ageing, succession and the movement of goods follow village rules.

After building, preview the scroll over the two possible leftmost streets without starting a screen saver. The dimensions are display points rendered at one pixel per point.

```sh
xcrun --sdk macosx swiftc -parse-as-library Mac/{Saver/VillageScroll,Tools/PreviewScroll}.swift -o Build/PreviewScroll
Build/PreviewScroll Motion/sky.jpg Build/ScrollMarket.png 1728 1117 "$PWD/Build/Stillwick.saver"
Build/PreviewScroll Motion/West.jpg Build/ScrollWest.png 3440 1440 "$PWD/Build/Stillwick.saver"
```

## Arrange the street

Both hosts use the display arrangement in macOS. Mirrored screens share one view. Each movie and its resting picture fill their screen with a proportional crop. The paintings share landmarks across their edges. Different display shapes, offsets and pixel densities can change where those edges meet.

| Extended displays | Street |
| --- | --- |
| One | [Skygarden market](Motion/Skygarden.mp4) |
| Two | The primary display keeps the market. A neighbour on the left shows the [post office and tram](Motion/West.mp4). A neighbour on the right shows the [canal baths](Motion/East.mp4). |
| Three | Post office, market and baths in order of horizontal centre. Ties go from top to bottom. |

Destinations follow the windows that can play. A fully covered desktop panel releases its movie and actors. With **Animate While I Work** on, revealing it restores full motion as soon as power and session checks allow. The shared calendar advances while any street plays. Visible windows that settle together keep their poses from one shared instant. Both walkers use the visible extension. With two extensions they trade sides on successive rounds. A crossing already under way can finish off camera. If you make the ultrawide the primary display, the animated market keeps its pavement in view and crops more sky.

Only the market has an audio track. Both hosts keep a still image on battery, in Low Power Mode, under serious heat or with Reduce Motion enabled. The desktop waits for 60 healthy seconds after a memory or thermal warning, or 30 after another power or motion restriction clears. A preview refused during recovery is discarded. Additional decoders cost energy. The fanless Air baseline still needs measurement.

## Work locally

For the app and tests, clone just the files held in ordinary Git.

```sh
mkdir -p "$HOME/src"
GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/rob-linton/Stillwick-release.git "$HOME/src/Stillwick-release"
cd "$HOME/src/Stillwick-release"
```

If that folder already contains this repository, check `git status` for local work first. Use `main` for Stage 23. The [individual planning trial](Mac/Tests/Minds.md) describes Stage 15. The earlier Morning Post checkpoint is tagged `stage-12-checkpoint`. The [asset guide](CREDITS.md) covers the original painting and insect sound masters for anyone rebuilding the artwork or night recordings.

Read the [repository instructions](AGENTS.md) and [design guide](DESIGN.md) before making changes.

## What has been checked

The [Mac workflow](.github/workflows/mac-playback.yml), when enabled, runs `bash Mac/build.sh` followed by `bash Mac/test.sh --parallel` on Apple silicon for pushes to `main` and stage branches and for pull requests into `main`. It checks signatures, bundled resources, playback, village replays, [guest ranking and invitations](Mac/Tests/Memory.md), [family succession and the calendar](Mac/Tests/Generations.md), and the [seasonal simulation, scene layers, journal and night samples](Mac/Tests/Seasons.md#reproduce). The Stage 10 checks also cover [trading, repairs and the lunch decision](Mac/Tests/Economy.md). Stage 11 adds [households, linked stories, room and passenger animation, and journal checks](Mac/Tests/Stories.md). Stage 12 covers [morning plans, dispatches, the journal and stereo cues](Mac/Tests/MorningPost.md). Stage 14 checks [the planner and the two-process handoff](Mac/Tests/Foresight.md). The workflow loads the saver in a test host. Installed playback, power measurements, live display and audio checks and the optional FFmpeg reviews remain separate tests.

The [offline test dispatcher](Mac/Tests/RunGroups.sh) runs the signed bundle checks once and then starts three independent groups on the same runner. Each has a private temporary directory. All groups must pass. Running `bash Mac/test.sh` without flags keeps the same checks in sequence. Use that mode for optional model and GPU trials. The [local release procedure](Mac/Recovery/Stages.md) keeps building and testing separate from installing the pair.

An earlier Apple silicon build compiled the app and saver, verified local signatures and media copies, tested desktop admission rules and loaded the saver in a separate test process. It exercised preview, duplicate start, stop and late callbacks.

After the normal checks, run `bash Mac/test-live.sh` on AC power with the desktops visible. It opens temporary click-through windows, requests the desktop preview and loads the saver bundle in a separate AppKit host. Avoid input during the short saver check. It checks for advancing frames, silent playback, display sleep permission, independent pauses and teardown. It does not install the saver or change preferences. Test the installed saver separately.

For focused checks without opening visible windows, choose one mode.

| Command | Check |
| --- | --- |
| `bash Mac/test-live.sh --places` | Check an actual construction appointment, pause, resume and one saved completion using offscreen muted players on the connected displays. |
| `bash Mac/review-stage15.sh 30 71 paired` | Compare [individual and collective planning](Mac/Tests/Minds.md) on two isolated villages. Use external power. |
| `bash Mac/review-stage14.sh 3` | Compare [three days of direct ranking and local planning](Mac/Tests/Foresight.md) on a disposable village. |
| `bash Mac/review-stage13.sh` | Make the [Stage 13 gallery](Mac/Tests/Places.md) with both films, village journal and saver layouts. Requires FFmpeg. |
| `bash Mac/review-places.sh` | Render close-ups of the work and visits with synchronised effects using FFmpeg. |
| `bash Mac/test-live.sh --motion-pixels` | Compare original and compact drawings on an offscreen Metal target. Check three apprentice poses per movement at three scales and all 208 smith and 299 calico drawings at two scales. Each group includes a hidden-actor control. Requires mains power. |
| `bash Mac/test-live.sh --village` | Trace a minute of motion on offscreen windows matching the current displays. Check the visitors, process RSS, physical footprint, CPU time, synchronous pause duration and a frozen calendar. |
| `bash Mac/test-live.sh --trade` | Freeze both views during the first sack of flour. Hold the exact pose for a minute and verify one completed order after the original queues resume. |
| `bash Mac/review-stories.sh` | Follow three linked gifts and inspect all 14 encounters in [two silent short films](Motion/stories/README.md). Requires FFmpeg. |
| `bash Mac/review-economy.sh` | Render [one interrupted delivery and seven working shifts](Mac/Tests/Economy.md) as close-ups with market ambience in `Build/Stage10/Review`. Requires FFmpeg. |
| `bash Mac/test-live.sh --economy` | Hold the carpenter mid-repair. Check for a single fitting on the same muted players and reopen the temporary ledger. |
| `bash Mac/test-live.sh --post` | Follow a real cargo run in a private village, hold the ship past the original arrival and check both the resumed delivery and player release. |
| `bash Mac/test-live.sh --stories` | Pause the giver for 64 seconds, check every layer and mask, then follow the parcel to the other person. The same muted players resume and the temporary ledger must record one gift. |
| `bash Mac/review-seasons.sh --panel all` | Make [four-season reviews](Mac/Tests/Seasons.md) for all three streets, including a summer night, plus a continuous 45-second listening copy in `Build/Stage09/Review`. Requires FFmpeg. |
| `bash Mac/test-live.sh --seasons` | Follow the change from leaves to snow in an offscreen two-season test, then check pause and resume. |
| `bash Mac/review-neighbourhood.sh` | Record a 45-second edit of all three streets with sound and export five full-size stills to `Build/Stage06`. Requires FFmpeg. |
| `bash Mac/review-neighbourhood.sh --fishing` | Follow a cast at the river and review the three banks. |
| `bash Mac/review-jobs.sh` | Render seven close-ups of the work and play routines with the street ambience. |
| `bash Mac/test-live.sh --work` | Interrupt a harvest, check the resting pose and confirm a single stock change on resumption. |
| `bash Mac/test-live.sh --families` | Follow two partners and two witnesses in muted offscreen views. Pause mid-ceremony, check the layers, memory and idle wakeups, then compare resumption with uninterrupted playback. |
| `bash Mac/test-live.sh --pauses` | Pause and resume ten times with the same offscreen windows and muted players. Check fresh actors, stopped clocks, release of the drawing sheets and synchronous pause times. |
| `bash Mac/test-live.sh --rest` | Extend the village trace with ten minutes at rest. Sample process CPU time, wakeup counters, movie positions, animation keys, memory and village state on each side of a single wait. |
| `bash Mac/test-live.sh --wakeups` | Compare resting process activity in two offscreen windows with both films, each film alone and neither film attached. Requires two displays. Allow about eight minutes on mains power. |
| `bash Mac/review.sh` | Make a 33-second silent edit of the handoff and both walkers on each street. Requires the Motion dependencies and FFmpeg. |
| `bash Mac/test-live.sh --projection` | Run two muted offscreen streets on a private test channel. Check startup without confirmation, owner loss, retry and removal of the second street while a new request is pending. |
| `bash Mac/test-live.sh --continuity` | Use the companion writer with a temporary SQLite save and two silent offscreen streets. Check delivery, dismissal, reversed startup order, missed renewals and a new owner reopening the saved village. Drop one reply and check that both queues continue. Withhold the repeat as well while the market decodes audio at zero player volume. Check both players stop, a late reply stays inert and a single delivery survives restart. |
| `bash Mac/test-live.sh --peers` | Start four separate muted AppKit players in turn. Verify both streets across staggered dismissal, abrupt player loss, a companion shutdown and recovery from a temporary ledger. |
| `bash Mac/test-live.sh --soak` | Play two muted offscreen streets for three ten-minute intervals. Reopen a temporary ledger between intervals, reverse the start order and check both movies, movement, deliveries, clock drift and resource use. Allow about 32 minutes on mains power. |
| `bash Mac/test-live.sh --streets` | Run three muted offscreen views with a temporary companion save. Check the return of the market, a relaunch in mid-walk and both people swapping streets on their next round. Allow about three minutes. |
| `bash Mac/test-live.sh --queues` | Check three queues and the market sound route at zero player volume. Pause and resume across loop changes, inject two decoder stalls on one street, cover and uncover a resting desktop, and test a manual retry after failure. |
| `bash Mac/test-live.sh --audio-flow` | Measure decoded market audio before a pause, after resuming and after a natural loop. The test uses zero player volume, reads no microphone or system audio and keeps no samples. Allow about a minute after compilation. |
| `bash Mac/test-live.sh --cycles` | Run 100 launches in an isolated AppKit host, with preview, interrupted starts, mock display changes and memory checks. Allow several minutes without input on external power. Input still dismisses the saver. The test restarts an interrupted launch and stops after 40 interruptions. |
| `bash Mac/test-live.sh --remote` | Give the built saver each connected screen's dimensions in reverse order. This and the cycles check use a signed copy with separate sound preferences. Simulate windows that all report the primary display. Detach the video layers during startup and check reattachment, size, movie selection and shutdown. |
| `bash Mac/test-live.sh --remote --sound` | Repeat with audible ambience through the first koi splash using a temporary preference in the test process. |

When replacing a development build, macOS can keep the earlier saver loaded even when the Settings preview has updated. Check a full run. The new saver records a start and stop per active panel in Console under `com.rob-linton.stillwick.saver`. If the old build persists, a fresh login starts a new user session. Save work before logging out.

Test a second full-screen launch in the same session. Watch the mill, swallows and river on both runs and listen for the first splash. On this Mac, Core Media's `IQ-CA` log shows the count of frames displayed by each queue and its display size after about six seconds. A queue can decode the entire movie while the viewer sees a still. Check for positive displayed counts on both screens and for both queues to stop on dismissal.

The [Stage 09 hot-corner check](Mac/Tests/Seasons.md#installed-hot-corner-restart) recorded two starts on one M3 Pro, including a restart without a separate saver engine. It did not measure the sound level on that restart or qualify a ten-minute idle launch.

These development bundles use ad hoc signatures. They are not notarised for public distribution. [Local playback checks](Mac/Tests/Playback.md)

The [village engine](Mac/Village/README.md) handles the calendar, households, work and goods. The [local model](Mac/Village/Memory.md) ranks possible social visits. The [family register and calendar](Mac/Village/Generations/README.md) carry households and trade succession across seasons. The [plans](PLANS/README.md) describe further trials.

## Where to edit

| Area | Source |
| --- | --- |
| Leaf menu, preferences and family history | [App](Mac/App) · [Village Journal](Mac/App/Journal.md) |
| Visibility, idle rules and Finder window | [Desktop](Mac/Desktop) |
| macOS saver lifecycle | [Saver](Mac/Saver) |
| Poster, movie, power and idle time | [Shared](Mac/Shared) |
| Village clock, errands and delivery stock | [Village](Mac/Village/README.md) |
| Per-view playback, scene handoff and saves | [Playback](Mac/Playback) · [Transport](Mac/Transport) |
| Walk geometry, occlusion and native animation | [Routes](Mac/Routes) · [Scenes](Mac/Scenes) · [Resident](Mac/Resident) |
| Drawings, props and route | [First delivery](Motion/residents/README.md) |
| Build checks | [Tests](Mac/Tests) |
| Editable art, motion and sound | [Motion](Motion/README.md) · [Seasonal paintings and night ambience](Motion/seasons/README.md) |

To remove the background, quit Stillwick. To remove an installed saver, select another saver first and remove only the Stillwick bundle from the Screen Savers folder where you installed it. The saved village stays in Application Support.
