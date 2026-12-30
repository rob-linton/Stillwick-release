# The morning post

[PostalStage](PostalStage.swift) projects a saved dispatch into the visible
part of each street. [MailDispatch](../Village/MailDispatch.swift) owns
the parcel and chooses the route. A compositor callback can never deliver
a letter. The village can finish its delivery even if nobody watches.

## Following a dispatch

[PostalPath](PostalPath.swift) travels in widths of the visible windows.
The piers stay fixed to painted landmarks. The last part of the approach
accounts for any crop, including a market with the upper sky out of view.
Two neighbouring panels resolve the same instant at their common cut.
A single panel uses both piers and alternates direction by letter number.

| Seconds after dispatch | Action |
| --- | --- |
| 0–7.5 | Enter, descend and settle over the first pier. |
| 8.5–9.5 | Pay out the cable until the hook reaches the eye. |
| 9.75–11.9 | Hoist the sack or crate clear of the shelf. |
| 12–23 | Carry the load across the visible streets in order. |
| 23.1–25 | Set it down under the opposite mast. |
| 25.25–26.4 | Recover the hook. |
| 26.4–30 | Climb away and clear the pier. |

[PostalWinch](PostalWinch.swift) compensates for hull motion during
contact. [PostalService](PostalService.swift) mounts the two piers, shadow,
vessel, hook and load. [PostalDrive](PostalDrive.swift) moves the wings,
hub, screw, pennant, suspended lantern and brief puffs of steam. The
cabin, wings, hull, dock fittings and enamel shading have separate
drawing sources. Only the cargo variant carries a gas bag.

[PostalMotion](PostalMotion.swift) makes a finite set of Core Animation
curves once per booking or rejoin. A stopped clock samples those same
curves directly, with no animation keys running. An empty hour releases
the rig. The ordinary village presentation schedule supplies every
boundary, including the occasional [sightings](PostalSight.swift).
Eleven-day, seven-day and five-day cycles offer a floating garden, distant
sail and river lights respectively. A delivery, family milestone or
traveller takes precedence. Only the lights sit above the day wash.

## Reviewing changes

Build [SkyTests](../Tests/Stage12/SkyTests.swift) with SkyContact and
SkyReview and the normal scene sources. Run it without arguments to
test 56 combinations of district, crop, direction and cargo, then check
saved and restored poses from a three-street village. The stamp byte
count covers unique CGImages within one stage, excluding animation data,
video, compositor storage and the rest of the process.

From the repository root, pass a sample name and an existing output
directory to export PNGs. The samples are `letter`, `cargo`, `garden`,
`shoal` and `sail`. Omit the directory to stream 1280 × 720 BGRA frames
to stdout at 30 fps for 30 seconds. The review camera follows the saved
poses over the three still posters. Sightings also include the day wash.
Physical screen alignment, the companion and the saver host need their
own playback checks.
