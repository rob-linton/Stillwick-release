# Stage 23 · A village that questions itself

[Public inquiries](Inquiries.md) cover evidence, expertise and votes. [Research](Research.md) explains personal estimates, dated forecasts, alternate cart orders and records across generations. See the [journal](../App/Research.md), [street scenes](../Scenes/Fieldwork.md) and [verification guide](../Tests/Review.md).

## Stage 22 · A village that learns to compromise

[Political memory](Beliefs.md) explains personal values, persuasion, the public archive and longer forecasts. [Compromise](Compromise.md) covers questions, new ballots and policy conditions. See the [journal](../App/Community.md), [street meetings](../Scenes/Encounters.md) and [verification guide](../Tests/Deliberation.md).

## Stage 21 · A village that governs itself

[Council](Council.md) explains temporary representatives, debate, policy effects and review. [Local inference](../Language/README.md) covers the matched policy comparisons. [Reproduce the trials](../Tests/Governance.md) on disposable villages.

## Stage 20 · A village that organises itself

[Public work](Collective.md) ties proposed construction and repairs to voluntary contributions, independent decisions, [site meetings](../Scenes/Gatherings.md) and actual work shifts. [Project trials](../Tests/Organisation.md) cover the local worker, projection, migration and outcomes.

## Stage 19 · A village that adapts

[Negotiation](Negotiation.md) links each response to a particular interrupted agreement. [Learning](Learning.md) updates personal values, traits and estimates from settled experiences. [Local inference](../Language/README.md) can use a GPU comparison of the same proposals under different conditions. Format 13 retains the existing ledger and adds a bounded history of changes. See the [checks and previews](../Tests/Adaptation.md) and the [four-policy comparison](../Tests/Research.md).

## Stage 18 · A village of its own

[Resident initiatives](Society.md) can lead to independent replies, reserved visits and lasting changes in how people see one another. The [owner](../Playback/TeaWorker.swift) budgets the local model. The [second process](../Transport/Reflection.md) reproduces accepted decisions. Format 12 adds a bounded social ledger while keeping earlier history. See [tests and previews](../Tests/Initiative.md) and [the three-policy study](../Tests/Research.md).

## Stage 17 · A village that thinks

[Resident reflection](Reflection.md) lets people draw different conclusions from the same event. [The scheduler](CognitionScheduler.swift) shares the language worker with the village planner and the [relay](../Transport/Reflection.md) keeps the saver in step. Format 11 adds up to 48 typed records and reads earlier villages with no invented history. See [checks and measured request time](../Tests/Cognition.md).

## Stage 16 · The thinking village

The [local language worker](../Language/README.md) receives a [bounded brief](Thought.md). A separate [Metal comparison](MetalStrategy.md) weighs acting now against waiting. [StrategicPlanning](StrategicPlanning.swift) combines those results with the completed CPU rounds. The owner and saver must accept the same opportunity before displaying a saved plan. Format 10 keeps up to 24 records and reads earlier villages with an empty plan list. See the [tests](../Tests/Thinking.md).

## Stage 15 · A mind of their own

Follow [personal evidence and reflection](Cognition.md), [individual choices across seasons](Strategy.md) and [overnight forecasts](Outlook.md) into the [journal](../App/Journal.md). The [Stage 15 measurements](../Tests/Minds.md) compare fixed menus, two diverging villages and full search on external power. Format 9 starts past villages with new private profiles and preserves existing histories.

## Stage 14 · A village that plans ahead

[Local planning](Foresight.md) compares several days of possible consequences on this Mac. Only the validated choice reaches the village. The [checks](../Tests/Foresight.md) compare the result with direct model rankings and follow an accepted decision into the saver.

## Stage 13 · A village that remembers

[Places](Places.md) explains community projects, care, memories and the morning walk. The [Live journal](../App/Journal.md) receives the twelve most recent entries. Format 8 reads the existing register and post, and records new projects from the first daylight shift after upgrade. See the [checks](../Tests/Places.md).

