# Stage 12 · The Morning Post

## Review

Run `bash Mac/review-post.sh` on Apple silicon after [building](../../MAC.md). The script takes an optional local app bundle path and needs FFmpeg. It exercises the native street layers in a disposable Generations village with seed 71 and three streets. It writes a 30 fps film with synchronised [event sounds](../foley/README.md) and individual JPEGs to `Build/Stage12/Actions/Review`. The [sampler](../../Mac/Tests/Stage12/PostVisual.swift) finds real appointments. The film cuts between examples of each action and skips travel between them. The full mix, flight and surrounding streets are best checked in the hosts.

## Edit one movement

| Source | Responsibility |
| --- | --- |
| [Desk](desk.cjs), [paper](paper.cjs) | The seated pose, pen strokes, folding, seal and turning book pages. |
| [Mail](mail.cjs) | The postbox slot, sorting bag, unfolding the letter and reacting. |
| [Street](street.cjs), [garden](garden.cjs) | Scattering crumbs, tossing a ball, looking up, inspecting the shop clock, tipping a watering can and sweeping. |
| [Pose](pose.cjs), [timing](timing.cjs) | Foot-relative targets for both wrists and the length of each exposure. A moving stride keeps all 24 drawings. |
| [PostWalk](../../Mac/Scenes/PostWalk.swift) | Gate and bank marks, the exact offsets for partners holding hands and the finite cues within a 30-second hour. |
| [PostFurniture](../../Mac/Scenes/PostFurniture.swift), [PostMotion](../../Mac/Scenes/PostMotion.swift), [PostRiver](../../Mac/Scenes/PostRiver.swift) | The details that extend beyond a person’s drawing. Their animations share the arrival and departure deadlines. |
| [PostParcelInk](../../Mac/Scenes/PostParcelInk.swift) | Eight replies in kind. Each package travels with the carrier's hand, changing wrists at tick 900 through [StoryParcel](../../Mac/Scenes/StoryParcel.swift). |

Install the [Motion dependencies](../package.json) and run `node Motion/post/bake.cjs` from the project root. Name particular outfits to limit the bake, for example `node Motion/post/bake.cjs fisher child`. Commit the paired PNG and JSON files with their editable sources. [PostPage](../../Mac/Scenes/PostPage.swift) selects one activity book per person. Mail and everyday pages share the same walking rig and an outing never needs both books. The largest texture is 2856 × 3888 pixels, about 42.4 MiB decoded as RGBA. Host memory also depends on the active layers, masks and video buffers.

Run `node Motion/post/check.cjs` to check all 8,084 drawings against a fresh render including reach, transparent margins, support and planted ankles. The [native checks](../../Mac/Tests/Stage12/PostVisualChecks.swift) cover all 14 actions, the linked hands during each approach, the parcel before and after the exchange, costume pins, held drawings and layer release. The live hosts need no JavaScript runtime, per-frame pose calculations or extra wake-ups for the moving details.
