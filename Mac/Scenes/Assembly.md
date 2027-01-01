# Stage 21 · The council on the street

[Public records](../Village/Council.md) · [Stage 22 encounters](Encounters.md) · [Inspecting work](Gatherings.md) · [Companion journal](../App/Journal.md) · [Build guide](../../REBUILD.md)

A representative leaving office bows, brings the red ledger forward and waits while the new representative takes hold. At half past the incoming representative has the book. Look for the gold clasp and the teal ribbon as they turn to leave.

## Who is on the street

The [booking](../Village/AssemblySchedule.swift) draws on public events from the last watched day. A resident can carry a petition while a motion is open. An election, decision or closed vote can bring a neighbour to the board. A public argument or review can bring three or four people around the map. A ledger handover requires the two named people from the actual succession record. If one is busy the handover can wait. Other assemblies can include available listeners. Attendance confers no vote, office or public endorsement.

Allow up to one appointment before noon and one from noon onwards, at least four village hours apart. Use visible streets in rotation. Leave the half-hour contact before sunset. Preserve ceremonies, lessons, promised visits, building work and site inspections. A planned but unspent postal shift can yield at 08:00, 13:00 or 16:00. Its letter and scheduled flight continue under their own rules. The ordinary family and memory systems record the encounter.

The [call](../Village/AssemblyCall.swift) keeps the cast, opponents, topic, location and source tick for the whole hour. A change in the vote or display arrangement after departure cannot change a handover. The next appointment can use the new layout. Different displays share the appointment and a single simulation.

Stage 22 can reserve the same table and handover routes for a [debate, question, amendment or lesson](Encounters.md). An older appointment without the additional source record plays through in its original form. The counts below describe the Stage 21 run. Later versions can select different people, streets and meetings on the same seed.

## How the meeting moves

- [AssemblyWalk](AssemblyWalk.swift) uses whole strides along an existing masked entrance. The neighbours take staggered positions either side of the map. If the cart stops nearby, move the group clear of its parked wheels.
- [AssemblyGesture](AssemblyGesture.swift) lets attendees raise a hand in turn, pause over the paper or bow before changing office. Opposing votes can extend a response. The map reader and the outgoing representative turn before the other person arrives.
- [AssemblyPaper](AssemblyPaper.swift) draws the ledger and petitions. Nine policy seals and an election sprig also appear on the [map table](AssemblyTable.swift). The paper follows the existing [hand tracks](StoryParcel.swift). At tick 900 it passes to the other wrist or stays on the [noticeboard](AssemblyBoard.swift).
- [AssemblyVenue](AssemblyVenue.swift) shows the temporary board or conference table for one visit. The tea steam and scene fades use finite Core Animation tracks. The handoff uses the existing family alarm. Holding a scene removes its animations, and ending a call releases its illustrations. No second display link, sound stream or language worker is needed.

## Reproduce the review

With the Apple silicon toolchain and FFmpeg described in the [build guide](../../REBUILD.md), build the signed companion in a fresh checkout, then run the following at the repository root.

```sh
bash Mac/build.sh
bash Mac/Tests/Stage21/Assembly.sh "$PWD/Build/Stillwick.app"
```

Add `--stills` as the second argument to skip films. The [review](../Tests/Stage21/AssemblyReview.swift) uses the existing motion assets, the compiled scene code and a fresh seed 71 village in Generations. It advances 24 watched days with all three streets. The village rules make these decisions. No resident or vote is inserted for a shot. [Checks](../Tests/Stage21/AssemblyChecks.swift) also exercise mixed-age geometry, occupied pitches, parked carts, dissent gestures, all nine stamps, exact wrist contact, pause and resume, reloading a presentation one tick before transfer and cleanup.

The generated files stay in `Build/Stage21/Assembly`. For each of `petition`, `council`, `notice` and `handover`, compare the stills at offsets 720, 900 and 1010. Each silent film is a 16-second crop at 960 × 540 and 30 fps. These are offscreen reviews. They cannot measure sustained energy use or how readily a viewer identifies the issue under discussion.

## Review on 31 December 2026

On the M3 Pro trial the [24-day review](../Tests/Stage21/AssemblyReview.swift) observed three petitions, seven discussions, eight notices and five transfers. The four filmed examples were Louis and Flora walking with a petition in East, Taro, Hugo, Flora and Otto discussing closed sites in Skygarden, Ida and Noel at the young readers’ notice in West and Silas passing the ledger to Lina in Skygarden. The images used the previously packed character and street media with Stage 21 scene code. Each movie contained 480 frames. The examples illustrate a run of the village rules on one seed and do not measure effects of local inference.

At 2× density a 174 × 238 board and two 48 × 48 sheets of paper contain 736,320 bytes of RGBA pixels. A 152 × 125 table and two 16 × 30 steam illustrations contain 319,360 bytes. These are pixel counts for the additional drawings while in use. They exclude resident sheets, compositor storage, animation tracks and allocator overhead.