## Stage 12 · The Morning Post

Follow [morning plans and deliveries](MorningPost.md) across watched days. [The postal service](../Scenes/Postal.md) uses the existing village clock and reports its journey to the [journal](../App/Journal.md). Format 7 starts with empty mail and retains old balances and bookings. See the [upgrade and replay checks](../Tests/MorningPost.md).

## Stage 11 · A village of stories

Follow a [gift through three streets](Stories.md). [Household credits and provisions](Households.md) follow real families through changes of home and trade. Check the [journal](../App/Journal.md) against the [saved meetings](../Tests/Stories.md). Format 6 adds these records at the upgrade tick and keeps the existing market and family register.

## Stage 10 · A living economy

Follow [one delayed order](Trade.md) and [one offer of bread](Help.md). The [market ledger](../App/Journal.md) connects events by repair number. The [checks](../Tests/Economy.md) cover supply, memory, playback, recovery and the upgrade to schema 5.

## Stage 09 · Seasons and the village journal

[Seasons](Seasons.md) describes the seasonal market, the saved workshop wait and winter gifts. [Village Journal](../App/Journal.md) opens the companion's record of the same year. The [Stage 09 checks](../Tests/Seasons.md) include an interrupted year, an isolated upgrade and a comparison that changes a single personal memory.

## Stage 08 · Families and generations

The [living population](Generations/README.md) starts at 18 and can change over the years. [VillageLife](VillageLife.swift) joins the market to the calendar. [FamilySchedule](FamilySchedule.swift) reserves street time, [EveningVisits](EveningVisits.swift) supplies social options and [FamilyRegister](FamilyRegister.swift) records identities and life events. The [native check](../Tests/Generations.md) exercises both the saver and the companion sources.

## Stage 07 · Memory and personality

Read [how encounters become memories](Memory.md) for the ten dispositions, decisions, gestures and save format. The [Stage 07 checks](../Tests/Memory.md) include a comparison of two ways to choose a guest.

Follow a tray of four rolls from the bakery to the forge. The apprentice waits for a response. The smith lowers the hammer, greets her, picks up the tray and eventually goes out. The calico has its own business on the bakery wall. Watch its ears after a splash.

Eight neighbours join them. On the first morning the merchant brings flour, the baker starts work and the post carrier visits the fruit stall. Watch the fisherman cast at the river and bring his catch to the fruit seller later in the morning. Come back after a few days to see familiar customers greet each other.

## How to run it

Build with `bash Mac/build.sh` and run `bash Mac/test.sh` at the repository root. Open `Build/Stillwick.app` on external power and choose **Try Motion for 30 Seconds**. Leave the leaf menu app open to keep the saved village available. See [Mac setup](../../MAC.md) for the full screensaver and [measurements](../Tests/Neighbourhood.md) for the limits of the current tests.

Run `bash Mac/review-social.sh` for the walk, oven lesson, tea and bread gift. It writes four close-ups with sound and a pair of stills comparing guests in `Build/Stage07/Review`. Pass the path to a separate app as the first argument when checking an isolated build.

Run `bash Mac/review-neighbourhood.sh` with FFmpeg after building. It writes `Build/Stage06/Neighbourhood.mp4` and five stills. The 45-second review uses a private village and the same native layers as the app. It cuts ahead between errands, uses a 30 fps recording clock and fades the market sound at cuts. It never changes the desktop or the saved village. Pass an absolute path to a different app bundle as the first argument to check an isolated build.

To review just the Stage 05 choreography without changing a desktop, install the [Motion dependencies](../../Motion/README.md) and FFmpeg, then run `bash Mac/review.sh`. It writes a silent 33-second edit and full-size still to `Build/Stage05/Village.mp4` and `Build/Stage05/Exchange.png`. This samples two seeded rounds over the illustrations. It cuts ahead to each outing. The native presentations run continuously over the animated films.

## Where to make a change

