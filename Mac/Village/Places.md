# A village that remembers

[Stage 20 public work](Collective.md) keeps these addresses, kits, work gestures, wear and care. After the first bench, residents can now choose the order of new projects, offer contributions, inspect sites and change the timing of a purchase. The original automatic orders below still apply to the opening bench and to earlier policy experiments.

The first bench is an experiment. Can someone see why a villager returns there long after the carpenter has gone? Look for a shared visit, the passage of care to a new keeper and a familiar person returning alone. [Projects](../App/Journal.md#follow-a-place) records who paid. **Legacy** shows the people who still remember.

## One address, several lifetimes

[PlaceRecord](PlaceRecord.swift) stores at most one bench, clock, garden, little library, fishing pier, bakery sign, festival gate and memorial tree. The order and prices are prototype choices. A tree needs an actual death in the recent register. A new proposal goes to a visible street with the fewest projects. Existing addresses stay fixed when a screen goes away. Work can start elsewhere while an unfinished site is out of view. [Placement](../Scenes/Places.md) and [gesture timing](../../Motion/places/README.md) use the same local coordinates.

Each daylight hour, [the scheduler](PlaceSchedule.swift) keeps market bookings, lessons, ceremonies and planned social encounters. One morning and one afternoon opening rotate through the week. A project can take the place of a proposed postal assignment at these times. The unspent letter stays at its existing step and an airborne bag retains its route. The market plans additional production after the family appointment has been pinned.

## How the work is paid for

- [The co-operative](PlaceFunding.swift) can buy a three-shift kit when the cart is ready. Two adult households each spend one credit. Keep meal reserves and two extra credits in each purse. Pass over active postal customers. Run each debit through the existing household fund.
- A paid bench or garden parcel can supply the corresponding site when it has no materials. The letter number remains with the project after the postal ledger rolls over. A tackle shipment only replaces the fishing gear. A kit is an allowance for work sessions, independent of the market’s reserved flour, iron and timber.
- The tradesperson prepares, builds and finishes the work over three appointments. A shift consumes its materials at half past. The saved settlement tick guards against repeated callbacks. A repair or garden visit for upkeep consumes a single unit, bought with one spare credit or supplied by a matching parcel.

[Care](PlaceCare.swift) follows watched midnights. Plants and winter surfaces weather every two days, other surfaces every four. At the second mark a repair can begin. At the third mark the place closes to visitors until the work is done. Generations can advance the family date by a season without imposing an extra season of wear. A keeper who leaves the register passes care to a grown child or someone they raised, then to the current tradesperson or another adult if necessary. The founder, dedication, last predecessor and handover count survive.

## Why a place can draw someone back

[Memories](PlaceMemory.swift) keep up to 28 resident and place pairs, including whether the first remembered encounter came in childhood and who shared the most recent paired visit. Workers form memories too. Eviction favours keeping shared, childhood and recent memories. A former companion’s name can remain after the companion is gone. A successor at a counter has a different identity.

Every third watched morning, [the menu](PlaceChoice.swift) can offer one eligible walker two or more finished places on visible streets. The lantern gathering has its own paired appointment. The [existing worker](../Playback/TeaWorker.swift) can compare the menu at 05:30 under the same power, idle and cancellation gates as the other choices. A reply carries a revision and index. The companion and projection validate the menu and pin the same place. At 06:00 the invitation still needs an available person and a visible site. Without a usable label an ordinary rotation selects the destination.

[Training](../Tools/PlaceTraining/train.py) fits a linear comparison to 24,576 synthetic pairs. It uses no family records. Run `python3 Mac/Tools/PlaceTraining/train.py --check` with NumPy to compare the fitted coefficients. The [scorer](PlaceFeatures.swift) receives eight values. The [paired replay](../Tests/Places.md) zeros familiarity, childhood, company and family connection while leaving recent visits, condition, interest and time since the last use intact. The comparison tests sensitivity to those inputs. It cannot establish that a viewer will infer a motive or that a resident experiences grief.

## What goes in the journal

[Bulletin](Bulletin.swift) selects one recorded fact at a half-hour boundary. The [captions](BulletinText.swift) use saved names and events. They contain no generated dialogue. Quiet periods can produce no entry. The twelve-entry history, projects and memories share the existing village transaction. The [Live page](../App/Journal.md#watch-the-village) follows the owner while visible. The [saver banners](../Saver/Feed.md) follow the model’s accepted choices and their consequences. The saver reads the same village state on the existing host callback without storing extra events.

Format 8 reads formats 1 through 7. The first save after upgrade starts with no backfilled projects or feed entries. Existing correspondence and reservations retain their terms. Use the matching app and saver together. Earlier builds need the matching backup.
