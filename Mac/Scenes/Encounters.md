# Stage 22 · A village that learns to compromise

[Council on the street](Assembly.md) · [Public records](../Village/Council.md) · [Companion journal](../App/Journal.md) · [Build guide](../../REBUILD.md)

A neighbour puts a hand under one of the brass pans. The beam tips, comes back to level and tips the other way as the next neighbour takes the floor. Elsewhere a resident unfolds a proposed change. Look for the policy seal on the left page and the proposed condition on the right.

## Following a public question

| What appears | Where it comes from |
| --- | --- |
| A group around a [brass balance](EncounterBalance.swift) | A resident objected, changed position or abstained. The two central speakers come from the same recorded exchange. Each pan moves with a hand. The balance returns to level regardless of the eventual tally. |
| A [reading glass over an open register](EncounterRecords.swift) | Someone sought evidence, asked about costs or requested another view. The group can examine a question or its outcome, including a request that closed without an answer. The register carries the policy seal. Read the actual figures and the reply in the journal. |
| A [red folio](EncounterFolio.swift) | The mover can show a condition to the sponsor. After a decision the sponsor can return the document. A flower clasp marks acceptance and a dark cord marks refusal. The right page shows the cross for closed sites, a rice bowl for protected meals, a snowflake for winter or a clock for early review. Acceptance reopens the vote. |
| An indigo book opening into a village woodcut | An older resident taught a younger one. The [lesson](../Village/KnowledgeTransfer.swift) identifies both people. When it concerned a past policy, its seal appears beside the village. This outing needs two mobile adults. A younger pupil can still learn at home. |

## From a record to a meeting

The [scheduler](../Village/AssemblySchedule.swift) keeps the Stage 21 daylight and workload rules. A handover between representatives takes priority. [New encounters](../Village/AssemblyEncounter.swift) require the named speakers to be available. At a table up to two other neighbours can listen. The appointment uses a record from the last watched day. It can take place later than the entry that prompted it. The picture cannot change the vote, award another lesson or create a reply.

Save the source tick, topic, named participants and, where applicable, the motion, choice and condition. Check them again when restoring a saved appointment. Holding the street for a pause or a change of screens preserves the people who set out together. A later vote can leave them carrying an earlier draft.

The speakers use the existing [walking routes](AssemblyWalk.swift) and costume books. [Gesture timing](EncounterGestures.swift) brings the first palm to the left or right catch on the instrument, then the other speaker reaches the opposite one. At a handover both wrists meet in the middle. The [paper](StoryParcel.swift) stays attached to the first hand through tick 899. The second carries it from tick 900.

The [table mechanism](EncounterInstrument.swift) uses short Core Animation tracks from ticks 774 through 1029. Both hanging pans stay vertical as the beam tips. A 13-cell folio opens under the existing hand animation. The layers release the drawings on departure and remove all animations when held. The shared clock, audio and language worker are unchanged.

At 2× density the additional artwork is 143,136 RGBA bytes for the balance or 112,768 bytes for the records and glass, over the original tea table. One folio uses 822,016 bytes during a document exchange. These pixel counts exclude resident books, layer storage, keyframes and allocator overhead.

## Rebuild the review

Use the Apple silicon toolchain, packed street artwork and FFmpeg from the [build guide](../../REBUILD.md). Start in the repository root.

```sh
bash Mac/build.sh
bash Mac/Tests/Stage22/Encounter.sh "$PWD/Build/Stillwick.app"
```

Add `--stills` as the second argument to skip the films. The [review](../Tests/Stage22/EncounterReview.swift) advances a fresh seed 71 Generations village on all three streets for 60 watched days. It selects examples from actual appointments and replays the same saved moments for the films. The temporary saves live only inside the review directory. The village rules make the decisions locally, without language inference.

The [checks](../Tests/Stage22/EncounterChecks.swift) cover the source and participants of every new meeting, comparison modes, interrupted handovers, held poses and release. Separate fixtures cover all four amendments with either response and 48 combinations of street, encounter, other workers and cart placement. No fixture changes the village used in the films.

Look in `Build/Stage22/Encounters` for `debate`, `evidence`, `amendment` and `lesson`. Compare the stills at 849, 900 and 957 ticks. The silent 16-second films show each encounter at 960 × 540 and 30 fps. These offscreen crops cannot establish sustained power use or how clearly someone can read the gestures on a particular display.