| Concern | Source |
| --- | --- |
| Active time, pauses, dates | [VillageClock](VillageClock.swift) and [VillageAgent](VillageAgent.swift) |
| Choose an outing, wait, meet, take the bridge or head home | [Scheduler](Scheduler.swift) and [Resident](Resident.swift) |
| A roll changes hands | [Inventory](Inventory.swift), [VillageState](VillageState.swift) and [VillageLedger](VillageLedger.swift) |
| Choose visits and pair a caller with a host | [DailyRounds](DailyRounds.swift), [Neighbour](Neighbour.swift) and [Neighbourhood](Neighbourhood.swift) |
| Reserve an order, change stock or set prices | [MarketCall](MarketCall.swift) and [Market](Market.swift) |
| Food, money, meetings and invitations | [Households](Households.swift) and [Friendships](Friendships.swift) |
| Dispositions, first-hand memories and relationships | [Personality](Personality.swift), [Recollections](Recollections.swift), [SocialLife](SocialLife.swift) and [Acquaintance](Acquaintance.swift) |
| Household visits and workshop choices | [DailyRounds](DailyRounds.swift) and [WorkshopHabits](WorkshopHabits.swift) |
| A local invitation | [Invitation](Invitation.swift), [TeaRanker](TeaRanker.swift), [TeaWorker](../Playback/TeaWorker.swift) and [TeaSelection](TeaSelection.swift) |
| Shared encounters | [SocialMeeting](../Scenes/SocialMeeting.swift), [TeaTable](../Scenes/TeaTable.swift) and [TeaTableInk](../Scenes/TeaTableInk.swift) |
| Hammer, handover and cat behaviour | [Workshop](Workshop.swift) and [Calico](Calico.swift) |
| Geometry, connectivity, planted feet and foreground silhouettes | [Routes](../Routes) |
| Apprentice body parts, drawing sheets and reference walk | [Resident](../Resident) |
| Book a shop, place both participants and choreograph a visit | [NeighbourPlan](../Scenes/NeighbourPlan.swift), [NeighbourSite](../Scenes/NeighbourSite.swift) and [NeighbourCue](../Scenes/NeighbourCue.swift) |
| Animate one visitor, a shelf or a handover | [NeighbourActor](../Scenes/NeighbourActor.swift), [TradeCounter](../Scenes/TradeCounter.swift) and [TradeInk](../Scenes/TradeInk.swift) |
| Sky, street lights, fireflies and sound level | [Daylight](../Scenes/Daylight.md) and [MarketAmbience](../Playback/MarketAmbience.swift) |
| Atlas playback and depth, one presentation per street | [Scenes](../Scenes) |
| Which views are alive, single deadline, ownership | [Playback](../Playback) |
| Temporary scene, peer expiry and serial writes | [Transport](../Transport) |
| Editable artwork | [Apprentice](../../Motion/residents/README.md), [smith](../../Motion/villagers/smith), [calico](../../Motion/villagers/calico/README.md), [neighbours](../../Motion/neighbours/README.md) |

## Time and the bread round

One second of admitted time gives 60 choreography ticks. A tick is a unit of saved progress. The run loop wakes at the next action, transfer or visibility change, with a one-second maximum interval during playback. Core Animation interpolates the motion. The prototype calendar starts at 06:00 and advances one day every twelve minutes of admitted time.

The initial stock is twenty rolls at the bakery and four in the basket. The stool holds the tray from the apprentice's offer until the smith's pickup frame. When the basket needs a refill and the shop is empty, the apprentice opens a reserved batch of twenty-four. The baker can hold up to three batches. A rush order from outside the village counts as an import if those run out. Each delivery provisions the smith's table up to its pantry limit. The forge count still records total receipts.

The [scheduler](Scheduler.swift) uses a saved seed and picks a round at a time. It reuses pieces of the full-quality Stage 04 drawing sequence. Waits, the bridge decision and the outing are independent of the film loop. The smith finishes a stroke before the handoff. The cat can ignore the trip entirely and fall asleep.

## The market day

