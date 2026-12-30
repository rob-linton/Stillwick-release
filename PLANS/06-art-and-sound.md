# 06 · The Morning Post and The Last Delivery

[Open the local preview](../Stillwick.html) · [The Morning Post](../ASSETS/market.png) · [The Last Delivery](../ASSETS/market-dusk.png) · [Asset notes](../ASSETS/README.md)

## Paint a place people will remember

Follow the [visual references](../DESIGN/art-and-sound.md). Use **Skygarden** for the streets, architecture and machinery, **The Morning Post** for the people and **The Last Delivery** for evening light. Stillwick is a Japanese hillside town in the tradition of hand-painted anime. Let the eye travel from the calico cat asleep beside the peaches, past the figures on the stone bridge and up through layers of cool distant roofs. The red post boat against the blue sky is the clearest sign of magic. The three little spirits above the bakery are small enough to discover on a second look.

Keep the sunlit plaster warm and the deep shade under the eaves cool. Paint cloud forms and mountain ridges with broad, quiet masses of colour. Save fine linework for gestures, shop tools, hanging laundry and the uprights of the walkway. Give the people clear silhouettes, a few strong folds of cloth and simple cel shadows. For most everyday actions the direction of a head or a change of weight should tell the story.

## The layout

The [village scroll](../MAC.md#the-village-scroll) belongs to the full saver. Typeset it at build time and place one transparent layer in the top left of the visible panorama, independent of the film crop. Recheck the words when residents gain abilities. Test the leftmost street on both two-screen arrangements and on three displays. Check the static preview and dismissal for leftover artwork.

Stage 06 layers [eight independently drawn neighbours](../Motion/neighbours/README.md) and [street lighting](../Mac/Scenes/Daylight.md) over the same films. Test a pair at the moment of contact and when reversing course. Watch the result at half speed on both sides of the market. Generate the native review with `bash Mac/review-neighbourhood.sh`. The prototype varies the gain of one stereo mix through the day. The separate beds, player nodes and output-switch trials below remain proposed.

Stage 05 reuses the [apprentice drawings](../Motion/residents/README.md) and adds independently baked [smith](../Motion/villagers/smith/README.md) and [calico](../Motion/villagers/calico/README.md) sheets. Check the stool handoff against inventory, keep the empty anvil visible during visits, and verify each traveller against [street masks](../Mac/Routes/StreetDepth.swift). The market's existing stereo track remains the sole sound source.

The current [master paintings](../Backgrounds/Market/Masters.md) use separate transparent layers for architectural features. Align each resident to the original route coordinates. Select occluding silhouettes by the path the resident takes through the scene. At a stair landing the near post can cover a basket while a more distant rail stays behind the walker. Check the result both ways before enabling a route.

Keep the market painting at approximately 16∶10. Paint extra scenery at the sides for wider displays. In both native hosts, scale the poster and movie proportionally to fill each screen and crop the excess at the edges. Check the crop on laptop and ultrawide displays. Protect the entire route of the red boat, the wind rotor, the child and smith, the sleeping cat and the upper tea shop. Leave room for Finder icons without hiding a recurring event.

| Place | What happens here |
| --- | --- |
| Bakery and fruit stall at left | Bread changes hands. Old friends share a pot of tea. The cat stretches, turns and sleeps again. |
| Central street and stone bridge | Stagger crossings so the shopfronts stay readable. Leave enough space for a wedding or funeral procession. |
| River | Follow the bend with ripples and drifting petals. Keep the koi behind the banks and pilings. Let their jumps be as occasional as the swallows. |
| Riverbank | Reserve an open stretch on a visible street. Pin the cane to the fisherman's hands and the drifting float to the painted current. Check the empty hook at dawn, the catch at half past and the interrupted lift. Review all three banks with `bash Mac/review-neighbourhood.sh --fishing`. |
| Work and play | Use the [booked activity](../Mac/Scenes/WorkRoutine.swift) to place the oven, pear tree, postbox, scales and tea stand. Follow the elder's sparrows and the child's carp kite. Check hand contact, tool movement, stable furniture, the return to walking and a pause mid-action. Review the seven sequences with `bash Mac/review-jobs.sh` after building. |
| Forge at right | The smith strikes a single spark, inspects a pin and lowers the hammer when work pauses. The child watches from outside the working area. |
| Copper workshop | The waterwheel turns under a round boiler. A basket hoist hangs below the projecting glasshouse. Steam catches the light above the roof. |
| High walkway and treehouse | Tea arrives on the upper balcony. Keep the gap above the walkway clear for incoming post. |
| Elevated railway | The tram follows the bend under the treehouse. Give the post office a longer stop on one visit. Send the gold carriage above the baths on one round trip over two market loops, leaving different waits at either end. |
| Air route | Keep the market skiff and [outer postal routes](../Motion/effects/post/dispatch.cjs) on independent paths. Bake the flights into the street movies and check the stars at night. For a future live delivery, let the smith and child look up in succession while the other customers carry on. |
| Upper market | Bring the butcher, well and windmill from the [ink study](../ASSETS/market-study.png) into a later district. |

At dusk let a few interiors light up in sequence, drain the colour from the distant slopes and keep the reflected light broken across the canal. In the native version, share a single drawing of the architecture between lighting states. Give the baker a route home and a reason to close the shutters. Returning to the Mac in the middle of a bright morning should leave the town resting in daylight.

## A letter across two paintings

Give the post a visible consequence. The flying boat belongs to the morning sky. At dusk its route is empty, the baker has a sealed letter and the workshop windows have begun to glow. Keep the stone arch, waterwheel, greenhouse and rope bridge in the same places so people can find their way back into the picture.

For live animation, split the air route into approach, delivery and departure. Track one delivery ID through the village records. If motion has to stop, the pilot can glide to a short hover beside the hoist while the smith lowers the hammer. Preserve the route phase and mail ownership before resting. A return to work must never force a handover or start the evening.

## From paintings to a living scene

The preview contains two complete still paintings. For the live village, draw clean scenery without residents, then add separate people, tools, props and shadows. [Hidden Folks](https://hiddenfolks.com/press/hidden-folks-1) describes assembling hand-drawn elements into layered scenes. Apply that method to the long view down Stillwick's market street.

| Layer | Work and checks |
| --- | --- |
| Sky, hills, rooflines | Cache into a few tiles. Reduce contrast with distance. |
| Streets and steps | Author routes and depth anchors. Test feet against cobbles at the bakery, the bridge and the narrow lane. |
| Residents and stock | Sort by foot position within each elevation. Hide the legs behind stalls. Anchor a carried basket to the same hand through a turn. |
| Occluders and lights | Split awnings, bridge rails, branches and window light into masks. Check walkers both above and below the bridge. |

Batch nearby animation frames into [texture atlases](https://developer.apple.com/documentation/spritekit/maximizing-texture-performance?language=objc) for the Metal renderer. A 4096 × 4096 RGBA8 texture alone takes 64 MiB before mipmaps. Measure decoded memory and render targets together. Share repeated props and reuse a single palette across day phases. Stop submitting frames when still.

Every walk, lift and hammer stroke needs an exit pose. Give a worker a safe grip before a pause. A child can sit on a step and a porter can stand with both feet planted. Test interruptions at every frame in both directions. Resume with the original load, destination and lead foot.

## Sound direction

Listen for the distance between calls. Leave room for the viewer's own surroundings. Avoid voices, crowds, music, regular bell chimes and sudden close-up sounds.

| Village moment | Mix |
| --- | --- |
| Dawn | Morning birds above the bakery and water below the bridge. Leave a gap after each phrase. |
| Koi | Share landing times between the animation and the single market soundtrack. Keep a visible cause for each splash on a one-screen Mac. |
| Trading hours | Lower the birds. Trial a soft wheel or shutter once when its visible cause occurs. Skip repetitive hammer blows. |
| Dusk and night | Fade towards the quieter water recording. Let a soft cicada chorus at dusk give way to crickets overnight. Leave winter nights free of insects. |
| Wedding or funeral | Let changes in the ordinary ambience carry the moment. No fanfare or musical cue. |

The preview offers two fixed 45-second mixes. For native playback, test separate continuous beds and a small set of individual bird calls. [Soundscape](https://github.com/ddanilov/soundscape) offers a precedent for crossfading continuous sound and spacing intermittent events. Start with 18–55 seconds between bird groups, avoid the last three variants and cancel pending sounds when their context expires. Never stack extra birds on the existing Morning mix.

## Stage 13 implementation

Check each [construction pose](../Motion/places/README.md) against its permanent [site](../Mac/Scenes/Places.md). Check rests on both sides of each tool contact, growth through four seasons, and the light passing between hands. Keep the [live entry](../Mac/Saver/Feed.md) optional and on the same street as the welcome scroll. Preserve clear intervals and honour Reduce Motion.

## Stage 12 implementation

Watch the [fourteen actions](../Motion/post/README.md) and follow one [postal flight](../Mac/Scenes/Postal.md) through a screen cut. Check that the crate waits on its pier until the hook arrives, swings clear and remains at its destination. Compare [event sounds](../Motion/foley/README.md) with the hands and machinery before and after a pause. Keep ambient playback and the separate street films unchanged.

## Stage 11 implementation

Trace a gift on three streets using the [encounter review](../Motion/stories/README.md). Follow the hand when the two walkers take different numbers of steps. Verify both people are holding the same object at the transfer. Check silhouettes against active duties, doorways against the timbers, the passenger skiff against the family register and all layers against the saved tick. Leave the existing one-source ambience intact.

## Stage 10 implementation

Review the [cart and carpenter](../Motion/cart/README.md) against the changing ground scale and masks on all three streets. Check the loose pin at the wheel and the repaired wheel under load. The [seven work sequences](../Motion/production/README.md) share the family rig. Preserve supporting feet, hand contact, resting poses, ribbons and clip cadence. Reuse the single market sound mix. The [review film](../Mac/Tests/Economy.md) follows the work in close-up.

## Stage 09 implementation

The [seasonal layers](../Motion/seasons/README.md) share the three original films and the saved clock. The market movie carries the one stereo output. On its audio processing tap, crossfade morning birds and workshop sounds to dusk water with the same three splash times. Use two separately adjustable insect tracks. Memory-map the 48 kHz stereo PCM16 files on demand. Test unsupported inputs, rollover, mute, paused callbacks and the return to dawn. The separate player-node approach below remains a proposed comparison if more independent cues are needed.

## Native playback contract

One agent owns one mixer across displays. Start silent until explicitly enabled for the surface. Store master level and per-surface opt-in. A handoff between eligible views keeps the current sample position. Headphone removal or an unexpected output change stops playback pending a new choice.

Decode only the active bed. Schedule PCM using [AVAudioPlayerNode looping](https://developer.apple.com/documentation/avfaudio/avaudioplayernodebufferoptions/loops). For the 45-second stereo study, budget about 16.5 MiB per decoded Float32 buffer at 48 kHz. Trial a two-second equal-power crossfade at dusk. Keep the second buffer only through the transition.

On ordinary return, cancel cue scheduling, fade out within 750 ms, [stop player nodes](https://developer.apple.com/documentation/avfaudio/avaudioplayernode/stop%28%29) and [stop the engine](https://developer.apple.com/documentation/avfaudio/avaudioengine/stop%28%29). Cut immediately on dismissal, sleep or lost permission. Tag callbacks with a generation so a cancelled buffer cannot restart the engine. Apply the [shared governor](03-idle-and-energy.md) even during a fade.

Test headphones and laptop speakers over 20 loop boundaries, both day transitions and rapid switching. Check for a click, a familiar call repeating too soon, doubled playback and unexpected output after reconnection. Inspect callbacks during ten resting minutes. A muted mixer still doing work fails.
