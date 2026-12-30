# Stillwick

*A village that wakes when your Mac rests.*

**Rob Linton** · [Build on your Mac](MAC.md) · [Design guide](DESIGN.md) · [Development plans](PLANS/README.md) · [Source licence](LICENSE) · [Art and sound](CREDITS.md)

## Introduction

**Stillwick is an AI research project about real-time village life.** The tea keeper has one spare stool and five neighbours are free. Can you tell, just by watching who comes to tea, which encounters the tea keeper remembers?

A village day takes twelve minutes of active viewing. Follow a sack of flour to the bakery, watch the apprentice carry rolls to the forge and return to see who sits together. There are no quests, scores or chores.

The [research question](DESIGN/village.md) is whether viewers can recognise a resident’s experiences in the choices a small on-device model makes for them. The engineering goal is to make those choices persist across days and displays while giving the Mac priority when its owner returns to work.

## Design summary

The companion app owns one clock and one saved village. The simulation determines who is free, what each resident knows and which goods can change hands. Two small models can rank the available choices at lunch and tea. The same village rules settle the exchange whichever neighbour is chosen.

The Mac app and screen saver draw these events over three painted streets. A [local film](Motion/index.html) shows the street and its soundscape. The [native application](MAC.md#first-build) adds the residents, their decisions and the journal that lets you follow an event back to its cause.

## Index

1. [Architecture and ownership](#architecture-and-ownership)
2. [The village simulation](#the-village-simulation)
3. [Memory and on-device decisions](#memory-and-on-device-decisions)
4. [Research notes](#research-notes)
5. [Rendering and sound](#rendering-and-sound)
6. [Playback and power](#playback-and-power)
7. [Visit the village](#visit-the-village)
8. [Run on macOS](#run-on-macos)
9. [Development and credits](#development-and-credits)

## Architecture and ownership

The [development plans](PLANS/README.md) set an early test for the system.

> The first experiment uses two streets, one moving figure and a real installed saver. Show that the same person can hand off between views and that every expensive operation stops when the user returns.

```mermaid
flowchart TB
    views["Visible streets and playback policy"] --> owner["Companion app and village clock"]
    owner --> sim["Calendar, residents and market"]
    sim -->|Eligible choices| worker["Local CPU worker"]
    worker -->|Proposal| sim
    sim -->|Validated changes| save["SQLite state and receipts"]
    save --> journal["Village Journal"]
    sim -->|Timed scene| desktop["Desktop views"]
    sim -->|Read-only scene| saver["Screen saver"]
    art["Street films, drawings and sound"] --> desktop
    art --> saver
```

The [companion](Mac/Playback/VillageRuntime.swift) coordinates the active streets. A [single writer](Mac/Transport/VillageStore.swift) saves the snapshot and delivery events in one SQLite transaction. After the smith collects a tray, a restart must preserve both the stock change and the receipt.

When the saver takes over, the desktop pauses its movies and sound. The [scene publisher](Mac/Transport/ScenePublisher.swift) supplies a read-only view to the saver. Numbered acknowledgements let the two processes agree on progress. If confirmation stops, shared playback settles on a silent painting. With the app closed, a separate full-screen saver process can play an independent, unsaved village. The [playback record](Mac/Tests/Playback.md) covers this handover and its limits.

## The village simulation

### Work and trade

The [Stage 06 neighbourhood](Mac/Village/README.md) began with ten people and a calico. Eight more residents joined as families grew. Look for the red scarf on the market towpath. The apprentice carries four rolls from the bakery to the forge. The smith finishes a stroke, greets her and takes the tray from the stool. A calico watches from the wall.

[Stage 10](Mac/Village/Trade.md) connects the grower, miller and baker through a shared cart. When an axle pin breaks, grain stays in the field. The fruit seller waits. The smith uses an iron blank to make a pin and the carpenter fits it. Only then can the cart deliver the grain to the mill. The [trade book](Mac/Village/TradeBook.swift) records the repair and the delay.

Open **Village Journal… → Market** to follow a single repair. **Field Notes** shows the baker’s latest choice and which memories were available. A separate replay tests their effect.

### Families and seasons

In [Stage 08](Mac/Village/Generations/README.md), Pip learns from Otto, grows up and can take over the bakery. Follow the ribbon from the oven lesson to the handover. The family register keeps identities and relationships across changes of occupation.

**Village Life** follows one day at a time. In **Generations**, midnight advances to the next season or an earlier milestone. Both calendars stop when the village rests. [Stage 09](Mac/Village/Seasons.md) gives the three streets one seasonal calendar. Look for a second picking in autumn and a quieter riverbank in winter. The [Village Journal](Mac/App/Journal.md) brings together family milestones and four seasons of trade.

## Memory and on-device decisions

The [memory system](Mac/Village/Memory.md) records witnessed events. The giver and receiver can remember different things about the same loaf. [Recollections](Mac/Village/Recollections.swift) keeps up to six accounts per person. Age and significance determine what fades. A separate relationship record lets the effect of repeated meetings last beyond an individual memory.

### Two decisions on one worker

| Decision | Available choices | Learned preference |
| --- | --- | --- |
| [Lunch at the bakery](Mac/Village/Help.md) | Stay at the counter or take a loaf to the merchant, post carrier or fruit seller. | A logistic model with nine coefficients weighs supplies, delays, friendship and remembered exchanges. |
| [A guest for tea](Mac/Tools/TeaTraining/README.md) | Choose among five neighbours for the evening invitation. | A neural network with 14 inputs and 12 hidden units scores each guest using the host’s observations, relationships and personality. |

Each model was trained separately on 16,384 synthetic pairs using authored preferences. Swift includes the fitted weights. Scoring runs locally on the CPU without a model download, Python or a network connection.

At 11:30 the [lunch planner](Mac/Village/HelpPlan.swift) checks the shelf and household pantries. If exactly one eligible household has an empty pantry, the rules send the loaf there. Otherwise the model can rank eligible choices. The village rechecks the proposal. For a visit, the bakery reserves one loaf at noon and hands it over at 12:30.

The same [worker](Mac/Playback/TeaWorker.swift) gets a separate opportunity before tea at 19:00. Only the companion can request a decision. It checks motion permission, temperature, system load and at least 120 seconds of inactivity. A tie, missed deadline, cancellation or disabled AI leaves the ordinary schedule in charge. The menu’s **On-Device AI for Visits and Mutual Aid** switch controls future choices.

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

### Replay and measurement

The [paired replay](Mac/Tests/Economy.md) covered twelve villages and 4,320 watched days. One simulation called the rankers directly. A second received only decision codes. Both agreed on 900 lunch choices, 4,274 tea invitations and 43,200 meals. A [two-process check](Mac/Tests/Stage10/HelpRelay.swift) separately exercised dismissal, reopening and duplicate saves.

These local measurements used a 36 GB Apple M3 Pro.

| Experiment | Recorded result | Scope |
| --- | --- | --- |
| [Tea selection](Mac/Tools/TeaTraining/README.md#local-timing-sample) | Median 10.250 µs on first use and 2.041 µs warm | Five prepared guests. Excludes process launch, retrieval, saving and drawing. |
| [Lunch ranking](Mac/Village/Help.md#evidence-on-one-m3-pro) | Median 5.88 µs on first use and 0.167 µs on subsequent calls | Three options, 20 processes and 2,000 subsequent calls. Scoring alone. |
| [Repair during playback](Mac/Tests/Economy.md#two-display-playback) | 424.7 MiB active, 101.3 MiB held. Synchronous pause took 67.3 ms. | Two muted offscreen views. The carpenter resumed and fitted one pin. |

The playback probe observed 2.49 seconds of work and 5.33 seconds held. It excluded WindowServer and decoder services. Long installed sessions, energy use, physical battery and thermal trials and the baseline 8 GB M1 MacBook Air and Mac mini checks remain open.

## Rendering and sound

[![The workshop, mill and floating garden at sunrise](Motion/sky.jpg)](Motion/Skygarden.mp4)

Extract the repository and open [the Skygarden player](Motion/index.html). Press **Play** for a 45-second loop of turning gears, steam, swallows and koi leaping in the river. Listen for the splashes among the birdsong, quiet machinery and glass wind bells. [View the animation sources, sound layers and Git LFS guide](Motion/README.md).

The app and saver span up to three displays. The [post office and tram](Motion/West.mp4) are west of the market, and the [canal baths](Motion/East.mp4) are east. Both neighbours have their own animation. The market supplies the single sound mix. [Display layout and sound settings](MAC.md#arrange-the-street)

The [background guide](Backgrounds/Market/Masters.md) covers the four high-resolution paintings, how to open the architecture as separate layers and how to preview a resident behind a stair rail.

The native [motion planner](Mac/Scenes/MotionPlan.swift) looks ahead two seconds on participating streets. It schedules residents, equipment and gestures over the films. The [apprentice](Motion/residents/README.md), [cart](Motion/cart/README.md) and [work gestures](Motion/production/README.md) have independently editable drawings. [Seasonal art and sound](Motion/seasons/README.md) add petals, butterflies, leaves and snow. The night mix changes with the season. Winter keeps the water and fish without the insects.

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

Use an Apple silicon Mac with macOS 15 or later and Apple’s Command Line Tools. Review the source before opening these locally signed builds. **Upgrade the app and saver together.** Quit the app and back up an existing village before launching Stage 10. Earlier builds cannot read the upgraded save. See the [setup and upgrade notes](MAC.md).

Double-click **Build-Stillwick.command**. Connect power and choose **Try Motion for 30 Seconds** from the leaf menu. Open **Build/Stillwick.saver** to install the separate system saver. Keep the companion running for saved progress.

Build and test from the repository root without opening the menu app.

```sh
bash Mac/build.sh
bash Mac/test.sh
```

The suite checks both bundles, resources, replays and a test saver host. See the [neighbourhood](Mac/Tests/Neighbourhood.md), [family calendar](Mac/Tests/Generations.md), [remaining hardware trials](Mac/Tests/Generations.md#scope) and [seasonal checks](Mac/Tests/Seasons.md). After building, use FFmpeg to render reviews with disposable villages.

| Command | Review |
| --- | --- |
| [`bash Mac/review-neighbourhood.sh`](Mac/review-neighbourhood.sh) | All three streets and the first delivery |
| [`bash Mac/review-social.sh`](Mac/Tests/Memory.md) | Selected encounters and the tea table |
| [`bash Mac/review-economy.sh`](Mac/Tests/Economy.md) | The broken axle, repair and return to work |

## Development and credits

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