The other eight people make appointments on the hour. Each lasts 30 seconds of Living time. At the start the buyer sets aside coins and the seller reserves stock. Halfway through, the goods change hands, the seller receives the payment and the two record their meeting. Stock on display includes reserved goods right up to that exchange. A pause preserves the reservation. The clock jumps directly to each deadline with no timer per person.

The oven uses a sack of flour for each bake. It sets aside rolls for the forge, puts up to three loaves on the counter and feeds the baker's household. The fruit seller grows produce and buys fish. The fisher wears out the tackle after two catches. The smith needs iron to repair it. The merchant supplies flour, fruit and iron, with a delay to flour and iron every fifth day. An unfilled order becomes a wait. A poor catch can send the child to the fruit stall before supper.

[WorkRoutine](../Scenes/WorkRoutine.swift) reads the current booking. The baker draws a loaf from the oven and the fruit seller picks a pear around the half-hour settlement. A wait skips the routine. The post, tea, kite, scales and sparrows have their own offsets on solo rounds. Deliveries, visits and shared counters retain their existing gestures. Replaying a pose never changes the stock or the save.

On a fresh two-screen morning with seed 71, look for the post and fruit harvest around 06:30, baking around 07:30, tea and the kite around 08:30, the scales around 15:30 and sparrows around 17:30. Supplies and available streets can change the appointments. After building, `bash Mac/review-jobs.sh` finds each first booking in a private village and cuts twelve seconds per resident into `Build/Stage06/Jobs/VillageJobs.mp4`.

The [fishing trip](../Scenes/FishingTrip.swift) follows the booked order. At dawn he can test the water and reel in an empty hook. In spring and autumn the 07:00 and noon orders reserve tackle for real catches. The morning cast moves to 05:00 in summer and drops out in winter. At half past a fish comes out of the water as the market adds it to his catch box. At 09:30 and 14:30 he can deliver one to the fruit seller. A failed reservation leaves the rod folded. The saved booking and clock determine the pose on both sides of a pause.

Run `bash Mac/review-neighbourhood.sh --fishing` after building to see the morning trip in `Build/Stage06/Fishing.mp4`. This 14-second crop uses the moving East film and market ambience. The three accompanying stills show the banks on Skygarden, West and East.

Each of eight households has a purse and room for two days of food. The apprentice eats with the baker and the child with the elder. At 19:30 the households share any spare portions before counting missed meals. At dawn the village distributes coins from shops holding more than eight to neighbours with fewer than five. The 64 coins include money currently set aside. These quantities are prototype tuning choices.

Each pair records at most one meeting per village day. Receiving a delivery builds affection faster on the recipient's side. After two days of meetings, neighbours can give a longer greeting. The usual evening invitation weighs affection, recent meetings and a seeded draw. A validated local choice can select a different guest. New appointments keep the streets quiet from 22:00 through 04:59. The baker opens at 05:00 and the workshop at 06:00. The [last departure](WorkshopHours.swift) varies with the season.

## Choosing a street

1. [StreetPanel](../Shared/StreetPanel.swift) assigns the market and up to two extensions from the non-overlapping screen frames. The left street has a post office and the right street has the baths.
2. [DesktopController](../Desktop/DesktopController.swift) checks window occlusion. [StillwickSaverView](../Saver/StillwickSaverView.swift) checks the system's full-size view, current ownership, input, power and delivery of callbacks. It cannot infer remote visibility from its local occlusion flag. Settings thumbnails contribute no demand.
3. [VillageSession](../Playback/VillageSession.swift) passes the union of views currently admitted to play to the scheduler. The market may be covered. Without an active view the clock stops. On a single visible market the apprentice and smith stay there. With a wing, the smith visits it and the apprentice makes regular outings. The two use the narrow east quay at different times. With both wings present they take opposite sides and swap assignments on subsequent rounds.
4. Change bookings while the next departure is still possible. If a wing returns before that decision, the smith can still follow the apprentice down the east quay and the apprentice can take a west-only trip from the bakery. A walker already on a hidden street finishes that crossing off camera. A returning view samples the same phase. A brief interval behind a door is intentional. The code never duplicates a traveller to populate an empty panel. The cat stays at the bakery.

