# Stillwick

*A village that wakes when your Mac rests.*

**Rob Linton** · [Build on your Mac](MAC.md) · [Design guide](DESIGN.md) · [Development plans](PLANS/README.md) · [Source licence](LICENSE) · [Art and sound](CREDITS.md)

## Introduction

**Stillwick is an AI research project about real-time village life.** The tea keeper has one spare stool and five neighbours are free. Can you tell, just by watching who comes to tea, which encounters the tea keeper remembers?

Stillwick’s [visual design and themes](DESIGN/art-and-sound.md#visual-references) draw on the warmth of Studio Ghibli’s films and the improbable machinery of *Howl’s Moving Castle*. In the market, a post boat with hinged wings banks over the rooftops to carry a fisher’s request for new tackle.

A village day takes twelve minutes of active viewing. Follow a sack of flour to the bakery, watch the apprentice carry rolls to the forge and return to see who sits together. There are no quests, scores or chores.

The [research question](DESIGN/village.md) is whether viewers can recognise a resident’s experiences in the choices a small on-device model makes for them. The engineering goal is to make those choices persist across days and displays while giving the Mac priority when its owner returns to work.

## Design summary

The companion app owns one clock and one saved village. The simulation determines who is free, what each resident knows and which goods can change hands. Five small models can rank destinations for a walk, morning plans, social visits, offers of bread and guests for tea. The village rules reserve time, move goods and settle each exchange.

In [Stage 11](#households-and-favours), one gift can prompt another on a different street. In [Stage 12](#a-plan-that-lasts-until-tomorrow), a fisher can write for new tackle and wait days for a reply. [Stage 13](#places-that-outlast-their-makers) follows a bench from its first carpenter to the people who care for it a generation later.

The app and screen saver draw these events over three painted streets. A [local film](Motion/index.html) shows the street and its soundscape. The [native application](MAC.md#first-build) adds the residents, their decisions and the journal that lets you follow an event back to its cause.

## Index

1. [Architecture and ownership](#architecture-and-ownership) · [Live journal](#the-live-journal)
2. [The village simulation](#the-village-simulation) · [Households and favours](#households-and-favours) · [The morning post](#a-plan-that-lasts-until-tomorrow) · [Places](#places-that-outlast-their-makers)
3. [Memory and on-device decisions](#memory-and-on-device-decisions)
4. [Research notes](#research-notes) · [Paired comparisons](#how-earlier-events-change-a-ranking) · [Performance](#playback-measurements)
5. [Rendering and sound](#rendering-and-sound)
6. [Playback and power](#playback-and-power)
7. [Visit the village](#visit-the-village)
8. [Run on macOS](#run-on-macos) · [Review films and checks](#review-films-and-checks)
9. [Development and credits](#development-and-credits)

## Architecture and ownership

The [development plans](PLANS/README.md) set an early test for the system.

> The first experiment uses two streets, one moving figure and a real installed saver. Show that the same person can hand off between views and that every expensive operation stops when the user returns.

```mermaid
flowchart TB
    views["Visible streets and playback policy"] --> owner["Companion app and village clock"]
    owner --> sim["Calendar, households, market, post and places"]
    sim -->|Eligible choices| worker["One CPU worker for five models"]
    worker -->|Proposal| sim
    sim -->|Validated changes| save["SQLite state and receipts"]
    save --> journal["Village Journal"]
    owner -->|Recent events while visible| journal
    sim -->|Timed scene| desktop["Desktop views"]
    sim -->|Read-only scene| saver["Screen saver"]
    art["Street films, drawings and sound"] --> desktop
    art --> saver
```

The [companion](Mac/Playback/VillageRuntime.swift) coordinates the active streets. A [single writer](Mac/Transport/VillageStore.swift) saves the snapshot and delivery events in one SQLite transaction. After the smith collects a tray, a restart must preserve both the stock change and the receipt.

When the saver takes over, the desktop pauses its movies and sound. The [scene publisher](Mac/Transport/ScenePublisher.swift) supplies a read-only view to the saver. Numbered acknowledgements let the two processes agree on progress. For a [visit](Mac/Village/StoryChoice.swift), [morning plan](Mac/Village/GoalSignal.swift) or [destination](Mac/Village/PlaceChoice.swift), the companion sends the option number and the revision it belongs to. The saver reconstructs the same choices and rejects stale or repeated answers. If confirmation stops, shared playback settles on a silent painting. With the app closed, a separate full-screen saver process can play an independent, unsaved village. The [playback record](Mac/Tests/Playback.md) covers this handover and its limits.

### The live journal

At each half hour the [village record](Mac/Village/Bulletin.swift) selects at most one fact from the events that just settled. Quiet intervals can pass without an entry. The last twelve entries share the same saved snapshot as the households and projects.

Open **Village Journal… → Live** in the leaf menu. The [Live page](Mac/App/Journal.md#watch-the-village) listens to the companion only while visible. Scroll back or choose **Hold page** to read. **Follow latest** catches up with the current twelve. The other pages use snapshots. Choose **Refresh** to update them. Browsing leaves the clock and the residents’ memories alone.

The [full screen saver](Mac/Saver/Feed.md) can show one entry on the display with the welcome scroll. It accepts entries under three seconds old and shows each for eight seconds, including the fades, with at least five seconds clear between them. Clear **Show live journal entries** in the saver’s **Options** to hide them. The desktop and settings preview stay clear.

## The village simulation

### Work and trade

The [Stage 06 neighbourhood](Mac/Village/README.md) began with ten people and a calico. Eight more residents joined as families grew. Look for the red scarf on the market towpath. The apprentice carries four rolls from the bakery to the forge. The smith finishes a stroke, greets her and takes the tray from the stool. A calico watches from the wall.

[Stage 10](Mac/Village/Trade.md) connects the grower, miller and baker through a shared cart. When an axle pin breaks, grain stays in the field. The fruit seller waits. The smith uses an iron blank to make a pin and the carpenter fits it. Only then can the cart deliver the grain to the mill. The [trade book](Mac/Village/TradeBook.swift) records the repair and the delay.

Open **Village Journal… → Market** to follow a single repair. **Field Notes** shows the baker’s latest choice and which memories were available. A separate replay tests their effect.

### Families and seasons

In [Stage 08](Mac/Village/Generations/README.md), Pip learns from Otto, grows up and can take over the bakery. Follow the ribbon from the oven lesson to the handover. The family register keeps identities and relationships across changes of occupation.

**Village Life** follows one day at a time. In **Generations**, midnight advances to the next season or an earlier milestone. Both calendars stop when the village rests. [Stage 09](Mac/Village/Seasons.md) gives the three streets one seasonal calendar. Look for a second picking in autumn and a quieter riverbank in winter. The [Village Journal](Mac/App/Journal.md) brings together family milestones and four seasons of trade.

### Households and favours

In [Stage 11](Mac/Village/Households.md), eighteen founders share fifteen purses. A co-operative circulates 384 credits between households and a wage fund. The market tills keep their own 64 coins. Taro earns two credits when he lands a catch at the fruit stall. An empty net brings in nothing. The family buys provisions for meals before building a reserve.

Follow the red parcel Jules takes to Flora at the market. Flora returns the favour on East. Later Jules takes food to Theo on West. In this [three-visit review](Motion/stories/README.md), the ordinary rules choose all three meetings. The [social calendar](Mac/Village/Stories.md) leaves room for visits at 10:00, 15:00 and 18:00 around work and family milestones. At half past, when the hands meet, a gift moves one portion between homes. The donor must still have enough for outstanding suppers and tomorrow’s breakfast.

Choose **Village Journal… → Chronicle → Favours** to trace an earlier gift to a return or a gift passed on to someone else. **Families → Household** shows the purse and pantry. The [journal](Mac/App/Journal.md#follow-a-favour) retains 32 encounters and the last 12 household transfers. Field Notes flags a missing link when the earlier record has expired.

### A plan that lasts until tomorrow

In the [Stage 12 replay](Mac/Village/MorningPost.md) with seed 71 and the Generations calendar, Taro writes to Jules for new fishing tackle. Louis sorts the letter. A post boat lifts the bag from the pier. Jules sends a crate back the next day. On the third day they meet and Taro’s family pays two credits. The household must be able to cover both the price and its meal shortfall when Taro writes and again when they meet. The money stays available for meals in between.

At 07:00 the [morning schedule](Mac/Village/MorningPlans.swift) can open one of eight kinds of plan, with up to three underway. [Mail dispatch](Mac/Village/MailDispatch.swift) records posting, sorting, flight, delivery and opening separately. A reply keeps a link to the original letter. The final meeting requires both residents on a later watched date. If either leaves or the plan reaches nine watched days, it closes and unread mail returns. Skipping seasons creates no backdated work, bills or post.

Open **Village Journal… → Stories** and select a plan. **Ambitions** shows the quoted price, recorded delays and outcome. **Post Office** follows each [letter and reply](Mac/App/Journal.md#follow-the-morning-post). The journal keeps up to ten plans and the 60 most recent steps across them. Its prose describes saved events. The model can choose among plans. Rules handle the correspondence and visits.

### Places that outlast their makers

A carpenter marks a plank, saws it to length and fits it to a bench. Two neighbours sit together. Years later, who looks after it and who still comes back?

[Stage 13](Mac/Village/Places.md) gives each street a history. The village can build one bench, clock, garden, little library, fishing pier, bakery sign, festival gate and memorial tree. A tree needs a death in the recent register. Once chosen, a site keeps its address even if that display goes away.

When the cart is ready, two households can [contribute](Mac/Village/PlaceFunding.swift) one credit each, leaving meal reserves and two spare credits in each purse. A paid bench or garden parcel can also supply a site. The [scheduler](Mac/Village/PlaceSchedule.swift) fits preparation, building and finishing around shifts, lessons and ceremonies. Each appointment consumes materials once, at half past. A proposed postal assignment can wait. A bag already in flight keeps its route.

Plants and winter surfaces weather every two watched days, other surfaces every four. The second mark of wear allows a repair. The third closes the place until someone repairs it. When the keeper leaves, a grown child or someone they raised gets first claim to [take over](Mac/Village/PlaceCare.swift). Open **Village Journal… → Places**. [Projects](Mac/App/Journal.md#follow-a-place) shows contributors, supplies and progress. **Legacy** follows changes of keeper and surviving memories.

## Memory and on-device decisions

The [memory system](Mac/Village/Memory.md) records witnessed events. The giver and receiver can remember different things about the same loaf. [Recollections](Mac/Village/Recollections.swift) keeps up to six accounts per person. Age and significance determine what fades. A separate relationship record lets the effect of repeated meetings last beyond an individual memory.

[Place memories](Mac/Village/PlaceMemory.swift) belong to the individual, even when someone else takes over their job. The village keeps up to 28 links between residents and places. A link can retain a childhood visit and the name of a former companion. Shared, childhood and recent memories have priority when space runs out.

### Five models on one worker

| Decision window | Available choices | Learned preference |
| --- | --- | --- |
| 05:30 every third watched morning · [Destinations](Mac/Village/PlaceFeatures.swift) | At least two open, finished landmarks on visible streets for one walker. | A linear model weighs interest, condition, time since use, recent visits, familiarity, childhood, shared company and family ties. |
| 06:30 · [Morning plans](Mac/Village/GoalFeatures.swift) | Two to four plans for one eligible resident. | Eight inputs include temperament, need, financial strain, help received and the outcome of a previous plan of the same kind. |
| 09:30, 14:30 and 17:30 · [Social visits](Mac/Village/PersonalGoals.swift) | Two to nine possible visits in the next hour. | Eight coefficients weigh affection, personality, absence, need, grief, kinship, a prior gift and recent repetition. |
| 11:30 · [Lunch at the bakery](Mac/Village/Help.md) | Stay at the counter or take a loaf to the merchant, post carrier or fruit seller. | A logistic model with nine coefficients weighs supplies, delays, friendship and remembered exchanges. |
| 18:30 · [A guest for tea](Mac/Tools/TeaTraining/README.md) | Choose among five neighbours for the 19:00 invitation. | A neural network with 14 inputs and 12 hidden units scores each guest using the host’s observations, relationships and personality. |

Training used authored preferences. The [destination](Mac/Tools/PlaceTraining/train.py) and [morning plan](Mac/Tools/GoalTraining/train.py) models each used 24,576 synthetic pairs. The [social model](Mac/Tools/StoryTraining/train.py), lunch model and tea model each used 16,384. Swift includes the fitted weights. Scoring runs locally on the CPU without a model download, Python or a network connection.

At 06:00 the village checks that the walker is still free and the destination still visible. If the worker supplied no usable choice, the ordinary schedule rotates through the available places. The festival gate has its own paired lantern gathering.

At 11:30 the [lunch planner](Mac/Village/HelpPlan.swift) checks the shelf and household pantries. If exactly one eligible household has an empty pantry, the rules send the loaf there. Otherwise the model can rank eligible choices. The village rechecks the proposal. For a visit, the bakery reserves one loaf at noon and hands it over at 12:30.

Only the companion runs the [worker](Mac/Playback/TeaWorker.swift). A request needs motion permission, nominal temperature, at least 120 seconds of inactivity and a load average below 0.85 per active processor. For a morning plan, the request must start before 06:45. The answer must arrive within 1.25 real seconds and before 06:50 village time. A tie, cancellation or missed deadline leaves the ordinary schedule in charge.

The leaf menu’s **On-Device AI for Plans, Visits and Mutual Aid** starts enabled. Turning it off leaves future choices to the rules. A neighbour can still remember a gift and return the favour.

## Research notes

### Tea invitations

| Usual rules · the post carrier | On-device model · the baker |
| --- | --- |
| [![The tea keeper sits opposite the post carrier in a red uniform](ASSETS/research/rules.jpg)](ASSETS/research/rules.jpg) | [![At the same table the tea keeper sits opposite the baker in a white hat](ASSETS/research/tea.jpg)](ASSETS/research/tea.jpg) |

*The same village at the same tick, with a different guest. The Stage 07 review called the model directly to reproduce the evening. It bypassed the normal desktop idle check.*

In the [Stage 07 comparison](Mac/Tests/Memory.md#replays-and-decisions), 32 villages ran for fourteen evenings each. At each decision the [test](Mac/Tests/Stage07/GuestComparison.swift) copied the same history for both choices. The model and usual rules chose different guests in **238 of 448 decisions**. The model tied 62 times and the rules chose the guest. Only the village using the model with its fallback continued to the next day.

The [Stage 07 checks](Mac/Tests/Memory.md) ran on 30 December 2026 on an Apple M3 Pro at revision `ea62410`. The comparison assumed the model could run every evening. In a separate training evaluation the model matched 138 of 144 authored choices. The expected count for the usual rule was 80. The model also had access to more evidence. Whether viewers can tell why a guest was chosen, or prefer the result to a richer set of rules, remains an open question.

### Removing one memory

In a [winter replay](Mac/Tests/Seasons.md#reproduce) using seed 1 on the tenth watched date in Generations, the cottage had three portions when the baker remembered yesterday’s lesson and two when that one memory was removed. Every purse agreed. This [evening gift](Mac/Village/Seasons.md#checks) follows an authored rule.

The [Stage 10 lunch experiment](Mac/Tests/Stage10/HelpMemory.swift) used seed 71. On the second day the baker remembered a letter and took bread to the post carrier. Removing only that memory left the baker at the counter. Across eight seeds and 24 watched dates per seed, the recipient differed from the ordinary schedule in **35 of 192 comparisons**. The [results](Mac/Village/Help.md) include 98 accepted decisions and 94 noons governed entirely by the rules.

### How earlier events change a ranking

Three experiments scored the same options twice, setting selected history inputs to zero for the second ranking. A change counted only when both rankings had a unique winner and those winners differed.

| Experiment | Input removed | Changed winners | Observed in the same villages |
| --- | --- | --- | --- |
| [Stage 11 visits](Mac/Tests/Stories.md#compare-the-same-choices) · six seeds × 160 watched days | Prior gift | **265 of 1,908** ranked choices | 241 gifts back to the giver and 194 passed on to another household. These counts include rule decisions. |
| [Stage 12 plans](Mac/Tests/MorningPost.md#decisions-and-replay) · six seeds × 128 watched days | Previous help and whether the last plan of that kind was abandoned or completed | **196 of 403** ranked choices | 696 plans completed, seven closed unfinished and 926 flights, including 142 carrying cargo. |
| [Stage 13 destinations](Mac/Tests/Stage13/CivicTests.swift) · seed 71 × 250 watched days in each of three layouts | Familiarity, childhood, shared company and family ties | **32 of 76** comparable choices | In each run, residents completed, visited and maintained all eight places. They shared 17 bench visits and used 29 paid parcels at sites. |

The [destination comparison](Mac/Tests/Places.md#replay-evidence) replayed one village in Generations with one, two and three streets. Each layout reproduced the same 80 choices with a unique winner. Removing the four attachment inputs left 76 choices with a unique winner and four ties. Interest, condition, time since use and the penalty for recent visits stayed fixed.

All three tests supplied decisions directly. In the [visit](Mac/Tests/Stage11/SocialTests.swift) and [plan](Mac/Tests/Stage12/MorningTests.swift) experiments, affinity and the options themselves still reflected past events. The results measure sensitivity to the selected inputs. How often a busy Mac admits a request and whether a viewer recognises a motive remain open questions.

The first two rows preserve the results recorded at their respective stages. When we ran the same [visit and plan tests on Stage 13](Mac/Tests/Places.md#repeating-the-earlier-decisions), the visit comparison changed 251 of 1,948 rankings and the plan comparison changed 146 of 349. The simulated histories produce different opportunities to choose as the village develops. Comparing percentages across builds cannot establish whether a model improved.

### Replay and recovery

The [paired replay](Mac/Tests/Economy.md) covered twelve villages and 4,320 watched days. One simulation called the rankers directly. A second received only decision codes. Both agreed on 900 lunch choices, 4,274 tea invitations and 43,200 meals. A [two-process check](Mac/Tests/Stage10/HelpRelay.swift) separately exercised dismissal, reopening and duplicate saves.

Three upgrade rehearsals each covered 365 watched days. The [Stage 11 rehearsal](Mac/Tests/Stage11/SocialUpgrade.swift) compared two simulations through 1,085 encounters and reopened all 365 daily saves. The [Stage 12 rehearsal](Mac/Tests/Stage12/MorningRecovery.swift) recorded 348 completed plans and 427 flights. Removing the same three history inputs changed 171 of 353 ranked choices. A [two-process test](Mac/Tests/Stage12/MorningRelay.swift) preserved a choice across dismissal and reopening. A separate replay delivered a 06:47 confirmation at 06:52. Both simulations selected the same plan at 07:00.

The [Stage 13 rehearsal](Mac/Tests/Stage13/CivicRecovery.swift) reopened a copy of a Stage 12 village daily across seven layouts. All eight places were built. The source bytes matched afterwards. A [separate test](Mac/Tests/Stage13/CivicRelay.swift) passed the destination choice through the worker, saver and saved register.

The [Stage 13 calendar trial](Mac/Tests/Stage08/CalendarTests.swift) followed 100 villages for 200 family years each. It covered 99,655 watched dates and 1,393,724 appointments. Populations ranged from 16 to 23. The largest sampled JSON snapshot was 37,274 bytes against a 65,536-byte transfer limit. The [live journal check](Mac/Tests/Stage13/FeedOwner.swift) recorded 16 changes in 1,440 half-second samples on the first day, with no callbacks after detaching.

### Playback measurements

The measurements in this table used a 36 GB Apple M3 Pro. The first two rows time scoring alone. The playback probes used two muted offscreen views on mains power.

| Experiment | Recorded result | Scope |
| --- | --- | --- |
| [Tea selection](Mac/Tools/TeaTraining/README.md#local-timing-sample) | Median 10.250 µs on first use and 2.041 µs warm | Five prepared guests. Excludes process launch, retrieval, saving and drawing. |
| [Lunch ranking](Mac/Village/Help.md#evidence-on-one-m3-pro) | Median 5.88 µs on first use and 0.167 µs on subsequent calls | Three options, 20 processes and 2,000 subsequent calls. |
| [Stage 10 repair](Mac/Tests/Economy.md#two-display-playback) | 424.7 MiB active, 101.3 MiB held. Synchronous pause took 67.3 ms. | 2.49 seconds of work and 5.33 seconds held. The carpenter resumed and fitted one pin. |
| [Stage 11 gift](Mac/Tests/Stories.md#playback-on-two-displays) | 309.6 MiB before pause, 98.6 MiB held. Synchronous pause took 70.6 ms. | The clock held for 68.26 seconds using 0.0064% of one core. Reopening confirmed one exchange. |
| [Stage 12 cargo](Mac/Tests/MorningPost.md#offscreen-playback) | Two runs peaked at 512.2 and 509.3 MiB through pause, ending at 110.6 and 110.3 MiB. | The two 21.33-second holds used 0.0330% and 0.0302% of one core respectively. Each delivery settled once after resume. |

Memory figures in the table are process footprints, excluding WindowServer and decoder services. Workloads and sample lengths differ. In a separate Stage 12 test, 100 two-panel starts and dismissals took 199.9 seconds. Resident memory after detaching rose from 123.2 MiB at cycle one to 145.7 MiB at cycle 100. This test measured RSS and leaves long-session stability open.

The [Stage 13 offscreen trial](Mac/Tests/Places.md#two-display-offscreen-trial) used muted 1728 × 1117 and 3440 × 1440 views on an Apple silicon Mac on mains power. The construction probe paused after two of three steps. Over 8.11 seconds both movies and the clock stayed still, using 0.0045 CPU seconds in the host with zero package idle wakeups attributed to it. One completion was saved after resume. Peak physical footprint was 328.3 MiB. A separate cargo probe peaked at 513.3 MiB and recorded one arrival after a 21.33-second hold. The two scenes used different artwork.

The [installed Stage 11 pair](Mac/Tests/Stories.md#installed-pair-on-30-december-2026) resumed on one two-screen Mac. The [Stage 12](Mac/Tests/MorningPost.md#still-to-observe) and [Stage 13](Mac/Tests/Places.md#hardware-follow-up) records list outstanding checks for installed playback, hot-corner re-entry, login-window behaviour, speaker balance and physical screen transitions. A third display, a changed primary display, battery and thermal trials, long energy measurements and baseline 8 GB M1 MacBook Air and Mac mini tests remain open.

## Rendering and sound

[![The workshop, mill and floating garden at sunrise](Motion/sky.jpg)](Motion/Skygarden.mp4)

Extract the repository and open [the Skygarden player](Motion/index.html). Press **Play** for a 45-second loop of turning gears, steam, swallows and koi leaping in the river. Listen for the splashes among the birdsong, quiet machinery and glass wind bells. [View the animation sources, sound layers and Git LFS guide](Motion/README.md).

The app and saver span up to three displays. The [post office and tram](Motion/West.mp4) are west of the market, and the [canal baths](Motion/East.mp4) are east. Both neighbours have their own animation. The market supplies the single sound mix. [Display layout and sound settings](MAC.md#arrange-the-street)

The [background guide](Backgrounds/Market/Masters.md) covers the four high-resolution paintings, how to open the architecture as separate layers and how to preview a resident behind a stair rail.

The native [motion planner](Mac/Scenes/MotionPlan.swift) looks ahead two seconds on participating streets. It schedules residents, equipment and gestures over the films. The [apprentice](Motion/residents/README.md), [cart](Motion/cart/README.md) and [work gestures](Motion/production/README.md) have independently editable drawings. [Seasonal art and sound](Motion/seasons/README.md) add petals, butterflies, leaves and snow. The night mix changes with the season. Winter keeps the water and fish without the insects.

The [postal scene](Mac/Scenes/Postal.md) follows the saved route for one 30-second village hour. The boat hoists the load, then crosses the visible streets between seconds 12 and 23. A display change affects the next dispatch. The village clock settles delivery independently of drawing. [Post office sounds](Motion/foley/README.md) mix the winch, steam and paper into the existing market audio using the player’s clock. The [muted audio test](Mac/Tests/MorningPost.md#art-journal-and-audio) observed 256 ms of decoded audio before pause, after resume and across a loop, with no callbacks during a two-second hold.

The [landmark renderer](Mac/Scenes/Places.md) selects each drawing from the saved progress, wear, age and season. The clock keeps village time. A robin visits the bench and ducks gather by the pier. The [work and visit drawings](Motion/places/README.md) cover 10,850 cells. [Native checks](Mac/Tests/Stage13/CraftChecks.swift) exercise 41 appointment combinations, including the seated pair and the lantern handover. [Sound checks](Mac/Tests/Stage13/SoundChecks.swift) cover 13 cues, stereo position and immediate silence.

## Playback and power

The village sits behind Finder and passes clicks through to the desktop. By default, playback begins after 60 idle seconds with Finder in front. **Animate While I Work** permits motion on visible desktops while you use other apps. The [power policy](Mac/Shared/PowerPolicy.swift) holds a still on battery, under memory or thermal pressure, in Low Power Mode or with Reduce Motion enabled. Playback and model decisions have separate eligibility checks.

The [product plan](PLANS/01-product.md) also proposes a dedicated Watch window.

## Visit the village

Download the repository, extract it and open [Stillwick.html](Stillwick.html) in a browser. Choose **Morning** or **Dusk**, then press **Listen**. The local preview pairs two paintings of the same street with two looping soundscapes. Use the top-right button to hide the controls. In that view, press **←** for morning or **→** for dusk. Click the painting or press **Esc** to return. It pauses when the page is hidden. No build, server, network connection or account is needed.

- [The Morning Post](ASSETS/Stillwick-Morning.mp3) — birdsong and running water.
- [The Last Delivery](ASSETS/Stillwick-Dusk.mp3) — a quieter stretch of water and evening air.

Both tracks run for 45 seconds. There are no voices or music. [Asset notes](ASSETS/README.md)

### The Morning Post

[![The Morning Post. A winged mail boat flies over the canal between a copper workshop and a treehouse tea shop.](ASSETS/market.png)](ASSETS/market.png)

A little red boat with dragonfly wings comes over the ridge. The smith pauses mid-stroke and the child in the blue scarf looks up. The baker goes on selling bread. The cat sleeps through the whole delivery.

Everyday magic belongs in the life of this street. Years from now, that same blue scarf might hang beside the forge while its owner teaches a new apprentice.

### The Last Delivery

The sky above the bridge is empty. Under the bakery lantern, there’s a letter with a red wax seal. The three little spirits above the awning have already fallen asleep.

[![The Last Delivery. The market winds down as the tea shop and workshop light up beside the canal.](ASSETS/market-dusk.png)](ASSETS/market-dusk.png)

## Run on macOS

Use an Apple silicon Mac with macOS 15 or later and Apple’s Command Line Tools. Review the source before opening these locally signed builds.

**Quit the companion and back up `~/Library/Application Support/Stillwick` before upgrading. Upgrade the app and saver together.**

Stage 13 uses a new scene channel and writes [save format 8](Mac/Village/VillageState.swift). A mixed pair can leave the saver on a silent painting. Formats 1 through 7 can upgrade. Existing families, funds, stories, correspondence and bookings carry over. Projects and live entries start empty. Saves from before Stage 12 start with an empty post office. Villages from before Stage 11 gain household accounts at the saved tick. Earlier builds cannot read the upgraded save. Restore the matching backup before reverting. See the [setup and upgrade notes](MAC.md#before-trying-a-new-build).

Double-click **Build-Stillwick.command**. Connect power and choose **Try Motion for 30 Seconds** from the leaf menu. Choose **Install Screen Saver…** or open **Build/Stillwick.saver** to install the system saver. Keep the companion running for saved progress. To watch a plan unfold, choose **Generations** from the date menu and follow the resident in **Village Journal… → Stories**.

Build and test from the repository root without opening the menu app. These commands leave the optional upgrade inputs unset so the tests use disposable villages.

```sh
bash Mac/build.sh
env -u STILLWICK_STAGE10_SNAPSHOT -u STILLWICK_STAGE11_SNAPSHOT -u STILLWICK_STAGE12_SNAPSHOT bash Mac/test.sh
```

### Review films and checks

The suite checks both bundles, resources, replays and a test saver host. See the [neighbourhood](Mac/Tests/Neighbourhood.md), [family calendar](Mac/Tests/Generations.md), [remaining hardware trials](Mac/Tests/Generations.md#scope) and [seasonal checks](Mac/Tests/Seasons.md). After building, use FFmpeg to render reviews with disposable villages.

| Command | Review |
| --- | --- |
| [`bash Mac/review-stage13.sh`](Mac/review-stage13.sh) | [Offline gallery](Mac/Tests/Places.md#watch-without-installing) with both Stage 13 films, the journal and saver layouts |
| [`bash Mac/review-places.sh`](Mac/review-places.sh) | Fourteen six-second close-ups of construction, gardening and visits with synchronised sound |
| [`bash Mac/review-neighbourhood.sh`](Mac/review-neighbourhood.sh) | All three streets and the first delivery |
| [`bash Mac/review-social.sh`](Mac/Tests/Memory.md) | Selected encounters and the tea table |
| [`bash Mac/review-economy.sh`](Mac/Tests/Economy.md) | The broken axle, repair and return to work |
| [`bash Mac/review-stories.sh`](Mac/review-stories.sh) | [Three linked gifts](Motion/stories/README.md), seasonal gatherings and visits |
| [`bash Mac/review-post.sh`](Mac/review-post.sh) | [Fourteen street activities](Motion/post/README.md) with synchronised effects |

After running the gallery script, open `Build/Stage13/Review.html` locally. **From plank to bench** runs for 84 seconds. Listen for the saw and follow the lantern between hands. **Among the landmarks** is a 32-second silent study of wildlife, seasonal changes and evening light.

On mains power, run `bash Mac/test-live.sh --places` to pause and resume a construction appointment in a separate AppKit host. Use `bash Mac/test-live.sh --stories` for a gift and `bash Mac/test-live.sh --post` for a cargo crossing. The [Stage 11](Mac/Tests/Stories.md#reproduce), [Stage 12](Mac/Tests/MorningPost.md#reproduce) and [Stage 13](Mac/Tests/Places.md) records describe optional upgrade replays from standalone SQLite backups. To reproduce the [destination weights](Mac/Village/Places.md#why-a-place-can-draw-someone-back), run `python3 -B Mac/Tools/PlaceTraining/train.py --check` with NumPy installed.

## Development and credits

The [Stage 11 branch](https://github.com/rob-linton/Stillwick-release/tree/stage-11/village-of-stories) preserves the household and social experiments. The [Stage 12 checkpoint](https://github.com/rob-linton/Stillwick-release/tree/stage-12-checkpoint) records the postal system before the [Stage 13 branch](https://github.com/rob-linton/Stillwick-release/tree/stage-13/a-village-that-remembers) introduced permanent places. The release history retains the original dates and merge order. Public author addresses and updated research links change the commit identifiers.

1. [The experience](PLANS/01-product.md)
2. [macOS integration and distribution](PLANS/02-macos.md)
3. [Idle time, power and natural pauses](PLANS/03-idle-and-energy.md)
4. [Trades, families and generations](PLANS/04-village-life.md)
5. [On-device decisions](PLANS/05-local-ai.md)
6. [Illustration, movement and sound](PLANS/06-art-and-sound.md)
7. [Implementation and release tests](PLANS/07-delivery.md)
8. [Research and design decisions](PLANS/08-research.md)

First-party code is by Rob Linton and covered by the [MIT licence](LICENSE). The [asset credits](CREDITS.md) record the origins of the generated illustrations, recordings, animation, masters and model material. No separate reuse rights are granted for these materials or the research documents. The local previews and native app use resources held in ordinary Git. Selected high-resolution production masters require Git LFS.

See the [security policy](SECURITY.md) for safe use and private reporting.
