# Stillwick · Skygarden

The elevated railway curves out of the hills into the old treehouse. An astronomical clock tells the time above the waterwheel. Across the rooftops, a single cherry tree flowers on a floating shrine garden. The market below still has room for the baker, the smith and a morning delivery.

This is a daylight painting for stage one. The streets and shops are empty. The glass lift, waterfalls and clock hands are painted into the scenery and remain still.

The [high-resolution master](../Masters.md) uses this layout to align redrawn sections. Update the corresponding master pieces when changing the guide.

## Editing the scenery

Open the twelve PNGs in [sections](sections) as aligned layers. Each one uses a 1585 × 992 canvas. Preserve its transparency and export at the same size and origin. For a new silhouette that crosses a boundary, change both neighbouring masks together. Regions share edges and have no hidden scenery underneath them.

| Section | Painted region |
| --- | --- |
| [Floating garden](sections/floating-garden.png) | Shrine, cherry tree, brass platform and falling water |
| [Astronomical clock](sections/astronomical-clock.png) | Dial set into the mill facade |
| [Sky rail](sections/sky-rail.png) | Main sweep of the elevated track and its supports |
| [Copper workshop](sections/copper-workshop.png) | Mill, waterwheel, glasshouse and celestial rings |
| [Treehouse](sections/treehouse.png) | Tea rooms, station, glass lift and canopy |
| [Sky and high walk](sections/sky-and-high-walk.png) | Clouds, distant islets and upper crossing |
| [Hillside](sections/hillside.png) | Mountains and distant rooftops |
| [Bakery](sections/bakery.png) | Bread stall, fruit, curtains and outdoor seating |
| [Market lane](sections/market-lane.png) | Paving and the steps up to the mill |
| [Canal](sections/canal.png) | Water, reflections and banks |
| [Stone bridge](sections/stone-bridge.png) | Arched span, ginkgo crest and stone rails |
| [Forge](sections/forge.png) | Mechanical arm, anvil, hearth and workshop |

## Building a single PNG

From this directory, run the shared builder with ImageMagick 7 installed.

```sh
bash ../../build.sh . Stillwick-Skygarden.png
```

The [layout](layout.txt) contains the canvas size and section list. Assemble first and scale the completed picture for display to keep edges seamless. An image viewer is enough to open the finished PNG.
