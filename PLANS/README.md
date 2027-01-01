# Stillwick development plan

[Design guide](../DESIGN.md) · [Project overview](../README.md) · [Sound preview](../Stillwick.html) · [Research](08-research.md)

These plans record the original research questions and proposed tests. For what runs today, see the [Stage 23 engine](../Mac/Village/README.md), [inquiry and forecast tests](../Mac/Tests/Review.md), [compromise trials](../Mac/Tests/Deliberation.md), [council trials](../Mac/Tests/Governance.md), [project trials](../Mac/Tests/Organisation.md), [adaptation trials](../Mac/Tests/Adaptation.md), [initiatives and commitments](../Mac/Tests/Initiative.md), [controlled village comparisons](../Mac/Tests/Research.md), [resident decisions and inference timing](../Mac/Tests/Cognition.md), [language and GPU trials](../Mac/Tests/Thinking.md), [individual minds and outcomes](../Mac/Tests/Minds.md), [CPU and Metal comparison](../Mac/Tests/RankBenchmark.md), [local planning trials](../Mac/Tests/Foresight.md), [places and the live journal](../Mac/Tests/Places.md), [morning plans and the post](../Mac/Tests/MorningPost.md), [households and encounters](../Mac/Tests/Stories.md), [market and repairs](../Mac/Tests/Economy.md), [guest comparison](../Mac/Tests/Memory.md#replays-and-decisions), [family and calendar checks](../Mac/Tests/Generations.md) and [seasons, night playback and the journal](../Mac/Tests/Seasons.md). The [remaining hardware checks](../Mac/Tests/Seasons.md#inspect-the-result) include the 8 GB Air.

The first milestone is a small, **measurably quiet** village on an 8 GB M1 MacBook Air. Time limits, device profiles and model sizes below are proposed starting points. Record measurements against the actual hardware and macOS build before describing a configuration as supported.

| Read | Question it answers | Deliverable |
| --- | --- | --- |
| [01 · Product](01-product.md) | What should an observer notice over a few minutes, a day or a generation? | First scene and viewing scenarios |
| [02 · macOS](02-macos.md) | Can a real saver and a desktop window show one world? | Host, communication and signing experiment |
| [03 · Energy](03-idle-and-energy.md) | When can each component do work? | Decision table, budgets and regression traces |
| [04 · Village life](04-village-life.md) | How do jobs, friendships and family events survive interruptions? | Calendar, real stock and durable events |
| [05 · Local AI](05-local-ai.md) | Which choices improve when a resident remembers something? | Constrained decision, baseline comparison and Air trial |
| [06 · Art and sound](06-art-and-sound.md) | How does one drawing become a place? | Scene map, layered artwork, gesture exits and audio lifecycle |
| [07 · Delivery](07-delivery.md) | What do we build and how will we know it works? | Ordered backlog, test matrix and release gates |
| [08 · Research](08-research.md) | What have other teams already tried? | Primary sources, adaptations and open technical questions |

## Consistency across teams

- The **Village Agent** is the per-user owner of simulation time, durable writes, permission to run and sound. Each view needs its own current permission to draw.
- **Living** is the sole source of elapsed village time. A real night away from the laptop contributes zero simulated days. No catch-up job runs on wake.
- A visible desktop can **settle**. A dismissed saver must leave immediately. A silent static image is the fallback whenever visibility or authority is uncertain.
- The first district contains 8–12 residents. Increase towards 16–24 only when the baseline passes. Changes to timings belong in [03](03-idle-and-energy.md), calendar rules in [04](04-village-life.md), and model budgets in [05](05-local-ai.md).
- A reproducible failure in the installed saver, on the Air or with sound enabled blocks the corresponding support claim. Report each surface separately.
