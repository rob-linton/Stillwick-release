# Stage 05 · The living village

Follow a tray of four rolls from the bakery to the forge. The apprentice waits for a response. The smith lowers the hammer, greets her, picks up the tray and eventually goes out. The calico has its own business on the bakery wall. Watch its ears after a splash.

## How to run it

Build with `bash Mac/build.sh` and run `bash Mac/test.sh` at the repository root. Open `Build/Stillwick.app` on external power and choose **Try Motion for 30 Seconds**. Leave the leaf menu app open to keep the saved village available. See [Mac setup](../../MAC.md) for the full screensaver and [measurements](../Tests/Playback.md) for the limits of the current tests.

To review the choreography without changing a desktop, install the [Motion dependencies](../../Motion/README.md) and FFmpeg, then run `bash Mac/review.sh`. It writes a silent 33-second edit and full-size still to `Build/Stage05/Village.mp4` and `Build/Stage05/Exchange.png`. This samples two seeded rounds over the illustrations. It cuts ahead to each outing. The native presentations run continuously over the animated films.

## Where to make a change

| Concern | Source |
| --- | --- |
| Active time, pauses, dates | [VillageClock](VillageClock.swift) and [VillageAgent](VillageAgent.swift) |
| Choose an outing, wait, meet, take the bridge or head home | [Scheduler](Scheduler.swift) and [Resident](Resident.swift) |
| A roll changes hands | [Inventory](Inventory.swift), [VillageState](VillageState.swift) and [VillageLedger](VillageLedger.swift) |
| Hammer, handover and cat behaviour | [Workshop](Workshop.swift) and [Calico](Calico.swift) |
| Geometry, connectivity, planted feet and foreground silhouettes | [Routes](../Routes) |
| Apprentice body parts, drawing sheets and reference walk | [Resident](../Resident) |
| Atlas playback and depth, one presentation per street | [Scenes](../Scenes) |
| Which views are alive, single deadline, ownership | [Playback](../Playback) |
| Temporary scene, peer expiry and serial writes | [Transport](../Transport) |
| Editable artwork | [Apprentice](../../Motion/residents/README.md), [smith](../../Motion/villagers/smith), [calico](../../Motion/villagers/calico/README.md) |

## Time and the bread round

One second of admitted time gives 60 choreography ticks. A tick is a unit of saved progress. The run loop wakes at the next action, transfer or visibility change, with a one-second maximum interval during playback. Core Animation interpolates the motion. The prototype calendar starts at 06:00 and advances one day every twelve minutes of admitted time. The films still depict morning.

The initial stock is twenty rolls at the bakery and four in the basket. The stool holds the tray from the apprentice's offer until the smith's pickup frame. The next batch of twenty-four is baked when the empty shop would have to refill the basket. The forge count represents total receipts so far. Consumption, prices and household finances are future work.

The [scheduler](Scheduler.swift) uses a saved seed and picks a round at a time. It reuses pieces of the full-quality Stage 04 drawing sequence. Waits, the bridge decision and the outing are independent of the film loop. The smith finishes a stroke before the handoff. The cat can ignore the trip entirely and fall asleep.

## Choosing a street

1. [StreetPanel](../Shared/StreetPanel.swift) assigns the market and up to two extensions from the non-overlapping screen frames. The left street has a post office and the right street has the baths.
2. [DesktopController](../Desktop/DesktopController.swift) checks window occlusion. [StillwickSaverView](../Saver/StillwickSaverView.swift) checks the system's full-size view, current ownership, input, power and delivery of callbacks. It cannot infer remote visibility from its local occlusion flag. Settings thumbnails contribute no demand.
3. [VillageSession](../Playback/VillageSession.swift) passes the union of views currently admitted to play to the scheduler. The market may be covered. Without an active view the clock stops. On a single visible market both people stay there. With a wing, the smith visits it and the apprentice makes regular outings. The narrow east quay can take one walker at a time. With both wings present they take opposite sides and swap assignments on subsequent rounds.
4. Change bookings while the next departure is still possible. If a wing returns before that decision, the smith can still follow the apprentice down the east quay and the apprentice can take a west-only trip from the bakery. A walker already on a hidden street finishes that crossing off camera. A returning view samples the same phase. A brief interval behind a door is intentional. The code never duplicates a traveller to populate an empty panel. The cat stays at the bakery.

