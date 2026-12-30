# Stage 11 · The neighbour's hands

Follow a red parcel from Jules to Flora at the market. On East, Flora gives Jules a turquoise parcel. On the western quay, Jules passes a new red parcel to Theo. In this replay each visit records the ID of the exchange that prompted it. The colours distinguish a gift from a return. A parcel contains one household portion. It makes no claim about the ingredients.

## Watch the three visits

Run `bash Mac/review-stories.sh` on Apple silicon after [building](../../MAC.md). Pass the path to another Stillwick app bundle as the first argument to review that bundle's art. The script needs FFmpeg and writes the following under `Build/Stage11/Animation/Review`.

| Output | What to look for |
| --- | --- |
| ThreeGifts.mp4 | Three linked visits at 30 frames per second. Follow the same hands and household pins across all three streets. |
| Stories.mp4 | A shared walk, a greeting, tea, a quiet embrace, a child holding hands, flowers, the three gifts, four seasonal gatherings, a newly arrived traveller and a strained parting. |
| Individual JPEGs | Inspect the grips, feet and clothing at the exchange, the rooms behind the street and the face that starts each greeting. |

The [review](../../Mac/Tests/Stage11/StoryVisual.swift) uses the shared native layers on a disposable village with seed 71, all three panels and the Generations calendar. It searches the simulated appointments for an actual return followed by an onward gift. The three visits occur on calendar days 1, 2 and 3 in this build, linked by events 4, 7 and 10. The review takes the ordinary rules path. It cannot tell us whether the trained decision maker would have chosen differently. Both films are silent close-ups with cuts between appointments. Normal playback keeps the market and night ambience.

## Edit one action

- [Acting](acting.cjs) uses the existing [family rig](../families/acting.cjs) for walking, turning, greetings and the open palm. Two independent elbow bends keep the adult and child's hand centres coincident even when they take different numbers of steps. At a bereavement the visitor reaches around a shoulder as the other person leans in. The [salon rig](../neighbours/teaTime/motion.cjs) supplies the planted legs, shifting weight and porcelain rim at the mouth.
- [Drawing](draw.cjs) keeps the occupational clothes, hats, faces and family trim while leaving tools at the workplace. [Baking](bake.cjs) writes one atlas and one schedule per costume. Run `node Motion/stories/bake.cjs` or specify outfits, for example `node Motion/stories/bake.cjs child elder`. Include the derived pages with their editable sources.
- [Walking](../../Mac/Scenes/StoryWalk.swift) chooses the spacing and ground scale on the booked street. [Gestures](../../Mac/Scenes/StoryGesture.swift) cover the entire hour. Close companions give a small nod where a full bow would bring their heads together.
- [The parcel](../../Mac/Scenes/StoryParcel.swift) follows its carrier through the same foreground mask. Both palms reach the parcel at tick 900. [The venue](../../Mac/Scenes/StoryVenue.swift) composites a tea table, the [seasonal arrangement](../../Mac/Scenes/StoryFestival.swift) and a small glow. [Baskets and flowers](../../Mac/Scenes/StoryInk.swift) have their own stamps. All motion spans are finite. They use the existing presentation deadline and stop when a view rests.

## Check contact and cost

Run `node Motion/stories/check.cjs` with the [Motion dependencies](../package.json) installed. The check compares all 4,136 drawings with a fresh render, including transparent margins, palm and collar registration, supporting feet and seated ankles. The [native check](../../Mac/Tests/Stage11/StoryVisualChecks.swift) verifies every cue in the samples, compares the projected hands on each linked step, checks the carrier before and after settlement and inspects each held figure and mask.

A book has 188 drawings in a 16 × 12 grid. Each 168 × 324 pixel cell has the same density and sole anchor as the family portraits. Walks use all 24 stride drawings, with seated holds on twos. Only the two principal roles request these books. Spectators use existing family pages. One decoded RGBA book occupies 39.87 MiB, or 79.73 MiB for two different outfits. These are pixel counts, excluding layer, decoder and process overhead. They do not measure energy or the total cost of running the saver. The [hardware trials](../../PLANS/07-delivery.md) remain separate.

## Behind the windows

[Domestic rooms](../../Mac/Scenes/DomesticRooms.swift) use the painted window coordinates and lintel angles on each street. Six households have first claim. Vacant rooms are reassigned in a consistent order. Shop duties, public appointments and the carpenter’s repair can keep a resident out of the window. [Drapes, warm light, washing and silhouettes](../../Mac/Scenes/DomesticStage.swift) use short Core Animation segments. Lights and household movements quieten by 22:00.

The [hall drawing](hall.cjs) bakes the walking rig at half sheet resolution with a warm shadow. Run `node Motion/stories/hall.cjs` to rebuild Hall.png. The [sliding door](../../Mac/Scenes/SlidingDoor.swift) frames a background passer-by. The figure does not claim a named resident or create a journey in the journal. A still [walk](../../Mac/Scenes/HallWalk.swift) retains only one small cell.

The [passenger skiff](../../Mac/Scenes/PassengerStage.swift) is separate from the postal flights in the movies. Edit the [silk envelope](../../Mac/Scenes/PassengerSilk.swift), [cabin](../../Mac/Scenes/PassengerCabin.swift) or [flight](../../Mac/Scenes/PassengerFlight.swift) independently. A recorded traveller supplies the family accent. Each flight uses the current hour on one street, with no second player, repeating callback or dedicated sound.