5. At each village hour, assign the other households to the visible district. Reserve the fishing bank first. With both wings open, the fisherman uses East in the morning and West at noon. With only the market visible he takes the near path below the fruit stall. Keep a caller and a host on the same street. Allocate paired visits before other solo errands, using a different street for each appointment while space permits. Overflow work can stay indoors. Leave the current destinations pinned until the next hour, even through a disconnect. A hidden street requests no new drawing.
6. Walk from behind the flowers, post or doorway to the counter. Use whole strides at the local perspective. At a sale, the two people reach for one shared prop. Their hands overlap for a few frames at half past. An invitation uses a greeting, and an unavailable order leaves the stock where it was. A visitor turns before walking back.

## Ownership and recovery

The menu app owns the exclusive writer lock in `~/Library/Application Support/Stillwick`. It saves one versioned snapshot and the matching delivery events in a SQLite transaction. Receipts are keyed by round and action and trimmed to recent rounds. Save at each market deadline, on bread transfers, after ten seconds of progress between saves and on pause. Closing the owner ends any projection, stops listening for new requests, drains queued writes and releases the writer lock. A crash can lose progress since the last successful commit. Restart uses a fresh monotonic origin. No simulation runs to repay the gap.

Version 3 saves bounded personal memories and the latest invitation. A Stage 06 village retains its active appointments. History begins with events witnessed after migration. An old snapshot claiming version 2 while already carrying memories fails validation. Back up the support folder with the app quit before trying the new pair. See [memory and recovery](Memory.md).

Version 2 added household balances, bounded pair histories, the current appointments, their district and a revision for each half hour. A Stage 05 save keeps its identity, clock, route, bread stock and receipts. New households begin at that instant without replaying earlier days. If the exchange for that hour would already have passed, they start on the next hour. The next save writes version 3. [EconomyTests](../Tests/Stage06/EconomyTests.swift) checks the market and [EconomyLedger](../Tests/Stage06/EconomyLedger.swift) reopens temporary databases around each handover and during migration.

The writer checks the previous state inside its transaction. The [checkpoint checks](DeliveryCheckpoint.swift) verify stock and retained receipts on restore. An outing can change while it is still pending. It cannot change an already recorded transfer time. Even after an earlier schedule has been discarded, its offer and pickup must allow the smith time to reach the tray. A failed restore or save pauses the app and leaves the previous checkpoint intact. A successful explicit restore is required before the writer can continue.

While the app is open, the system saver requests a projection for its active display set. The request and replies carry a generation identifier. The agent checks the full-screen session, input age, screen layout and power separately. The [reader](../Transport/SceneReader.swift) validates a single private scene file of at most 260 KiB and signals that the read succeeded. The app checks eligibility again. Only after its acknowledgement can the saver start the films and sound and derive the same deterministic poses without a database connection.

Host callbacks renew the request for the entire display set. The reader sends one numbered [pulse](../Transport/SceneSignal.swift) at a time. Each ticket starts at one. The app accepts only the next number and echoes it in its acknowledgement. Repeated and skipped numbers earn no time. The reader accepts only the reply to the outstanding pulse. The [versioned notification names](../Transport/SceneSignals.swift) keep older peers from reserving a scene. Install a matching pair to resume playback.

If a renewal reply goes missing, the reader can ask for one repeat on a later eligible host callback, at least 0.4 seconds after the pulse. Both screens share this request. The writer checks eligibility and expiry again and can repeat only its latest confirmed renewal. A repeat earns no time and creates no new deadline. There is no extra timer. The first pulse still needs its original confirmation. A missing pulse, two lost replies or a peer that does not recognise the repeat request still lead to expiry.

