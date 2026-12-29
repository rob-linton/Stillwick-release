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
4. Change bookings while the next departure is still possible. A walker already on a hidden street finishes that crossing off camera. A returning view samples the same phase. A brief interval behind a door is intentional. The code never duplicates a traveller to populate an empty panel. The cat stays at the bakery.

## Ownership and recovery

The menu app owns the exclusive writer lock in `~/Library/Application Support/Stillwick`. It saves one versioned snapshot and the matching delivery events in a SQLite transaction. Receipts are keyed by round and action and trimmed to recent rounds. Save on transfers, at ten seconds of progress between transfers, and on pause. Quitting drains queued writes. A crash can lose progress since the last successful commit. Restart uses a fresh monotonic origin. No simulation runs to repay the gap. A failed restore or save pauses the app.

While the app is open, the system saver requests a projection for its active display set. The request and replies carry a generation identifier. The agent checks the system engine, input age, screen layout and power separately. The saver reads a single private 64 KiB maximum scene file and derives the same deterministic poses without a database connection. Host callbacks renew the request. Missing acknowledgements, expired scenes or a dropped owner stop the shared presentation. A change in participating screens gets a new generation. These are local prototype checks. Distributed notifications do not authenticate a peer.

When the menu app is closed at startup, the full saver can still play a self-contained, unsaved village with the regular host stop and audio rules. Standalone time never changes the saved village. No login item is registered. The [installed-host gate](../../PLANS/02-macos.md) for shared progress remains open.

## Resource bounds

A process decodes a single set of atlases on a utility task and shares it across screens. The two new actors use 24 fps or slower source clips. There is no per-person display link, audio queue or model. Pausing copies only the held sprite cells, releases the books when the last view leaves, cancels the shared alarm and mutes the players. Dismissal removes the layers and players. A late decode cannot start a dismissed view. A memory warning, thermal restriction, battery power, Low Power Mode or Reduce Motion suspends playback.
