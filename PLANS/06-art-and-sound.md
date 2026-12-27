# 06 · The market square in ink and sound

[Listen to the study](../Stillwick.html) locally. [Asset notes](../ASSETS/README.md) record the source of the drawing and both edits.

## Draw the streets first

Use the [market illustration](../ASSETS/market.png) as the composition guide. Build a landscape master for 16∶10 and extend its edges for 16∶9. Preserve the sightline from the well to the hill. Give the road more space than the roofs. Keep the butcher on the left and the forge on the right. The bakery and fruit stalls frame a second, smaller square. Behind them a bridge leads to the treehouse, with terraces receding into pale blue ink. Trees punctuate the streets. Leave the centre open for a procession.

[Hidden Folks](https://hiddenfolks.com/press/hidden-folks-1) describes assembling hand-drawn elements into layered scenes. For Stillwick, commission clean plates without painted-in people, then draw separate residents, hats, tools and shadows. Preserve the line weight, broken hatching and muted terracotta washes. Draw dusk window masks so the upstairs lamp can glow independently.

| Layer | Work and checks |
| --- | --- |
| Sky, aqueduct, rooflines | Cache into a few tiles. Use progressively lighter ink with distance. |
| Streets and steps | Author routes and depth anchors. Test feet against cobbles at the well, the bridge and the narrow lane. |
| Residents and stock | Sort by foot position within each elevation. Hide the legs behind stalls. Anchor a carried basket to the same hand through a turn. |
| Occluders and lights | Split awnings, bridge rails, branches and window light into masks. Check walkers both above and below the bridge. |

Batch nearby animation frames into [texture atlases](https://developer.apple.com/documentation/spritekit/maximizing-texture-performance?language=objc) for the Metal renderer. A 4096 × 4096 RGBA8 texture alone takes 64 MiB before mipmaps. Measure decoded memory and render targets together. Share repeated props and reuse a single palette across day phases. Stop submitting frames when still.

Every walk, lift and hammer stroke needs an exit pose. Give a worker a safe grip before a pause. A child can sit on a step and a porter can stand with both feet planted. Test interruptions at every frame in both directions. Resume with the original load, destination and lead foot.

## Sound direction

Listen for the distance between calls. Leave room for the viewer's own surroundings. Avoid voices, crowds, music, regular bell chimes and sudden close-up sounds.

| Village moment | Mix |
| --- | --- |
| Dawn | Morning birds from the roof garden over water. Leave a gap after each phrase. |
| Trading hours | Lower the birds. Trial a soft wheel or shutter once when its visible cause occurs. Skip repetitive hammer blows. |
| Dusk and night | Fade towards the quieter water recording. At night leave stretches of almost complete silence. |
| Wedding or funeral | Let changes in the ordinary ambience carry the moment. No fanfare or musical cue. |

The preview offers two fixed 45-second mixes. For native playback, test separate continuous beds and a small set of individual bird calls. [Soundscape](https://github.com/ddanilov/soundscape) offers a precedent for crossfading continuous sound and spacing intermittent events. Start with 18–55 seconds between bird groups, avoid the last three variants and cancel pending sounds when their context expires. Never stack extra birds on the existing Morning mix.

## Native playback contract

One agent owns one mixer across displays. Start silent until explicitly enabled for the surface. Store master level and per-surface opt-in. A handoff between eligible views keeps the current sample position. Headphone removal or an unexpected output change stops playback pending a new choice.

Decode only the active bed. Schedule PCM using [AVAudioPlayerNode looping](https://developer.apple.com/documentation/avfaudio/avaudioplayernodebufferoptions/loops). For the 45-second stereo study, budget about 16.5 MiB per decoded Float32 buffer at 48 kHz. Trial a two-second equal-power crossfade at dusk. Keep the second buffer only through the transition.

On ordinary return, cancel cue scheduling, fade out within 750 ms, [stop player nodes](https://developer.apple.com/documentation/avfaudio/avaudioplayernode/stop%28%29) and [stop the engine](https://developer.apple.com/documentation/avfaudio/avaudioengine/stop%28%29). Cut immediately on dismissal, sleep or lost permission. Tag callbacks with a generation so a cancelled buffer cannot restart the engine. Apply the [shared governor](03-idle-and-energy.md) even during a fade.

Test headphones and laptop speakers over 20 loop boundaries, both day transitions and rapid switching. Check for a click, a familiar call repeating too soon, doubled playback and unexpected output after reconnection. Inspect callbacks during ten resting minutes. A muted mixer still doing work fails.