Each process moves one [deadline](../Transport/SceneDeadline.swift) on confirmation. The reader measures from the instant it sent the pulse, so a delayed reply cannot add transit time to the lease. If either side stops responding, the other can retire the request after 1.8 seconds even without further host callbacks. On lost contact the app credits time only up to its last accepted pulse. The reader explicitly abandons a failed or expired handoff, including a dismissal while still waiting for the first acknowledgement. This releases the desktop promptly even if the writer renewed its own deadline just before a reply was lost. Only a deliberate stop of an admitted, unexpired presentation can earn time up to dismissal. An inaccessible scene directory ends the presentation and allows a fresh attempt on the next launch.

The [panel batch](../Playback/PanelBatch.swift) groups starts over 120 ms using one deadline. Withdrawing a street changes local eligibility immediately or retires the old shared request. When a street joins an active projection, sample and pause the outgoing local clock at the change of display set. The remaining views hold that pose while the companion checks the new request. The last stop cancels the batch. A new display set gets a new generation. A reply arriving after 1.8 seconds cannot revive it. Both processes resume at the last complete 1/60-second tick. These are local prototype checks. Distributed notifications do not authenticate a peer.

The [publisher](../Transport/ScenePublisher.swift) remembers the last 32 distinct retired requests, including rejected starts and cancellations received before their requests. A duplicate cannot evict the live scene while its identifier remains in this list. A fresh identifier can take over without waiting for the previous host to finish. This in-memory history cannot catch an unseen older request, a request beyond the bound or one from before the app restarted.

At shutdown the app waits for pending scene writes before giving up the writer lock. The retiring publisher cannot then replace the next owner's scene file. The file queue may send results asynchronously to the main thread and must never wait for it. Normal pauses, street changes and saver dismissal do not wait for the file queue.

The system can ask for a remote background again after the full saver has exited. Each remote view tracks the [original engine or companion](../Playback/SaverHost.swift) during its regular callbacks. On this Mac the hot corner launches the remote views without a separate engine. The companion observes the system saver start even when desktop playback is disabled. A screen lock alone cannot start the [interval](../Playback/SaverActivity.swift). An initial request can arrive within twelve seconds. Subsequent checks have to follow within three seconds. The shorter 1.8-second scene deadline still applies to each ticket. Dismissal, unlock, sleep and session departure end the interval and release the reservation. No extra polling runs at rest.

