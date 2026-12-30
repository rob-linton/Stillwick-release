# Stage 07 · Memory and playback checks

30 December 2026. Local Apple M3 Pro MacBook Pro with 36 GB, macOS 27.3.1 (26C91), on external power. Stage 07 branches from the Stage 06 merge `e582abe`. Tests used isolated bundles and private village directories. The installed Stage 06 pair and active village stayed in place.

## Reproduce the review

Build a matching pair from this branch in a separate checkout or quit the current app before rebuilding. The [upgrade notes](../../MAC.md) explain the one-way save change. The two preview commands below require FFmpeg. Install the [Motion dependencies](../../Motion/README.md) for the drawing checks.

```sh
bash Mac/build.sh
bash Mac/test.sh
(cd Motion && npm test)
bash Mac/review-social.sh
bash Mac/review-social.sh "$PWD/Build/Stillwick.app" 3
```

[ReviewSocial](Stage06/ReviewSocial.swift) chooses four encounters on day two of seed 71. The [review](../review-social.sh) writes to `Build/Stage07/Review`. Each run replaces the previous review. The default district is the market and East. Use 0 for the market, 2 for the market and West or 3 for all three. The 64-second movie cuts to the river walk, lesson, tea and gift at 16-second intervals. It uses native layers over 960 × 540 crops from the moving street films, sampled at 30 fps. Each clip uses the existing stereo market ambience at its midpoint gain with fades. The review checks the model directly to reproduce the evening. It bypasses desktop idle eligibility.

Compare `rules.jpg` with `tea.jpg`. The same table at the same tick has the post carrier under the usual rules and the baker with the on-device model. No schedule or stock is changed for the camera. A full decode checked 1,920 H.264 frames and the stereo AAC stream.

## Replays and decisions

- [HistoryTests](Stage07/HistoryTests.swift) replayed seven days on all three streets. Six oven lessons, three gifts, seven visits to tea and one flour delay. Restoring one tick before, at and one tick after each of 168 settlements gave the same village and receipts as uninterrupted play. The tests check the later fruit errand, workshop memories, expiry, per-person limits, unavailable gifts and damaged inputs.
- A separate migration check compiled the actual Stage 06 writer at `2af473c`. It wrote 504 SQLite villages on day three using district masks 0, 1, 2, 3, 5, 6 and 7 and seed 71 plus the mask. For every hour it saved at offsets 899, 900 and 901 ticks. Stage 07 restored each with its original tick and empty personal history, advanced 48 half hours and reopened the identical result. A separate copy of an existing Stage 06 save also advanced one day and reopened with 29 accounts. The new loader rejects existing history mislabelled as version 2.
- [DecisionTests](Stage07/DecisionTests.swift) cover permission boundaries, a paused clock, cancellation, non-unique scores, invalid labels, late results, changed inputs and repeated or delayed signals. [InvitationRelayTests](Stage07/InvitationRelayTests.swift) launched a second process on a private channel. The owner alone chose the baker. The projection, dismissed owner and reopened database agreed through the visit. The test supplies eligibility to isolate transport.
- [GuestComparison](Stage07/GuestComparison.swift) compared 32 villages over fourteen evenings each. At 18:30 it copied the same history for both choices. Only the branch with the model and normal fallback continued into the next day. Of 448 decisions, 62 tied and used the rules. The guest changed in 238. Of 416 opportunities for a consecutive visit, 22 repeated the previous guest, against 137 under the rule for those same histories. Visits totalled 96 for the baker, 39 for the elder, 205 for the post carrier, 22 for the fisher and 86 for the fruit seller. The post carrier remains a frequent guest. These counts assume eligibility at every decision.
- The [separate training trial](../Tools/TeaTraining/README.md) matched 138 of 144 authored choices against 80 expected for the usual rule. It checked 21,888 permutations. Median five-guest selection took 10.25 microseconds on first use and 2.041 microseconds warm, excluding scheduling, retrieval, saving and drawing. Both comparisons leave viewer preference and the benefit over a richer hand-written rule open.

## Drawing and playback

The [drawing checks](../../Motion/neighbours/README.md) compared 2,992 existing scheduled frames, 1,152 social frames and 936 seated frames against regenerated pixels. [NeighbourSocial](Stage06/NeighbourSocial.swift) exercised eleven moving and resting samples, including coordinated walking, palm contact, one loaf, a paired table, grip positions, resizing and removing a view. Neighbour page demand peaked at 148,086,144 bytes in the half-second sample sweep. This is the requested artwork, excluding other process costs. Each locally signed bundle contains 5,541 lossless resting cells in 209,778,625 bytes and occupies about 860 MiB on disk.

```sh
bash Mac/test-live.sh --motion-pixels
bash Mac/test-live.sh --village
bash Mac/test-live.sh --social
```

Metal comparisons matched all sampled smith and cat pixels. In 171 apprentice samples, compact drawings differed by at most 3 of 255 in any channel. This matches the [previous measurements](Neighbourhood.md). The morning and evening checks use two muted offscreen views at 1728 × 1117 and 3440 × 1440. The evening check uses the real motion power guard and supplies the idle permit to reach a specific visit. The samples include the probe and were collected during development, with other compilation and tests on the Mac.

| Sample | Active median footprint | Lifetime peak | CPU as % of one core | Footprint after pause |
| --- | ---: | ---: | ---: | ---: |
| [Stage 06 jobs](Neighbourhood.md), morning | 270.3 MiB | 389.9 MiB | 5.19% | 94.7 MiB |
| Stage 07, morning | 271.3 MiB | 389.8 MiB | 5.22% | 94.4 MiB |
| Stage 07, tea | 343.5 MiB | 493.4 MiB | 4.71% | 107.3 MiB |

The 70.3-second morning run sampled 252 footprints after warm-up. It saw all eight neighbours moving, 29 float positions, six catch heights and work drawings for the post carrier, fruit seller and baker. The 4.23-second hold used 0.0026 CPU seconds with 15 interrupt wakeups and zero package idle wakeups. Detaching left 76.2 MiB.

The evening run sampled 207 footprints and saw 14 distinct seated cells for each participant. The table was visible and both movies resumed on their original queues. Tick 67,523 held for 8.53 seconds, using 0.0031 CPU seconds with 21 interrupt wakeups and zero package idle wakeups. The village then advanced to tick 67,803 and matched uninterrupted simulation. A previous morning sample measured 277.6 MiB and the preceding evening run measured 343.6 MiB. Treat small differences between runs as noise.

This evidence covers local builds, separate host loading, replay, rendering and short offscreen runs. Two-view active memory exceeds the provisional 250 MiB target for the single-display Air trial. The [release checks](../../PLANS/07-delivery.md) still need real installed Stage 07 playback, viewer judgement, longer energy measurements, display sleep, battery, the 8 GB Air and Mac mini. CPU samples and package wakeups alone cannot establish power draw.
