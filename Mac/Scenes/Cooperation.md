# Watching a change of plan

[Stage 19 journal](../App/Journal.md#follow-village-life) · [Family gatherings](Families.md) · [Story drawings](../../Motion/stories/README.md)

Once an agreement reaches the street, [FamilyAppearance](../Village/FamilyAppearance.swift) checks the appointment’s time, activity and actual performers. A proposal alone cannot call someone into a scene. Read the bargaining in **Society → Decisions**. A conversation can happen while someone is at work or at home. On the street, the [gestures](CooperationGesture.swift) acknowledge the plan the villagers actually agreed to.

- When the post needs Nora’s delivery hour, Nora asks Aya to bring food instead. Aya requests one coin. Nora agrees and Noel accepts the substitution. Look for Aya’s teal sash across the red wrapping. She bows with her hands low. Noel waves, bows in return, takes the portion and thanks her before she waves goodbye. Keep a single [parcel](StoryParcel.swift) attached to a palm, with both hands at the same point when the village records the transaction.
- After moving their tea date, Louis and Ida exchange bows and take their seats at slightly different times. Watch the listener as the other person takes a sip.
- If they agree to a brief greeting instead, both answer with a wave and a bow. They set off for home 188 ticks earlier than on a full visit. Each still walks the entire path with the same number and length of strides.

These examples use fresh, independent villages. The [fixture](../Tests/Stage13/FeedAgreements.swift) chooses from the actual menus. It does not insert a resident, an appointment, supplies or a fee. Screen positions and clothing come from the same drawings as ordinary visits. The extra ribbon uses the existing parcel image surface. No new motion pages, polling, timers, models or sound streams are needed.

## Rebuild the review

Follow the [native build instructions](../../MAC.md), with FFmpeg on the command path. From the project root run

```sh
bash Mac/Tests/Stage19/review.sh "$PWD/Build/Stillwick.app"
```

The [review](../Tests/Stage19/AnimationReview.swift) checks every gesture boundary and both directions of travel. It reloads the village one tick before settlement and verifies the same people, location, hand contact and single transfer. Review the three silent 16-second crops in `Build/Stage19/Animation/`.

| Clip | Street | Inspect |
| --- | --- | --- |
| `Delivery.mp4` | West | `Delivery900.jpg` at the handoff and `Delivery1010.jpg` just after |
| `Tea.mp4` | Market | `Tea883.jpg` and `Tea998.jpg` for alternate speakers |
| `Greeting.mp4` | East | `Greeting886.jpg` before the early return |

Current [journal previews](../Saver/Feed.md#replay-offscreen) use the same delivery. These are offscreen tests of admission, scheduling, rendering and resumption. They make no measurement of inference, installed playback, audio or power.
