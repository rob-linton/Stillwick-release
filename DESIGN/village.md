# Village life

[Design guide](../DESIGN.md) · [Village simulation](../PLANS/04-village-life.md) · [Local AI](../PLANS/05-local-ai.md)

## Make work visible

The butcher wraps a parcel, a market trader weighs fruit, a baker opens the shutters and a blacksmith repairs a cart. Follow the goods to the next person. Add growers, carriers, carpenters, tailors, cobblers and other shopkeepers as the town grows. Give people places to meet, sit down and do nothing.

The [first walking resident](../Motion/residents/README.md) wears an indigo coat and red scarf. Follow the bakery apprentice's basket to the forge. The rolls stay on the stool while she takes the empty basket to the bridge and watches the river.

## Keep people recognisable

Day and night change who is outside. Over many visits, let neighbours meet and form friendships, couples marry and children grow into adults. Retain a distinctive gait, scarf or habit through changes of age and trade. When an elder dies, show the loss through a closed shop, a funeral attended by familiar faces and a quieter table afterwards.

## Let the Mac interrupt a moment

While the Mac is idle, even a quiet market has birds and working machinery. When someone starts using the Mac, the visible desktop should settle. A porter plants both feet and rests the basket on a wall. An older customer takes a nap. The sound recedes and the picture holds. A dismissed screensaver yields immediately.

**Working decisions for the simulation.** Use local AI where memory can affect a choice, such as which neighbour the baker visits. Let ordinary rules handle routes, stock and promises even when the model is unavailable. Save the basket, destination and owner together. Pause village time at rest so a week away cannot skip a wedding or funeral.

**Review.** Interrupt a delivery halfway across the bridge. Can you tell what the porter was doing, why they stopped and where they go next? Verify that only one parcel changes hands when the journey resumes.
