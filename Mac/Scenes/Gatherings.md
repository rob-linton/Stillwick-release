# Inspecting a site together

A public project can bring two or three residents to the place they are considering. An inspection leaves the proposal open. Only the [collective ledger](../Village/Collective.md) can approve the work. If the project goes ahead, the volunteer returns for the [actual shifts](Places.md) on the same street.

## From the booking to the drawing

- The [booking](../Village/CollectiveWork.swift) pins the participants and the people who opposed the idea at departure. [FamilyMarch](FamilyMarch.swift) takes the cast in that order. No renderer calls the model, schedules a meeting or changes a vote.
- [GatheringSite](GatheringSite.swift) places the group on open paving near the project. For a library inspection, the group leaves room for anyone booked at the market fruit cart or the west post office. The first person turns to greet the second. A third neighbour arrives slightly later and stands a step back. Each uses the usual stride, perspective, family ribbon and street mask.
- [GatheringGesture](GatheringGesture.swift) alternates a demonstration, a closer look and a reply. Anyone who opposed the plan takes more time to respond. Someone who carries the drawing keeps that hand clear of other gestures.
- [GatheringPlan](GatheringPlan.swift) paints a small illustration for each of the eight sites. Its 13 exposures reveal the same lines between moving rollers. Only the current plan is drawn. The 2× sheet occupies about 0.78 MiB in RGBA while in use.
- [StoryParcel](StoryParcel.swift) follows the wrist marks of the [family](../../Motion/families/README.md) and [outing](../../Motion/stories/README.md) drawings. As the resident turns, the nearest hand switches. Following the opposite exposure through the first half keeps the rolled sheet in one hand. Both readers reach the same spot at tick 900. The sheet changes hands once and rolls up as the second reader leaves.

The existing family deadline and finite Core Animation tracks drive the performance. A late join samples the current gesture. Pausing keeps the drawing and removes its animations. No new timer, movie or sound source runs on a street.

## Reproduce the review

On an Apple silicon Mac with the [build prerequisites](../../REBUILD.md), rebuild the companion and run the following from the repository root. Use a separate checkout when another version is in use. The review only reads packaged artwork and films. It makes its own village in memory.

```sh
bash Mac/build.sh
bash Mac/Tests/Stage20/Gathering.sh "$PWD/Build/Stillwick.app"
```

Pass `--stills` after the app path to skip FFmpeg and the films. The [geometry and playback checks](../Tests/Stage20/GatheringChecks.swift) exercise groups of two and three at all eight sites on all three streets. They check cue boundaries, walking order, hand contact, distinct designs, masked stills, rejoining a paused exchange and the turn with a rolled drawing. The [review](../Tests/Stage20/GatheringReview.swift) takes the first completed new build on each street with an earlier three-person inspection. It reloads one tick before handoff and follows the corresponding order to its final work session.

The same command also renders [two noon crossings](../Tests/Stage20/GatheringLunch.swift) in `Build/Stage20/Gatherings`. Each starts a fresh seed 71 village on one street. At tick 9,900 the review selects the fruit seller on Market (`fruit.jpg`) or the post carrier on West (`post.jpg`) for the baker’s offer. At tick 11,700 check that the open library plan clears the wagon and the readers leave room for the handover.

The seed 71 Generations run on 31 December 2026 used the local fallback choices. All three inspections and completions below occurred in one simulated village.

| Street | Site | Participants | Inspection tick | Completion tick |
| --- | --- | --- | ---: | ---: |
| Market | Fishing pier | Hugo, Theo, Silas | 321,300 | 528,300 |
| East | Little library | Theo, Noel, Silas | 11,700 | 175,500 |
| West | Flower garden | Flora, Silas, Hugo | 191,700 | 391,500 |

Look in `Build/Stage20/Gatherings` for three meeting clips, `marketPlan.mp4`, `eastPlan.mp4` and `westPlan.mp4`, and the matching `marketFinish.mp4`. Each silent offscreen crop shows 16 seconds at 960 × 540 and 30 fps. Compare the stills at 690, 900 and 1040 with the completed site's 930 frame. These checks exercise the actual scene code and on-disk drawings. They do not establish installed saver behaviour, inference quality, sustained energy use or whether viewers recognise an objection.

## Earlier appointments under the new scheduler

On 31 December 2026, the unchanged [place tests](../Tests/Stage13/CivicTests.swift) ran with collective planning enabled. In each 250-day replay of seed 71, with one, two and three streets respectively, all eight landmarks were completed, visited and repaired. Each replay recorded 31 shared bench visits, 21 paid parcels at sites, 81 ranked decisions, 79 paired rankings and 27 changes when removing the attachment term. The largest sampled JSON save was 93,991 bytes. These figures describe the Stage 20 development run. [Earlier results](../Tests/Places.md) were obtained with an earlier timetable.

The separate owner and saver processes agreed on their choice after reopening. The [landmark](../Tests/Stage13/LandmarkTests.swift), [craft](../Tests/Stage13/CraftVisual.swift) and [sound](../Tests/Stage13/SoundChecks.swift) checks covered all 41 craft examples, four seasons, six wildlife visits and 13 non-silent hand sounds. The sound trial used offline PCM. To repeat those suites use the Stage 13 section of [Mac/test.sh](../test.sh) after building the app. No personal save is required.