## Ownership and recovery

The menu app owns the exclusive writer lock in `~/Library/Application Support/Stillwick`. It saves one versioned snapshot and the matching delivery events in a SQLite transaction. Receipts are keyed by round and action and trimmed to recent rounds. Save on transfers, at ten seconds of progress between transfers, and on pause. Closing the owner ends any projection, stops listening for new requests, drains queued writes and releases the writer lock. A crash can lose progress since the last successful commit. Restart uses a fresh monotonic origin. No simulation runs to repay the gap.

The writer checks the previous state inside its transaction. The [checkpoint checks](DeliveryCheckpoint.swift) verify stock and retained receipts on restore. An outing can change while it is still pending. It cannot change an already recorded transfer time. Even after an earlier schedule has been discarded, its offer and pickup must allow the smith time to reach the tray. A failed restore or save pauses the app and leaves the previous checkpoint intact. A successful explicit restore is required before the writer can continue.

While the app is open, the system saver requests a projection for its active display set. The request and replies carry a generation identifier. The agent checks the system engine, input age, screen layout and power separately. The [reader](../Transport/SceneReader.swift) validates a single private scene file of at most 64 KiB and signals that the read succeeded. The app checks eligibility again. Only after its acknowledgement can the saver start the films and sound and derive the same deterministic poses without a database connection.

Host callbacks renew the request for the entire display set. The reader sends one numbered [pulse](../Transport/SceneSignal.swift) at a time. Each ticket starts at one. The app accepts only the next number and echoes it in its acknowledgement. Repeated and skipped numbers earn no time. The reader accepts only the reply to the outstanding pulse. The [versioned notification names](../Transport/SceneSignals.swift) keep older peers from reserving a scene. Install a matching pair to resume playback.

If a renewal reply goes missing, the reader can ask for one repeat on a later eligible host callback, at least 0.4 seconds after the pulse. Both screens share this request. The writer checks eligibility and expiry again and can repeat only its latest confirmed renewal. A repeat earns no time and creates no new deadline. There is no extra timer. The first pulse still needs its original confirmation. A missing pulse, two lost replies or a peer that does not recognise the repeat request still lead to expiry.

Each process moves one [deadline](../Transport/SceneDeadline.swift) on confirmation. The reader measures from the instant it sent the pulse, so a delayed reply cannot add transit time to the lease. If either side stops responding, the other can retire the request after 1.8 seconds even without further host callbacks. On lost contact the app credits time only up to its last accepted pulse. The reader explicitly abandons a failed or expired handoff, including a dismissal while still waiting for the first acknowledgement. This releases the desktop promptly even if the writer renewed its own deadline just before a reply was lost. Only a deliberate stop of an admitted, unexpired presentation can earn time up to dismissal. An inaccessible scene directory ends the presentation and allows a fresh attempt on the next launch.

The [panel batch](../Playback/PanelBatch.swift) groups starts over 120 ms using one deadline. Withdrawing a street changes local eligibility immediately or retires the old shared request. When a street joins an active projection, sample and pause the outgoing local clock at the change of display set. The remaining views hold that pose while the companion checks the new request. The last stop cancels the batch. A new display set gets a new generation. A reply arriving after 1.8 seconds cannot revive it. Both processes resume at the last complete 1/60-second tick. These are local prototype checks. Distributed notifications do not authenticate a peer.

The [publisher](../Transport/ScenePublisher.swift) remembers the last 32 distinct retired requests, including rejected starts and cancellations received before their requests. A duplicate cannot evict the live scene while its identifier remains in this list. A fresh identifier can take over without waiting for the previous host to finish. This in-memory history cannot catch an unseen older request, a request beyond the bound or one from before the app restarted.

At shutdown the app waits for pending scene writes before giving up the writer lock. The retiring publisher cannot then replace the next owner's scene file. The file queue may send results asynchronously to the main thread and must never wait for it. Normal pauses, street changes and saver dismissal do not wait for the file queue.

The system can ask for a remote background again after the full saver has exited. Each remote view checks for the [original full-screen engine](../Playback/SaverHost.swift) at startup and checks its lifetime during regular callbacks. An unconfirmed launch stays on the still painting. The shared owner independently checks current eligibility. A failed handoff ends the affected presentations and their timers.

