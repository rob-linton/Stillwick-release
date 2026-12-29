# Stillwick · Morning at the market

See [High-resolution backgrounds](Market/Masters.md) for the four painted masters, object layers and playback exports. The original paintings below supply registration guides.

The [Skygarden variation](Market/Skygarden/README.md) adds a floating shrine, an astronomical clock and an elevated railway in twelve independent sections. The original nine-section morning scene remains below. Each has its own layout and canvas size.

Stage one is a daylight background for the view in [The Morning Post](../ASSETS/market.png). The bakery counter, lane, bridges, canal and forge are clear so the cast can be added separately. The old concept preview remains available.

## Change one section

The editable artwork lives in [Market/Morning/sections](Market/Morning/sections). Every PNG uses the same 1586 × 992 canvas and origin. Open the nine files as aligned layers in a graphics editor. Keep each layer at its original size and lock its transparency while painting. Export only the changed layer as an RGBA PNG with its original filename.

| Section | Includes |
| --- | --- |
| [Bakery](Market/Morning/sections/bakery.png) | Shop counter, bread, indigo curtains, lantern, produce and seating |
| [Copper workshop](Market/Morning/sections/copper-workshop.png) | Waterwheel, boiler, greenhouse and wind rotor |
| [Market lane](Market/Morning/sections/market-lane.png) | Foreground paving and steps up to the mill |
| [Canal](Market/Morning/sections/canal.png) | Channel, water and painted reflections |
| [Stone bridge](Market/Morning/sections/stone-bridge.png) | Arch, parapet and approach |
| [Forge](Market/Morning/sections/forge.png) | Smithy, anvil, hearth and stools |
| [Treehouse](Market/Morning/sections/treehouse.png) | Canopy, timber stairs and tea rooms |
| [Hillside](Market/Morning/sections/hillside.png) | Distant homes, wooded slopes and mountains |
| [Sky and high walk](Market/Morning/sections/sky-and-high-walk.png) | Sky, clouds and upper crossing |

These are adjoining painted regions. Each visible pixel belongs to one section. There is no hidden scenery behind solid objects. A silhouette change that crosses a boundary requires adjusting both neighbours. The artwork is still. The water, wheel and rotor can be separated for motion when that stage begins.

## Assemble the background

Run this command from the directory containing this guide with ImageMagick 7 installed. The assembled PNG is a disposable output. Opening an existing render requires no software beyond an image viewer.

```sh
bash build.sh Market/Morning Stillwick-Morning.png
```

The [layout](Market/Morning/layout.txt) gives the canvas size followed by the section names. The [builder](build.sh) checks dimensions and mask coverage before writing the image. Scale the completed painting as one unit to avoid seams. Keep generated output outside the source sections.
