# Stage 14 · Testing local planning

[Planner](../Village/Foresight.md) · [Meter](../Saver/Feed.md) · [Mac instructions](../../MAC.md)

These measurements describe the [Stage 14 checkpoint](https://github.com/rob-linton/Stillwick-release/commit/1d2f26abdcc17f21183a53fb2fe0ad7ab4b998e7). Use that revision to reproduce its search limits and decision policy. The [Stage 15 experiments](Minds.md) use a longer horizon and personal assessments.

## Reproduce the comparison

On external power, from the repository root, run the short review with `bash Mac/review-stage14.sh`. To repeat the longer experiment use `bash Mac/review-stage14.sh 30`. The optional second argument is a standalone village JSON snapshot. Use a private copy. The review loads a value into memory and never opens the playing village, ledger or a display.

[ForecastReplay](Stage14/ForecastReplay.swift) starts both arms with the same state, two streets and Generations. It uses seed 71 unless supplied a snapshot. It advances half an hour at a time, bypassing host admission, playback delays and the rolling minute cap. Both arms use the existing rankers. Only the planning arm simulates consequences. At each planned choice, count a change if either winning label differs from the direct rank on that same state. As soon as a choice changes, later menus may differ between arms. Fixed round counts are replayable. A timed search can finish different numbers of rounds under different loads.

## Local measurements

On 31 December 2026 on an Apple M3 Pro, macOS 27.3.1 (26C91), external power, optimised arm64 build, the 30-day run produced the following results. Other test builds ran during the experiment.

| Measurement | Direct ranking | With planning |
| --- | ---: | ---: |
| Decisions with a winner | 132 | 139 |
| Complete paths compared | 0 | 184,132 |
| Decisions that changed from the direct ranking in the same state | — | 17 |
| Emergency portions served | 16 | 14 |
| Sum of household shortfalls at 19:30 | 90 | 84 |
| Different kinds of completed social encounters | 11 | 11 |
| Sharing provisions | 21 | 28 |
| Outings with a child | 9 | 4 |

The evening shortfall counts how many portions households would need to have one per member before shopping. It does not count missed meals. A preference for sharing can crowd out other encounters. This run preserved all eleven observed kinds but changed their frequency. It cannot establish a general improvement across seeds or whether viewers recognise the difference.

Median elapsed planning time was 548.57 ms and the 95th percentile was 550.07 ms. The accelerated two-arm command took 72.19 s wall time, 283.44 s user CPU time and 1.63 s system CPU time with 8,585,216 bytes maximum resident set size according to `/usr/bin/time -l`. Those figures describe the standalone simulation without any artwork, decoding, playback, idle intervals or animation. They cannot predict sustained CPU use, energy cost or total memory for the installed pair.

## Correctness and presentation

- [ForecastTests](Stage14/ForecastTests.swift) exercises all seven decision times in one, two and three street layouts. It compares serial and concurrent scores through their winning labels and path counts, rejects incomplete rounds, checks repeated decision signals and compares the two timelines after settlement. All 21 windows passed.
- [PlanningRelay](Stage14/PlanningRelay.swift) starts a second process on a private channel and ledger, with admission forced on. In one run the owner and projection agreed on 888 futures, 550,054 µs and the saved 07:00 plan. The main loop returned 32 times during the search. This checks responsiveness of the test loop. It does not measure frame pacing.
- [FeedPlanning](Stage13/FeedPlanning.swift) checks admission, cancellation, the actual worker, measured packets and two journal rows. One offscreen tea preview compared 1,230 futures in 550.09 ms. Bea chose Otto and her affinity for him rose from 7 to 14. The 1728 × 1117 and 3440 × 1440 galleries use the same accepted reading. Generate the gallery with [the existing review](Places.md) after rebuilding the pair.
- [Mac/test.sh](../test.sh) includes the forecast, handoff and presentation checks. The local stage run used the relevant suites, including desktop policy, layout, clock, saver loading, overlay controls, invitations, mutual aid, social visits, post, projects and the journal. The isolated app and saver passed strict ad hoc signature checks.

## Installed pair on 31 December 2026

On the same M3 Pro, the installed companion resumed the existing format 8 village in Generations on AC. A full saver launch without logout ran Skygarden at 1728 × 1117 and East at 3440 × 1440. The final run showed the welcome scroll, one meter and the two journal rows on Skygarden alone. Core Audio reported the saver using the built-in speakers. Both video queues reported advancing frames with zero drops in the sampled intervals. Two earlier launches ended before a decision.

At the afternoon decision the owner confirmed a choice and reported 1,536 complete paths in 524.95 ms on the same renewal. The saved village had a pending social choice. These checks establish a live handoff. They do not measure subjective audio quality or frame timing beyond those samples.

## Still to measure

Repeat the hot corner handoff, return to work and battery transitions. Record sustained energy, frame timing and thermal recovery on target Macs, including the Air. Test other villages and seeds for disproportionate changes in the frequency of specific encounters.