When the menu app is closed at startup, the full saver can still play a self-contained, unsaved village with the regular host stop and audio rules. Standalone time never changes the saved village. No login item is registered. The [installed trial](../Tests/Playback.md) confirmed shared progress on one setup before the additional process check. Check the new guard inside the Apple host on a future run. The full [installed-host gate](../../PLANS/02-macos.md) remains open.

## Resource bounds

A process shares one set of drawings across its screens. The two new actors use 24 fps or slower source clips. There is no per-person display link, audio queue or model. A visible desktop freezes all its participating panels at the same tick. Pausing mutes the players and cancels the shared alarm when the last view leaves. Covering a panel or dismissing it removes its layers and player, so it cannot show an old pose on return.

The [motion packer](../Tools/PackMotion.swift) makes four lossless PNGs per visible stretch of the apprentice’s route. Each [page](../Scenes/MotionAtlas.swift) maps the original drawing numbers to new rectangles. Both legs still share one sheet. For each page the [packer](../Tools/MotionBorders.swift) omits only empty margins shared by every drawing. It leaves two native pixels around the occupied area and pivot wherever the source permits. One [adjusted anchor](../Scenes/MotionLayout.swift) serves the whole movement. A pause restores the full drawing geometry before selecting a resting pose. The build reads the PNGs back, restores every transparent margin and compares all rows with the full sheets. The positions, stepped poses, crossing masks, turns and 60 fps timing come from the same route.

The [smith](../Scenes/SmithPage.swift) uses four groups of drawings. Work and watch share one sheet so the smith can raise the hammer and look up repeatedly without another load. The exchange, doorway and street trip each use their own sheet. The street sheet covers the entire 21-second visit, including the turn. The market can keep the vacant forge visible while a neighbouring display shows the walk.

The [calico](../Scenes/CalicoPage.swift) has three sets of drawings. Watchful pauses, movement and sleep each have their own sheet. The startle after a splash shares the movement sheet with the following turn. The cat follows its own 90-second cycle. A two-second lookahead crosses the end of that cycle and never needs more than two sheets. When the market is absent the cat requests none.

All three actors share one loader and alarm. When a new display needs several actors, the next load goes to a drawing already requested by a visible layer before any further lookahead. A waiting layer shows a single full-quality pose. Once its drawing arrives, it joins the current stride.

The [planner](../Scenes/MotionPlan.swift) looks two seconds ahead on streets with participating views. It skips hidden intervals between buildings. The first load runs with the rest of the cast on a utility task. Subsequent [loads](../Scenes/MotionLibrary.swift) use one background task at a time, driven by the existing presentation alarm. A last-minute route change can hold a standing pose until the page arrives. Losing a projection or the last view cancels the outstanding request. If a page is missing or incomplete, the [session](../Playback/VillageSession.swift) loads the original cast in the background for the rest of that presentation. The movies and village clock continue during the change.

The [build tool](../Tools/PackPoses.swift) takes the apprentice's resting poses and every drawing of the smith and cat straight from the six original sheets. It compresses each cell separately with lossless LZFSE. Both bundles receive the same small `Resting.poses` index and `Resting.cells` file of drawings. The artwork task reads the index and asks macOS to map the drawings into memory when safe. At pause the [reader](../Scenes/PoseBook.swift) checks the byte range of each visible drawing before unpacking it. Only the small decoded images stay on the paused layers. The large sheets and the compressed resource leave the presentation together. With compact motion pages, a missing or unreadable resting cell leaves that resident out of the still scene. This keeps the painting and props visible without decoding a large PNG on the main thread or showing part of a person. The original full-sheet path retains its PNG crop fallback.

On a visible desktop at rest, [the market player](../Playback/HeldMovieAudio.swift) also disables the enabled audio tracks already available in its paused queue. This keeps the last video frame and the loop intact. Weak references record which tracks to restore before the next play, including a silent play. The sound preference controls muting separately. Dismissals discard the records, and short waits for a companion reply skip the track changes.

The [film progress check](../Playback/MovieProgress.swift) uses the existing deadline. A decoder failure or three seconds without movement gets one new queue at the current phase. A second failure leaves that street on its silent painting until a fresh admission or explicit preview. A late decode cannot start a dismissed view. A memory warning, thermal restriction, battery power, Low Power Mode or Reduce Motion suspends playback.