With the menu app closed, a separate full-screen engine can still play a self-contained, unsaved village with the regular host stop and audio rules. A remote view without either an engine or a confirmed handoff stays still and silent. Standalone time never changes the saved village. No login item is registered. The [first installed trial](../Tests/Playback.md) confirmed shared progress on one setup. The [Stage 09 retest](../Tests/Seasons.md#installed-hot-corner-restart) covered restarting from the hot corner on the same Mac. The full [installed-host gate](../../PLANS/02-macos.md) remains open.

## Resource bounds

A process shares one set of drawings across its screens. The apprentice keeps her 60 Hz choreography. The smith, calico and neighbours use 24 fps or slower source clips. There is no per-person display link, audio queue or model. A visible desktop freezes all its participating panels at the same tick. Pausing mutes the players and cancels the shared alarm when the last view leaves. Covering a panel or dismissing it removes its layers and player, so it cannot show an old pose on return.

The [motion packer](../Tools/PackMotion.swift) makes four lossless PNGs per visible stretch of the apprentice’s route. Each [page](../Scenes/MotionAtlas.swift) maps the original drawing numbers to new rectangles. Both legs still share one sheet. For each page the [packer](../Tools/MotionBorders.swift) omits only empty margins shared by every drawing. It leaves two native pixels around the occupied area and pivot wherever the source permits. One [adjusted anchor](../Scenes/MotionLayout.swift) serves the whole movement. A pause restores the full drawing geometry before selecting a resting pose. The build reads the PNGs back, restores every transparent margin and compares all rows with the full sheets. The positions, stepped poses, crossing masks, turns and 60 fps timing come from the same route.

The [smith](../Scenes/SmithPage.swift) uses four groups of drawings. Work and watch share one sheet so the smith can raise the hammer and look up repeatedly without another load. The exchange, doorway and street trip each use their own sheet. The street sheet covers the entire 21-second visit, including the turn. The market can keep the vacant forge visible while a neighbouring display shows the walk.

The [calico](../Scenes/CalicoPage.swift) has three sets of drawings. Watchful pauses, movement and sleep each have their own sheet. The startle after a splash shares the movement sheet with the following turn. The cat follows its own 90-second cycle. A two-second lookahead crosses the end of that cycle and never needs more than two sheets. When the market is absent the cat requests none.

Each [new neighbour](../Scenes/NeighbourStage.swift) requests road, shop, work, social or seated pages as needed. The fisherman switches to his river page at the bank. [FishingLine](../Scenes/FishingLine.swift) uses the grip stored with each drawing and the water coordinates for the current street. [FishingStage](../Scenes/FishingStage.swift) plays finite Core Animation sequences and holds one pose at rest. The loader looks ahead 90 ticks along the current errand and can prepare the next hour during the final second. It discards pages that fall outside visible demand. If one neighbour page is missing, hide that pose and skip the visible handover when both participants cannot be drawn. The underlying booking still completes.

[Workstation](../Scenes/Workstation.swift) holds a small drawing behind a walking resident on approach and departure. Each two-second [work page](../../Motion/neighbours/README.md#at-work) includes both the hands and their equipment. One layer transaction swaps between the two arrangements. The extra cells use the same 90-tick lookahead and packed resting poses as the road drawings.

All actors share one loader and alarm. When a new display needs several actors, the next load goes to a drawing already requested by a visible layer before any further lookahead. A waiting layer shows a single full-quality pose. Once its drawing arrives, it joins the current stride.

The [planner](../Scenes/MotionPlan.swift) looks two seconds ahead on streets with participating views. It skips hidden intervals between buildings. The first load runs with the rest of the cast on a utility task. Subsequent [loads](../Scenes/MotionLibrary.swift) use one background task at a time, driven by the existing presentation alarm. A last-minute route change can hold a standing pose until the page arrives. Losing a projection or the last view cancels the outstanding request. If one of the original three actors has a missing or incomplete movement page, the [session](../Playback/VillageSession.swift) loads the original cast in the background for the rest of that presentation. The movies and village clock continue during the change. This full-sheet recovery drops the additional street cast until a fresh admission to limit the simultaneous artwork held in memory.

The [build tool](../Tools/PackPoses.swift) takes the apprentice's resting poses and every drawing for the other residents and cat from the original sheets. It compresses each cell separately with lossless LZFSE. Both bundles receive the same small `Resting.poses` index and `Resting.cells` file of drawings. The artwork task reads the index and asks macOS to map the drawings into memory when safe. At pause the [reader](../Scenes/PoseBook.swift) checks the byte range of each visible drawing before unpacking it. Only the small decoded images stay on the paused layers. The large sheets and the compressed resource leave the presentation together. For a neighbour, the small street silhouette intersecting the current drawing is copied too. The loaded road or shop book can supply a missing cell. For the original cast with compact motion pages, a missing or unreadable resting cell leaves that resident out of the still scene. This keeps the painting and props visible without decoding a large PNG on the main thread or showing part of a person. The original full-sheet path retains its PNG crop fallback.

On a visible desktop at rest, [the market player](../Playback/HeldMovieAudio.swift) also disables the enabled audio tracks already available in its paused queue. This keeps the last video frame and the loop intact. Weak references record which tracks to restore before the next play, including a silent play. The sound preference controls muting separately. Dismissals discard the records, and short waits for a companion reply skip the track changes.

The [film progress check](../Playback/MovieProgress.swift) uses the existing deadline. A decoder failure or three seconds without movement gets one new queue at the current phase. A second failure leaves that street on its silent painting until a fresh admission or explicit preview. A late decode cannot start a dismissed view. A memory warning, thermal restriction, battery power, Low Power Mode or Reduce Motion suspends playback.
