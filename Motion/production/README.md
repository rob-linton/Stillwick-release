# Work on the street

The [rota](../../Mac/Village/TradeProduction.swift) books one extra worker at a time after market orders and family gatherings. [ProductionRoute](../../Mac/Scenes/ProductionRoute.swift) puts that shift on an active street and chooses a work spot clear of the other appointments. [ProductionStage](../../Mac/Scenes/ProductionStage.swift) uses the same figure, clock and resting poses as the family scenes. The resident’s ribbon follows the appointment.

| Seen on the street | Drawing source |
| --- | --- |
| A basket of seed, grain and the sickle | [Field tools](fields.cjs) and the separate [wooden planter](../../Mac/Scenes/SeedBed.swift) |
| A mill crank, sack lining and wedding embroidery | [Workbench](workbench.cjs) |
| A patched apron and new counter board | [Repairs](repairs.cjs) |
| New pin at the wheel | [Cart and carpenter](../cart/README.md) |
| Rolling wooden shutters | [Opening hours](../../Mac/Scenes/ShopShutters.swift) and [paint](../../Mac/Scenes/ShutterInk.swift) |

[Arm positions](acting.cjs) attach the wrist to a moving handle or the work in hand. The [family artist](../families/draw.cjs) draws the hand and sleeve in the correct order. Each production outfit has 85 cells, comprising a held pose, 24 walking drawings, 12 turning drawings and 48 working drawings. The worker uses the job’s outfit and the current family accent. The hand tools belong to the sheet. The planter stays on the ground and the grain disappears in three cuts.

## Rebuild

Use the [Motion dependencies](../package.json) for offline drawing. From the project root, run `mkdir -p Build/Stage10` and `node Motion/production/bake.cjs Build/Stage10/Work.png`. The [bake](bake.cjs) regenerates the seven PNG and JSON pairs here. It checks all four edges of every drawing and writes a contact sheet to the optional argument. The app and saver use the checked-in files directly.

After rebuilding both bundles, run `bash Mac/test.sh` for the appointment and resting checks. Run `bash Mac/review-economy.sh` for the [native review](../../Mac/Tests/Economy.md).
