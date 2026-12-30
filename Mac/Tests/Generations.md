# Stage 08 · Family and calendar checks

30 December 2026. Apple M3 Pro MacBook Pro, 36 GB, macOS 27.3.1 (26C91), external power. This branch starts at the [Stage 07 research snapshot](https://github.com/rob-linton/Stillwick-release/commit/2949173e78d7d89af8fa53da589d9f5e1c6d1958). The runs used isolated bundles, temporary ledgers and muted offscreen windows. The installed pair stayed on Stage 07.

## Follow one resident

Run `bash Mac/build.sh`, `bash Mac/test.sh` and, with FFmpeg available, `bash Mac/review-families.sh`. The last command uses the native compositor over the street films. It writes 960 × 540 close-ups to `Build/Stage08/Review`. The 69.7-second silent reel samples selected dates in a private village with seed 71. The 30 fps review camera preserves the speed of the action. Ordinary playback still uses the original apprentice timing and the shorter 24 fps drawings.

| Watch | Check |
| --- | --- |
| First lesson and school | Pip watches Otto, keeps a recognisable ribbon and grows taller. |
| Wedding | Both partners and the two witnesses have the hour free. The exchange takes place once, under the arch. |
| New child | A baby is carried. An older adopted child walks beside the guardian. |
| Bakery handover | The retiree receives flowers. The brass key passes from Otto to Pip. Pip returns for a full shift in his own work clothes. |
| Memorial | Living friends and family gather at a wreath. The death, its inheritance and the funeral have separate, linked records. |

[FamilyVisual](Stage08/FamilyVisual.swift) checks the scheduled poses, held cells, foreground masks and motion release. [The oven test](Stage08/FamilyVisualOven.swift) checks all seven replacement books and compares a working pose to its packed resting drawing. The [art checks](../../Motion/families/README.md) compare 2,400 family drawings and 573 bakery drawings with their editable sources. The two bundles contain 8,522 resting cells in 321,030,871 bytes. Only the pages in use and their short lookahead are needed for playback.

## Family records and the market

Two independent runs used seeds 1–100 and 200 years per seed. The [population-only trial](../Village/Generations/README.md) advances directly between significant dates. It checked care, family exclusions, staffing, inheritance and one effect per event. All 5,274 deaths had one funeral and one inheritance. In each village Pip learned from Otto and later succeeded him.

[CalendarTests](Stage08/CalendarTests.swift) runs the full street and market in Generations mode. It checks stock and reserved payments hourly and checks the cohort, unique milestones and care on every watched date. It compares every appointed gathering against the people already at work. Four people must be free for each wedding. The public scenes cover all event types except death and departure. A death leads to the memorial on the following date. A voluntary departure appears in the register. An unattended standing order can still move bread when a workshop owner is away. Neither resident acquires a personal memory of that delivery. A mixed-pace check on 100 seeds saw 230 such pickups with no false meeting memories.

The integrated run counted 99,668 watched dates including the endpoints, 1,591,886 street gatherings and 16–23 residents. The largest sampled snapshot was 16,507 bytes, below the 65,536-byte limit. All 2,186 unattended counter pickups checked during those runs preserved the order without recording a meeting. Deaths and departures appear only in the register at the time of the transition. No other event missed its street presentation.

Earlier runs found a witness always at work and two parents whose shifts had no common hour. Reserving time off before the order book opens fixed both cases.

[RegisterTests](Stage08/RegisterTests.swift) uses a separate process and a private SQLite ledger. Seed 6 reaches all twelve event types. For the first occurrence of each kind, the test exits once inside the SQLite commit hook and once immediately after commit. The next writer sees the complete earlier or later state respectively. It also checks a removed archive entry, clock gaps and switching calendar pace. One complete 200-year register contained 73 identities and 504 entries in a 147,456-byte SQLite file. File size varies with the seed. Historical rows grow with the village. The projection receives at most 32 recent records plus the events on the current date.

A private online backup from the Stage 07 writer opened with the same village ID, 64,352 admitted ticks and eight personal memories. A day later the migrated copy reopened at 107,552 ticks with the first lesson, 18 identities and a successful SQLite integrity check. The original backup checksum was unchanged. The calendar menu showed both pace choices, the 18 residents and the lesson without advancing time. [RegisterMigration](Stage08/RegisterMigration.swift) exercises a synthetic version 3 save and rejects a modified birth date.

## What the model changed

[VisitTests](Stage08/VisitTests.swift) advances seed 8 for 512 evenings. At each decision it copies the same history, compares the model with the normal rules and continues the model path including fallbacks. It calls the classifier directly, bypassing the live idle check. It also compares owner, decoded confirmation and restored snapshot. This is a behaviour comparison using the Stage 07 tea weights on a different task. It does not measure the accuracy of those preferences or the rate at which a real Mac admits them.

Of the 512 evenings, 504 gave a clear tea result. The second comparison chose a unique visit on 239 of those evenings. It changed 138 calls relative to the rules. The resulting visits included all four activities and 40 visits during grief. A tie, an incomplete set of five options, a stale response or an ineligible host leaves the ordinary schedule in place. The live worker reuses the same utility task, admission window and confirmation message for the two rankings. The saver receives labels only.

## Two-display playback

Use `bash Mac/test-live.sh --village`, `--social` and `--families` after building. The last two use private saves to reach a particular appointment. Skygarden measured 1,728 × 1,117 points and East measured 3,440 × 1,440. Both ran offscreen. The figures below describe the test process, excluding WindowServer and separate decoding services.

| Scene | Median active footprint | Peak footprint | CPU as % of one core | At rest |
| --- | ---: | ---: | ---: | ---: |
| [Stage 07 morning](Memory.md) | 271.3 MiB | 389.8 MiB | 5.22% | 94.4 MiB |
| Stage 08 morning | 296.1 MiB | 416.2 MiB | 6.01% | 95.7 MiB |
| Stage 08 tea | 394.5 MiB | 520.1 MiB | 5.35% | 109.4 MiB |
| Stage 08 wedding | 451.7 MiB | 484.3 MiB | 6.91% | 94.6 MiB |

The morning run lasted 70.3 seconds with 252 footprint samples after warmup. The tea check sampled 212 times and saw 21 different seated cells for each guest. Both players reused their queues. The wedding check saw moving cells for both partners and both witnesses on one street. Its pause held the village tick and both films, then resumed the same gathering. Each rest recorded 16 interrupt wakeups and zero package idle wakeups. The morning rest lasted 4.22 seconds and each evening or ceremony rest lasted 8.53 seconds. CPU and footprint vary with the scene and the host. These figures do not measure watts or battery life. They exceed the provisional single-screen 250 MiB Air target during motion.

In `bash Mac/test-live.sh --motion-pixels`, all 420 smith and 602 calico samples matched their full drawing sheets exactly. The largest per-channel difference in 171 apprentice comparisons was 3 out of 255. An intentionally hidden actor produced large differences for all three, testing that the comparison could detect missing artwork. The final signed app resources reproduced the same 2,091-frame review file byte for byte.

In the zero-volume audio-flow check, the market queue produced nonzero decoded samples for 256 ms before a pause, after resumption and after natural rollover to the next item. The tap received no callbacks during the two-second hold. This checks decoding and timing. It cannot establish audible levels.

## Scope

Calendar seasons change the date. The street still uses the existing painted films, daylight and soundtrack. The six new trades have individual working gestures. They have no additional stock chains yet. Other successors share occupational drawings and carry a family accent. The installed two-screen saver with sound, long energy traces, memory pressure, battery, 8 GB Air and Mac mini remain separate [release checks](../../PLANS/07-delivery.md).
