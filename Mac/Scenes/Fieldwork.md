# Stage 23 · Following a public inquiry

[Council meetings](Assembly.md) · [Negotiations](Encounters.md) · [Public inquiries](../Village/Inquiries.md) · [Inquiry records](../Village/InquiryLedger.swift) · [Build guide](../../REBUILD.md)

Look for the same seal on a hearing bell, a report and a teaching scroll. It identifies the rule under consideration. The street shows how people handle a question. The journal gives the names, evidence, decision and consequences for this particular case.

| Public event | What to watch for |
| --- | --- |
| Opening | A councillor and the reporter take turns under a [swinging bell](FieldBell.swift). The investigator can join them. |
| Inspection | A [surveyor’s transit](FieldTransit.swift) tilts around its brass bearing. This is the sign for a field check, including a check of household accounts. When a site or project has a recorded street, the group meets there. |
| Archive search | A leaf turns on the binding of an [illustrated register](FieldAtlas.swift), revealing a woodcut. A search may find no previous review. |
| Independent assessment | A [brass magnifier](FieldReports.swift) moves between two reports. An assessor outside the inquiry considers the rule’s effect or cost and can revisit their own earlier objection. |
| Finding | On the [teaching frame](FieldChart.swift), the orange bar on the left shows the original count, the green one on the right the later count. Each covers two complete dates. The taller reading sets the scale for this pair. An empty position means zero. Smaller counts are preferable. |
| Revised agenda | A neighbour pins a [ribboned revision](FieldPaper.swift) over the old notice. The proposed remedy still needs a vote. |
| Lesson | The teacher unrolls a woodcut of the transit and the policy seal. The pupil takes it away. |

## From a record to the street

[AssemblyFieldwork](../Village/AssemblyFieldwork.swift) binds the demonstration to its inquiry number, event tick, subject, policy, named residents and, for a finding, the two counts. These values are checked on restoration. A new measurement cannot redraw a chart already on the table. The ordinary vote scheduler skips inquiry requests and decisions.

The [scheduler](../Village/AssemblySchedule.swift) can book a public meeting on each side of lunch, at least four village hours apart. A handover of office takes priority. Only a record from the last watched day can prompt a demonstration. Both named participants must be mobile and free, and the street must be visible. A table also needs at least one listener. Work, ceremonies, appointments and sunset can leave a record without a street scene. Watching or missing it has no effect on the inquiry.

The [gestures](FieldGestures.swift) and [instruments](FieldInstruments.swift) use the current village clock. The first hand reaches one side of the table and the second reaches the other. The [parcel](StoryParcel.swift) changes hands or moves to the noticeboard at tick 900. The existing 13-cell scroll mechanism carries the printed lesson. The table uses short Core Animation tracks from ticks 747 to 1080, requested at 24 fps. A held scene samples the pose at the same tick and drops the animations. Departure releases the drawings. The presentation adds no clock, inference request or audio loop.

At 2× density the largest instrument, the bell and stand, uses 175,040 bytes of RGBA image data over the existing tea table. A complete lesson strip uses 822,016 bytes. These figures exclude costume books, layer storage, animation data and allocator overhead.

## Rebuild and review

Use the Apple silicon toolchain, packed street art and FFmpeg from the [build guide](../../REBUILD.md). From the repository root run

```sh
bash Mac/build.sh
bash Mac/Tests/Stage23/Fieldwork.sh "$PWD/Build/Stillwick.app"
```

Add `--stills` as the second argument to skip films. The [review](../Tests/Stage23/FieldReview.swift) follows fresh seed 71 at Generations pace on three streets until it has examples of all seven bookings and all three streets, between 40 and 180 watched days. Village rules choose the examples without loading a language model. The script serialises these appointments into a temporary directory, checks restoration, records each example and removes the temporary saves. It never opens the installed village.

[Checks](../Tests/Stage23/FieldChecks.swift) cover provenance, conflicting work, hand positions, gesture boundaries, interruption at ticks 899 and 900, held poses, resumed motion, zero readings and cleanup. Look in `Build/Stage23/Fieldwork` for `opening`, `inspection`, `archive`, `assessment`, `finding`, `correction` and `lesson`. Each has JPEGs at ticks 849, 900 and 957, and a silent 16-second, 960 × 540 film at 30 fps. These offscreen crops leave live display performance, audio and sustained power use unmeasured.
