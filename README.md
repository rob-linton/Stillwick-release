# Stillwick

**Rob Linton** [Source licence](LICENSE) · [Art and sound](CREDITS.md)

**Stillwick is an AI research project about real-time village life.** The tea keeper has one spare stool and five neighbours are free. Can you tell, just by watching who comes to tea, which encounters the tea keeper remembers?

The village runs on Apple silicon Macs. A day takes twelve minutes of active viewing. The first ten neighbours and their calico now share the streets with eight more residents. You can follow a sack of flour to the bakery, watch the apprentice carry rolls to the forge and come back later to see who sits together. The research question is whether a small on-device model can make a resident’s choices reflect their own experiences in ways a viewer can recognise.

*A village that wakes when your Mac rests.*

[Rebuild from a clean checkout](REBUILD.md) · [Build on your Mac](MAC.md) · [Design guide](DESIGN.md) · [Development plans](PLANS/README.md) · [Asset credits](CREDITS.md)

For a quick look, open the [Skygarden player](Motion/index.html) in a local checkout. The film shows the street and its soundscape. The [Mac app](MAC.md#first-build) adds the residents and keeps their memories. That’s where the tea keeper makes the choice.

## Can a memory change a plan?

On a compatible Mac, [Qwen3 running locally on the GPU](Mac/Language/README.md) can suggest who should receive a letter or an invitation and what the sender might do next. In **Village Journal → Mind → Plans**, a bookmark marks a resident with a recorded plan. Look for a choice the language model changed and see what follows. An appointment can still fall through.

## Can two people remember the same gift differently?

The giver thinks the other household may need help again. The recipient has learned whom to trust. In [Stage 15](Mac/Village/Cognition.md), open **Village Journal → Mind** and follow each side of the exchange. The local planner can draw on those memories when an opportunity comes up again. Across [five pairs of villages followed for 1,000 days each](Mac/Tests/Minds.md), residents with personal priorities repaid more favours, gave fewer gifts and used more emergency provisions.

## Can a village remember its people?

Two neighbours sit on a bench. Come back a generation later and the same bench may have a different keeper. In [Stage 13](Mac/Village/Places.md), villagers contribute to projects, build them in stages and keep them in repair. A familiar place can influence a morning walk.

In the leaf menu choose **Village Journal… → Live**. Scroll back to hold a page and choose **Follow latest** to catch up. Under **Places**, follow a project from its first contributors to the people who remember it. The [screen saver](Mac/Saver/Feed.md) can show an occasional line on the display with the welcome scroll. The desktop stays clear.

## Can a plan last until tomorrow?

In [The Morning Post](Mac/Village/MorningPost.md) a fisher can ask a carpenter for new tackle. Follow the bag up from the pier, then watch for a crate flying back. The family still has to afford it when they meet. Open **Village Journal… → Stories** to follow the plan. **Ambitions** shows what happened to it and **Post Office** connects the two journeys. The [review](Motion/post/README.md) shows the small exchanges up close.

## Can kindness spread through a village?

Follow the red parcel that Jules takes to Flora. On another street, Flora brings Jules a portion from home. Later Jules visits Theo. In [Stage 11](Mac/Village/Stories.md), a meeting can change two households’ pantries and leave a memory that shapes another visit. Open **Village Journal… → Chronicle → Favours** to follow the gifts. **Families** shows who shares a home and **Field Notes** identifies the source of a choice. The [three-visit review](Motion/stories/README.md) takes about 21 seconds.

## What happens when the cart breaks down?

[Stage 10](Mac/Village/Trade.md) follows grain from the grower to the mill and on to the bakery. A broken pin can leave the fruit seller waiting while the smith and carpenter work. During a shortage, [the baker’s memories](Mac/Village/Help.md) can influence who receives a spare loaf. Open **Village Journal… → Market** to follow an individual repair. **Field Notes** records how the baker chose. The [checks and review film](Mac/Tests/Economy.md) use a private test village.

## What does the village remember in winter?

[Stage 09](Mac/Village/Seasons.md) follows the same family calendar across every display. Look for petals in spring, butterflies and fireflies in summer, a second picking in autumn and a quieter riverbank in the snow. The baker may still remember a lesson from an earlier market day and bring bread to the pupil’s cottage. Open **Village Journal…** from the leaf menu to follow a family, compare recent harvests or read the tea keeper’s surviving memories. The [local checks](Mac/Tests/Seasons.md) compare the winter gift with and without one memory.

In the [paired replay](Mac/Village/Seasons.md#checks), the cottage had three portions when the baker remembered yesterday’s lesson and two when that one memory was removed. Every purse agreed. This was one winter evening with a fixed seed. The baker’s gift follows an authored rule. The tea keeper’s guest choice below is the separate on-device model experiment.

## Who will run the bakery?

In [Stage 08](Mac/Village/Generations/README.md), Pip learns from Otto, grows up and can take over the bakery. Follow the ribbon from the oven lesson to the handover. The leaf menu lists residents and families. **Village Life** follows one day at a time. **Generations** advances to the next season or an earlier milestone at midnight. Both calendars stop when the village rests. [Simulation and playback checks](Mac/Tests/Generations.md)

## Who comes to tea?

The [Stage 06 village](Mac/Village/README.md) provides the rules-based baseline. The simulation decides who is free, where people can meet and what goods can change hands. The [on-device AI research plan](PLANS/05-local-ai.md) asks where a learned choice adds something a viewer can see.

A separate Stage 07 experiment tested one decision. Given five available guests, a small neural network scored each guest using the tea keeper’s memories, relationships and personality. The usual rules settled ties and handled missed decisions. The model ran locally on the CPU.

| Usual rules · the post carrier | On-device model · the baker |
| --- | --- |
| [![The tea keeper sits opposite the post carrier in a red uniform](ASSETS/research/rules.jpg)](ASSETS/research/rules.jpg) | [![At the same table the tea keeper sits opposite the baker in a white hat](ASSETS/research/tea.jpg)](ASSETS/research/tea.jpg) |

*The same village at the same tick, with a different guest. The Stage 07 review called the model directly to reproduce the evening. It bypassed the normal desktop idle check.*

In a [comparison of 32 villages over 14 evenings](#research-notes), the model and the usual rules chose different guests in **238 of 448 decisions**. They saw the same history at each decision. The model tied 62 times and the rules chose the guest. The experiment assumed the model could run every evening. Only the village using the model with its fallback continued to the next day.

The [local model](Mac/Tools/TeaTraining/README.md) learned from 16,384 pairs of fictional guests. The training examples gave weight to returning a kindness, helping a neighbour in difficulty and remembering a lesson. The [replay notes](Mac/Tests/Memory.md#replays-and-decisions) explain how the comparison was made.

A different guest is easy to count. Whether viewers can tell why the tea keeper chose that person, or prefer the result to a richer set of rules, remains an open question.

## Run on macOS

On an Apple silicon Mac running macOS 15 or later, double-click **Build-Stillwick.command**. Choose **Try Motion for 30 Seconds** from the leaf menu while connected to power. Open **Build/Stillwick.saver** to install the separate screen saver. [Setup, local development and checks](MAC.md)

## How the two Mac hosts share a village

The desktop and screen saver run in separate processes. When the companion app is open, it owns the saved village and clock. A [display session](Mac/Playback/VillageSession.swift) groups changes to visible streets, the [publisher](Mac/Transport/ScenePublisher.swift) offers a short-lived scene and the [reader](Mac/Transport/SceneReader.swift) waits for acknowledgement before starting playback. This keeps the same delivery in progress when another screen joins.

See the [panel batching regression](Mac/Tests/Playback.md#panel-batching-regression--30-december-2026) for the window ordering checks and the [neighbourhood test record](Mac/Tests/Neighbourhood.md) for the limits of the current hardware measurements.

## The first delivery

Look for the red scarf on the market towpath. The apprentice carries four rolls from the bakery to the forge. The smith finishes a stroke, greets her and takes the tray from the stool. A calico watches from the wall. On a larger street, look for both walkers near the canal baths and the post office. [How the village works](Mac/Village/README.md) · [Edit the apprentice](Motion/residents/README.md)

## Skygarden at work

[![The workshop, mill and floating garden at sunrise](Motion/sky.jpg)](Motion/Skygarden.mp4)

Extract the repository and open [the Skygarden player](Motion/index.html). Press **Play** for a 45-second loop of turning gears, steam, swallows and koi leaping in the river. Listen for the splashes among the birdsong, quiet machinery and glass wind bells. [View the animation sources, sound layers and Git LFS guide](Motion/README.md).

The native app and saver extend the street across up to three displays. The [post office and tram](Motion/West.mp4) are west of the market, and the [canal baths](Motion/East.mp4) are east. Both neighbours have their own animation. The market supplies the single sound mix. [Display layout and sound settings](MAC.md#arrange-the-street)

The [background guide](Backgrounds/Market/Masters.md) covers the four high-resolution paintings, how to open the architecture as separate layers and how to preview a resident behind a stair rail.

[![The Morning Post. A winged mail boat flies over the canal between a copper workshop and a treehouse tea shop.](ASSETS/market.png)](ASSETS/market.png)

## The Morning Post

A little red boat with dragonfly wings comes over the ridge. The smith pauses mid-stroke and the child in the blue scarf looks up. The baker goes on selling bread. The cat sleeps through the whole delivery.

Everyday magic belongs in the life of this street. Years from now, that same blue scarf might hang beside the forge while its owner teaches a new apprentice.

### Original design intent

Stillwick is a project to bring a hand-painted Japanese hillside town to life on Apple silicon Macs. In the planned simulation, people will open their shops, meet, marry, grow old and look after one another. When you return to work, the porter will set down his basket and the smith will lean against the door. The picture will hold until the Mac is quiet again.

There are no quests, scores, chores or conversations to manage. You can simply watch.

## Visit the village

Download the repository, extract it and open [Stillwick.html](Stillwick.html) in a browser. Choose **Morning** or **Dusk**, then press **Listen**. The local preview pairs two paintings of the same street with two looping soundscapes. Use the top-right button to hide the controls. In that view, press **←** for morning or **→** for dusk. Click the painting or press **Esc** to return. It pauses when the page is hidden. No build, server, network connection or account is needed.

- [The Morning Post](ASSETS/Stillwick-Morning.mp3) — birdsong and running water.
- [The Last Delivery](ASSETS/Stillwick-Dusk.mp3) — a quieter stretch of water and evening air.

Both tracks run for 45 seconds. There are no voices or music. [Asset notes](ASSETS/README.md)

## The Last Delivery

The sky above the bridge is empty. Under the bakery lantern, there’s a letter with a red wax seal. The three little spirits above the awning have already fallen asleep.

[![The Last Delivery. The market winds down as the tea shop and workshop light up beside the canal.](ASSETS/market-dusk.png)](ASSETS/market-dusk.png)

## Where the project stands

**Stage 23** lets a resident [question a result](Mac/Village/Inquiries.md), consult the archive and ask for an independent assessment. The [Research journal](Mac/App/Research.md) follows personal predictions, [policy forecasts](Mac/Village/Research.md), votes and subsequent observations. [Reproduce the experiments](Mac/Tests/Review.md) with disposable villages.

**Stage 22** gives residents [individual civic priorities](Mac/Village/Beliefs.md). They can [negotiate amendments](Mac/Village/Compromise.md), seek evidence and pass on lessons. Watch [four new encounters](Mac/Scenes/Encounters.md) and follow changes in **Village Journal → Community → Civic views**. Compare forecasts with observed results under **Policies**. See the [local trial and rebuild instructions](Mac/Tests/Deliberation.md).

**Stage 21** lets residents [elect representatives and try rules for public work](Mac/Village/Council.md). Follow the discussion, the policy forecast and the eventual result in **Village Journal → Community**. The [trial record](Mac/Tests/Governance.md) separates on-device Qwen decisions from controlled comparisons.

**Stage 20** lets neighbours [organise public work](Mac/Village/Collective.md). Follow the proposed site, competing bids for the cart, dissent, offers of money or skilled work, a request for time and the completed job in **Village Journal → Places → Proposals**. See the [local inference and project checks](Mac/Tests/Organisation.md).

**Stage 19** lets residents [renegotiate a disrupted plan](Mac/Village/Negotiation.md), find another supplier, ask for payment or make amends. Follow one arrangement in **Village Journal → Society → Decisions**. See how [learning](Mac/Village/Learning.md) affects later choices, [reproduce the experiments](Mac/Tests/Adaptation.md) or [preview the new gestures](Mac/Scenes/Cooperation.md).

**Stage 18** lets residents [make their own arrangements](Mac/Village/Society.md). Follow both sides in **Village Journal → Society**, see who actually turned up and trace the source of a report. See [the local model and animation checks](Mac/Tests/Initiative.md) and [what changed across three controlled villages](Mac/Tests/Research.md).

**Stage 17** gives residents [separate views of shared encounters](Mac/Village/Reflection.md). A friend can remember a favour differently, reply to a suggestion and reconsider what matters overnight. See [the on-device tests](Mac/Tests/Cognition.md), the [live meter](Mac/Saver/Feed.md) and **Village Journal → Mind → Reflections**.

**Stage 16** adds [local language inference](Mac/Language/README.md), [follow-up intentions](Mac/Village/Thought.md) and [GPU comparisons](Mac/Village/MetalStrategy.md). The [hardware trials](Mac/Tests/Thinking.md) separate changed decisions from agreement and include a two-process replay. The optional weights are a separate download.

**Stage 15** adds [private memories and expectations](Mac/Village/Cognition.md), [four-season choices](Mac/Village/Strategy.md) and an [overnight prediction](Mac/Village/Outlook.md). See the [tests and limitations](Mac/Tests/Minds.md).

**Stage 14** lets [local AI compare possible futures](Mac/Village/Foresight.md) on external power. A resident can change a plan after the model simulates several days of village life. The meter shows the number of futures compared and how long it took. See the [paired replays](Mac/Tests/Foresight.md).

**Stage 13** adds [eight permanent projects](Mac/Scenes/Places.md), [construction and visits](Motion/places/README.md), an on-device comparison of morning destinations and the [live journal](Mac/App/Journal.md). See the [replay and review instructions](Mac/Tests/Places.md).

**Stage 12** adds [eight kinds of plans](Mac/Village/MorningPost.md), a [mail and cargo service](Mac/Scenes/Postal.md) and [fourteen street activities](Motion/post/README.md). A local model can compare available plans. The [checks](Mac/Tests/MorningPost.md) distinguish simulated, offscreen and installed behaviour.

**Stage 11** connects [households](Mac/Village/Households.md) to the family calendar, adds [social encounters and seasonal gatherings](Motion/stories/README.md) and lets you [follow a favour](Mac/App/Journal.md) in the companion. The [checks](Mac/Tests/Stories.md) include a transfer interrupted between two displays.

**Stage 10** connects [the village trades](Mac/Village/Trade.md). The companion adds a repair history and records [the baker’s midday choice](Mac/Village/Help.md). The two hosts share one clock and the same decisions. Run `bash Mac/review-economy.sh` after building to follow [the first repair](Mac/Tests/Economy.md).

**Stage 09** brings [four seasons](Mac/Village/Seasons.md) to all three streets. The [Village Journal](Mac/App/Journal.md) records family milestones, four seasons of trade and the memories still available to the tea keeper. The [art and sound notes](Motion/seasons/README.md) explain how the leaves turn and the night mix changes. The [local verification record](Mac/Tests/Seasons.md) covers replays, the journal and a two-display hot-corner restart. Long installed sessions and energy use on the baseline Air remain open.

**Stage 08** adds a [family register and calendar](Mac/Village/Generations/README.md). A resident can change households, learn a trade and succeed a retiring baker. At this stage, seasons advanced the calendar while the painted streets kept the same light. The [test record](Mac/Tests/Generations.md#scope) lists the remaining hardware and energy checks.

**Stage 07** gives each neighbour [a memory of their own](Mac/Village/Memory.md). Follow the elder and child along the river, stop at the oven for a lesson and watch the tea keeper sit with a guest. A small on-device model can choose who visits. The menu lets you switch back to the usual rules. Run `bash Mac/review-social.sh` after building to see a minute of [selected encounters](Mac/Tests/Memory.md) with sound.

**Stage 06** brings the [neighbourhood](Mac/Village/README.md) to ten people and the calico. Watch the merchant bring flour, a letter reach the fruit seller and the tea shop light up at dusk. The saved clock runs through a village day in twelve minutes of active viewing. Build both native components together and [review the animation](Mac/review-neighbourhood.sh) offline. See the [local test results](Mac/Tests/Neighbourhood.md) for the scope of the measurements.

**Stage 05** adds a shared village clock, visible street assignments, persistent bread deliveries, a working smith and a calico. The menu app keeps the save. The full saver also has an independent, unsaved mode. The [playback record](Mac/Tests/Playback.md) includes a two-screen resume through Apple’s installed saver host on an M3 Pro. At Stage 05, baseline energy trials and local AI were separate milestones.

### Original design goals

| Planned experience | How it works |
| --- | --- |
| System screensaver | A macOS-hosted view presents the village. It disappears immediately on dismissal. |
| Optional desktop | Click through to Finder. Choose idle playback or **Animate While I Work** for immediate motion on visible desktops. Both modes hold a still on battery. |
| Watch | A normal window lets you deliberately spend time in the square. |
| One village | One local clock, one save and one sound mix across displays. Time pauses when nobody can see it. |
| Local AI | Ordinary routines use schedules and needs. A small on-device model can choose between plausible actions using shared history. |
| MacBook Air first | Qualify a fanless 8 GB M1 Air before adding detail on larger MacBooks or a Mac mini. |

## Development

Start with the [plan and research guide](PLANS/README.md). The original brief below still provides a useful check on playback.

> The first experiment uses two streets, one moving figure and a real installed saver. Show that the same person can hand off between views and that every expensive operation stops when the user returns.

1. [The experience](PLANS/01-product.md)
2. [macOS integration and distribution](PLANS/02-macos.md)
3. [Idle time, power and natural pauses](PLANS/03-idle-and-energy.md)
4. [Trades, families and generations](PLANS/04-village-life.md)
5. [On-device decisions](PLANS/05-local-ai.md)
6. [Illustration, movement and sound](PLANS/06-art-and-sound.md)
7. [Implementation and release tests](PLANS/07-delivery.md)
8. [Research and design decisions](PLANS/08-research.md)

## Research notes

The [winter comparison](Mac/Tests/Seasons.md#reproduce) used seed 1 on the tenth watched date in Generations. It tests the effect of one remembered lesson on the baker’s decision. It does not measure how often neighbours help each other.

The invitation results come from the local Stage 07 *Memory and playback checks*, recorded on 30 December 2026 on an Apple M3 Pro. The experiment used the `GuestComparison` test at revision `ea62410`. The [Stage 06 measurements](Mac/Tests/Neighbourhood.md) cover the earlier village. The [research guide](PLANS/08-research.md) records the design sources and open questions.
