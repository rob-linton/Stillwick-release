# Families in the street

[VillageLife](../Village/VillageLife.swift) chooses the people and street
before anyone appears. [FamilySchedule](../Village/FamilySchedule.swift)
reserves an hour and names each participant. A household never gets
recast by the second screen. A schoolchild at a lesson, a mourner and a
visitor are unavailable for an ordinary booking in that same hour.

## Independent drawings

- [FamilyPage](FamilyPage.swift) chooses an outfit for the occasion and
  stage of life. A newborn rides in a parent's arms. An older adopted
  child walks with the guardian. The teacher, florist, doctor, carpenter,
  clockmaker and musician each have a distinct demonstration.
- [FamilyPin](FamilyPin.swift) draws a small enamel pin with a silk tail.
  The accent can pass from parent to child. It follows the lapel through
  turns and working gestures using the cel registrations in the
  [source artwork](../../Motion/families). The apprentice and smith use
  local anchors on their existing separate drawings.
- [NeighbourPlan](NeighbourPlan.swift) assigns the current worker to a
  booking. Pip's blue-green ribbon remains visible through his lessons,
  his teens and his adult working clothes. After succession the oven
  keeps the same equipment and schedule. Pip gets his own seven books
  for walking, serving, baking and social visits. Other trades reuse
  their occupational drawings with the current holder's pin.

## A gathering

[FamilyMarch](FamilyMarch.swift) picks a lane on the booked street,
avoiding an occupied counter where possible. Keep the leading walker
behind the entry silhouette. Lay out the two speakers facing each other
and family behind them. [FamilyCue](FamilyCue.swift) covers the entire
hour with finite spans, including the time before and after the walk.
The [shared gait](NeighbourCue.swift) eases the ground and both feet
together and counts whole strides for each walker's height.

[FamilyProps](FamilyProps.swift) tracks a speaker's palm when showing
a book, loaf, tool or keepsake. The retiring worker receives a flower.
The outgoing worker passes the key to the successor. A pupil studies
the book held by the teacher. The wedding arch and memorial wreath are
small reusable [paintings](FamilyInk.swift) behind the participants.

## Stage 19 negotiated visits

[Review a rearranged visit, a shorter greeting and a delivery](Cooperation.md). The original promise determines who pays. The agreed performers determine whose feet and hands appear on the street.

## Stage 11 social visits

When an appointment carries a story, [StoryWalk](StoryWalk.swift) sets
the pair's distance using their individual heights. The existing gate
and foreground mask still apply. [StoryGesture](StoryGesture.swift)
times the first wave, reply, contact and departure. The
[parcel](StoryParcel.swift) sits in its current carrier's layer. It
changes owner at half past, when both hands overlap. The
[venue](StoryVenue.swift) keeps the tea table and seasonal lighting
separate from the two speakers and their guests.

Run `bash Mac/review-stories.sh` for the [linked gift sequence and
social reel](../../Motion/stories/README.md). Check the schoolchild's
shorter stride on the way in, the first nod before an embrace and the
direction of each gift.

## Resource limits and review

[MotionLibrary](MotionLibrary.swift) admits the visible gathering's
books through its existing decode queue. There is at most one gathering
of five people per hour. Matching books share a request, and no display
link or extra timer is added. [StreetFigure](StreetFigure.swift) submits
finite Core Animation tracks and replaces moving pages with individual
cells and cropped masks when the scene rests. The remaining animation
keys and page references are removed, including those on the pins.
The full-sheet fallback decodes its visible books off the main thread.

Run `bash Mac/review-families.sh` with a built application bundle as an
optional argument. The [review harness](../Tests/Stage08/FamilyVisual.swift)
uses a seeded village in Generations mode and the native compositor.
It writes stills and a silent 960 × 540 reel to `Build/Stage08/Review`.
The review camera crops the background films around each appointment.
Look for the ribbon through the handover and at the oven, the witness
bows, the child's feet and the hands at each exchange. Production keeps
the shared market soundtrack and the normal display crop.
