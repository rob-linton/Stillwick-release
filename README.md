# Stillwick

*A village that wakes when your Mac rests.*

[![A Japanese hillside market in summer, a bakery to the left, a treehouse tea shop above the canal and a child watching the smith.](ASSETS/market.png)](ASSETS/market.png)

A baker crosses the square with the first tray of bread. A child watches the smith at work. Years later, the same blue scarf is hanging beside the forge, and someone else is teaching an apprentice.

Stillwick is a living illustration for Apple silicon Macs, set in a Japanese hillside town painted in the tradition of hand-drawn animation. Leave it alone and people open their shops, meet, marry, grow old and look after one another. Come back to work and the porter sets down his basket. The smith leans against the door. The picture holds until the Mac is quiet again.

There are no quests, scores, chores or conversations to manage. You can simply watch.

## Listen now

Download the repository, extract it and open [Stillwick.html](Stillwick.html) in a browser. Choose **Morning** or **Dusk**, then press **Listen**. The local preview pairs two paintings of the same street with two looping soundscapes. Use the expand button to see the entire painting. Click it or press Escape to return to the controls. It pauses when the page is hidden. No build, server, network connection or account is needed.

- [Morning · Above the bakery](ASSETS/Stillwick-Morning.mp3) — birdsong and running water.
- [Dusk · Beneath the bridge](ASSETS/Stillwick-Dusk.mp3) — a quieter stretch of water and evening air.

Both tracks run for 45 seconds. There are no voices or music. [Asset notes](ASSETS/README.md)

[![Evening in Stillwick, with light from the houses reflected in the canal.](ASSETS/market-dusk.png)](ASSETS/market-dusk.png)

## Where the project stands

**Available now** — the illustrated sound preview, design research, engineering plan and acceptance tests. The native macOS app, live screensaver, desktop integration and local model are planned work. No hardware results have been claimed.

| Planned experience | How it works |
| --- | --- |
| System screensaver | A macOS-hosted view presents the village. It disappears immediately on dismissal. |
| Optional desktop | A click-through window behind desktop icons lets people finish small gestures, then holds a still. |
| Watch | A normal window lets you deliberately spend time in the square. |
| One village | One local clock, one save and one sound mix across displays. Time pauses when nobody can see it. |
| Local AI | Ordinary routines use schedules and needs. A small on-device model can choose between plausible actions using shared history. |
| MacBook Air first | Qualify a fanless 8 GB M1 Air before adding detail on larger MacBooks or a Mac mini. |

## Development

Start with the [plan and research guide](PLANS/README.md). The first experiment uses two streets, one moving figure and a real installed saver. Show that the same person can hand off between views and that every expensive operation stops when the user returns.

1. [The experience](PLANS/01-product.md)
2. [macOS integration and distribution](PLANS/02-macos.md)
3. [Idle time, power and natural pauses](PLANS/03-idle-and-energy.md)
4. [Trades, families and generations](PLANS/04-village-life.md)
5. [On-device decisions](PLANS/05-local-ai.md)
6. [Illustration, movement and sound](PLANS/06-art-and-sound.md)
7. [Implementation and release tests](PLANS/07-delivery.md)
8. [Research and design decisions](PLANS/08-research.md)
