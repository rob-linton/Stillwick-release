# Stage 19 · A village that adapts

[Agreements](../Village/Negotiation.md) · [Learning](../Village/Learning.md) · [Street performances](../Scenes/Cooperation.md) · [Village research](Research.md) · [Clean checkout](../../REBUILD.md)

## Rebuild the experiment

Run from the repository root on an Apple silicon Mac with the tools and checked-out LFS assets in the rebuild guide. The ordinary tests use generated villages and a test process for the scheduler. No model, personal history or installation of the app or saver is required.

```sh
bash Mac/build.sh
bash Mac/test.sh --bundles-only
bash Mac/Tests/Stage17/check.sh
bash Mac/Tests/Stage18/check.sh --long
bash Mac/Tests/Stage19/check.sh --long
bash Mac/Tests/Stage19/review.sh "$PWD/Build/Stillwick.app"
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --verify
bash Mac/Research/run.sh --days 500 --seeds 71 --verify
```

The [review](Stage19/review.sh) needs FFmpeg. It renders three silent 16-second clips under `Build/Stage19/Animation`. These follow real appointments on a scripted seed. [Recreate the journal and overlays](../Saver/Feed.md#replay-offscreen) for the larger street and laptop. Keep generated evidence under Build. To test a real upgrade, substitute an absolute path to a verified Stage 18 [backup directory](../Recovery/README.md).

```sh
STILLWICK_STAGE18_SNAPSHOT="/path/to/backup" bash Mac/Tests/Stage19/check.sh
```

The migration test verifies the archive, copies its database to a temporary directory, compares all existing JSON fields and allows only the new schema number and empty additions. It changes the visible district daily for 30 days of commits and reloads and compares the source bytes again. The ordinary suite synthesises an earlier unanswered invitation as well. The first format 13 write is a one-way change. To roll back use the matching older bundles and restore the original backup.

## What counts as a decision

One owner holds the queue. The scheduler checks power before preparing or committing work. Scheduled appointments take priority. Once an answer lands, regenerate the candidates from the changed village. Give a blocked commitment or outstanding reply priority over a speculative new approach. A failure cannot repeatedly consume the same opportunity.

A free half hour lasts 15 seconds. At most three **different** people can answer in that interval. After an accepted decision, preparation of the next one can start after half a second. Publication must wait for at least 121 ticks of separation. Retain the last 48 decisions, reserving a position for the incoming answer when ranking. This makes a full history replayable as its oldest row leaves. Without this reservation a previous household review could disappear during validation and promote a different question after the answer had been chosen.

Record the exact menu and agreement ID for negotiations. The companion and [read-only saver](../Transport/Reflection.md) reconstruct and verify each response. The [journal](../App/Journal.md) shows the selected goal, other available actions, stated obstacle, changes, outcome and any learning still on record. It never reconstructs a private draft. Public speech has its own prompt and a [check against the selected activity](../Village/DialogueGrounding.swift). A missing or unsuitable line leaves the typed decision intact.

## Local inference and GPU comparison

For the model tests connect external power, allow motion and let other heavy work finish. Use the pinned [MLX environment and checkpoints](../Language/README.md). Install one selected size at a time if preferred. Both models can share the same environment. Keep a matching companion and saver together. The following tests use a disposable village. They skip the live idle wait.

```sh
bash Mac/Language/setup.sh 14
bash Mac/Language/setup.sh 8
export STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py"
STILLWICK_TEST_GPU=1 bash Mac/Tests/Stage19/check.sh
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage19/check.sh
STILLWICK_TEST_LLM=8 bash Mac/Tests/Stage19/check.sh
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage18/check.sh
STILLWICK_TEST_LLM=14 STILLWICK_SOCIAL_NIGHT=1 bash Mac/Tests/Stage18/check.sh
bash Mac/Research/run.sh --mlx 14 --days 2 --seeds 71 --requests 2 --json
```

[AgreementTrial](Stage19/AgreementTrial.swift) advances a controlled three-street Generations fixture. At each of five negotiation menus it branches a fresh copy for the model. Each result must pass the real checks and agree with a second projection two seconds ahead. Scripted intervening choices ensure both models face identical situations, regardless of earlier answers. These are independent observations. The choices do not form a conversation between the two models.

The [scenario oracle](Stage19/forecast_test.py) enumerates the full grid independently of the MLX implementation. A missing or cancelled option has no score. Test 25 combinations of household reserves, with the same actions in both orders. See [the stress grid](../Language/README.md#between-appointments) for the assumptions. The private forecast is advice. Payment, inventory, consent and the real timetable remain the simulation’s responsibility.

The largest eligible automatic selection remains the pinned Qwen3 14B 4-bit model. The MLX Community lists about 17.2 GB for [Qwen3 30B A3B 4-bit](https://huggingface.co/mlx-community/Qwen3-30B-A3B-4bit) and 18.4 GB for [Qwen3 32B 4-bit](https://huggingface.co/mlx-community/Qwen3-32B-4bit). These are published checkpoint sizes. Neither was installed or timed. On the 36 GiB test Mac, existing swap use exceeded 7 GiB during development. An extra large checkpoint needs a separate resident-memory and sustained playback trial with both displays before changing the automatic selection. There is no additional checkpoint dependency in this release.

## Observations on the development Mac

Testing used an M3 Pro with 36 GiB of unified memory, macOS 27.3.1 and separate build directories. The following results are observations on that configuration.

- The format 12 backup passed the read-only comparison and all 30 daily round trips with 1,439 fixture decisions. The largest daily snapshot was 115,724 bytes.
- The 160-day negotiation run completed 112 revised agreements, including 17 greetings, 30 paid deliveries and 28 voluntary substitutions. It recorded 63 cancellations and 314 accepted apologies. The peak daily snapshot was 122,855 bytes under the 262,144-byte limit. These counts depend on the test policy.
- [Four policies](Research.md) matched uninterrupted simulation against daily reloads across 500 watched days on seed 71. The shorter three-seed study tested scarcity, extra decisions, changed preferences and the effect of differing menus. Random cancellations make the outcome counts unsuitable for inferring that bargaining improves reliability.
- An accelerated mock worker demonstrated three decisions in one slot, duplicate suppression, independent consent and agreement between early and late projections. Actual throughput depends on the Mac and the available window.
- MLX and the independent scalar calculation agreed on all 25 reserve combinations in both menu orders. Separate seasonal GPU tests matched their CPU results.

### Timing the owner

The [minute trial](Stage18/SocietyTrial.swift) warmed Qwen3 14B, then sampled the actual planner at 425 ms intervals on a two-street fixture. It used seed 71 in Generations, starting at 07:00 and 21:00 respectively. Other builds ran during these measurements. Changes to wording checks for negotiated food and time changes were tested separately below. The two timed minutes did not encounter those stances.

| Sample | Completed requests | Generated tokens | Decode range | Fraction in requests | MLX peak |
| --- | ---: | ---: | ---: | ---: | ---: |
| Morning | 4 | 336 | 12.6–14.0 tokens/s | 72% | 8,363 MiB |
| Night | 4 | 339 | 11.0–12.8 tokens/s | 78% | 8,363 MiB |

Otto proposed a walk. Taro accepted it with an independent request. The simulation then advanced until their appointment settled as kept. All four night decisions concerned the weight of a memory, with no speech or new meetings. A repeat can differ with the available inference time.

The meter counts wall time inside requests over the previous minute, including input processing, constrained choices and the separate public turn. It excludes initial model loading. MLX peak describes allocations in the helper. Neither number measures whole-device GPU utilisation, total memory pressure or energy consumption. The 54-second rolling ceiling also covers scheduled planning attempts, including unsuccessful work. Both samples fell short of the experimental 80–90% inference target. The owner leaves time for acknowledgement, declines windows too short for a useful request and performs no dummy work to raise the reading.

To regenerate the two-screen journal and meter evidence from a measured daytime minute, choose an unused filename. Run the [offscreen replay](../Saver/Feed.md#replay-offscreen) in the same shell after these commands.

```sh
mkdir -p Build/Stage19
export STILLWICK_SOCIAL_PROOF="$PWD/Build/Stage19/daytime.json"
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage18/check.sh
export STILLWICK_LANGUAGE_PROOF="$STILLWICK_SOCIAL_PROOF"
unset STILLWICK_SOCIAL_PROOF
```

Use a separate name for each recording. The recorded simulated village, measured packets and accepted public choices are local evidence. Keep these files out of Git. Real user archives are never inputs to this recorder.

### Matched choices on the two local models

The first trials exposed three misleading public sentences. One used the sponsor as the food recipient, another described a loan and a third added gardening to a simple acceptance. The updated public directions distinguish the recipient, and the [speech checks](../Village/DialogueGrounding.swift) reject loan terms, prepayment and unrelated content in a bare acceptance. [Regression tests](Stage19/AdaptationTests.swift) exercise the original failures. These English checks can suppress a reasonable sentence or miss a new kind of contradiction. Neither a quotation nor its absence changes the underlying action.

The following runs used the same five seed-71 snapshots. Both models completed all five checks, including replay on a projection 120 ticks ahead. The time column sums request durations, excluding model startup and waits for budget. The runs were sequential with some compilation on the same Mac. A single trial cannot rank the models for quality or sustained energy use.

| Model | Load | Five requests | Tokens | Decode range | MLX peak | Public lines |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Qwen3 14B 4-bit | 3.661 s | 56.006 s | 378 | 13.4–13.8 tokens/s | 8,466 MiB | 3 |
| Qwen3 8B 4-bit | 2.422 s | 35.042 s | 407 | 15.8–26.5 tokens/s | 5,000 MiB | 3 |

| Fixture tick and question | 14B | 8B |
| --- | --- | --- |
| 1,800 · A visit was delayed | Shorten to a greeting | Change time |
| 1,921 · Accept a proposed new time? | Agree | Agree |
| 9,000 · A food delivery was delayed | Ask another supplier | Change time |
| 9,121 · Would you bring your spare food? | Volunteer | Volunteer |
| 9,900 · Accept a request for one coin? | Pay on delivery | Pay on delivery |

In the final 14B fee case the generated line was “I’ll give you one coin when you bring the food.” In the 8B fee case the typed answer survived without a line. The helper and fee cases branch from independent snapshots. A household that volunteered in one case did not subsequently change its terms in the same transaction.

## Installed check, 31 December 2026

On the M3 Pro (36 GiB, macOS 27.3.1, external power) the signed pair from [`8427d14`](https://github.com/rob-linton/Stillwick-release/commit/8427d14124e06f30c230d2d9dca74ea26f5fc201) opened the existing Generations village after a verified format 12 backup and a trial upgrade on a copy. The owner retained the village identity and advanced the format 13 save. The first ScreenSaverEngine launch ended before playback. A second launch without logout ran for about a minute. Skygarden (1728 × 1117) and East (3440 × 1440) both presented frames across a loop. Sampled Core Media intervals reported zero drops. One audio queue advanced on Skygarden. Both meters appeared and the journal stayed on Skygarden.

One local Qwen3 14B worker completed overnight reviews. A confirmed request used 360 input and 92 output tokens in 12.018 seconds at 13.1 decode tokens/s. Three memory decisions were saved. The saver was dismissed near dawn before a live negotiation. This check leaves the third physical screen, longer negotiation runs, sustained power and the baseline hardware matrix open.
