# Stage 22 · A village that learns to compromise

[Priorities and memory](../Village/Beliefs.md) · [Amendments](../Village/Compromise.md) · [Community](../App/Community.md) · [Street meetings](../Scenes/Encounters.md) · [Controlled comparisons](Research.md)

## Rebuild and inspect

Use a separate checkout if the active companion lives under `Build`. Follow the [Apple silicon and asset setup](../../REBUILD.md), record `git rev-parse HEAD` and start at the repository root. The default checks use disposable villages. No part of this recipe needs an installation, system settings change, real player save or running saver.

```sh
bash Mac/build.sh
bash Mac/test.sh --bundles-only
bash Mac/Tests/Stage22/check.sh --long
bash Mac/Tests/Stage22/Community.sh "$PWD/Build/Stillwick.saver"
bash Mac/Tests/Stage22/Encounter.sh "$PWD/Build/Stillwick.app"
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --compromise --verify --json > Build/Stage22/study.json
```

[Encounter.sh](Stage22/Encounter.sh) uses the [documented FFmpeg setup](../Scenes/Encounters.md) for four silent 960 × 540 review films. Add `--stills` after the app path to skip encoding. The tests cover exchange timing, the original appointment, pause, release and resident hands. Inspect `Build/Stage22/Encounters` and `Build/Stage22/Community`. The [community guide](../App/Community.md) identifies sample readings and real worker outputs. The ordinary `bash Mac/test.sh` includes shorter negotiation, learning and journal checks along with historical regressions.

To check the welcome scroll against the posters at both aspect ratios, use the actual saver resource.

```sh
d="$PWD/Build/Stage22"
mkdir -p "$d"
xcrun swiftc -parse-as-library Mac/{Saver/VillageScroll,Tools/PreviewScroll}.swift -o "$d/PreviewScroll"
"$d/PreviewScroll" Motion/sky.jpg "$d/ScrollMarket.png" 1728 1117 "$PWD/Build/Stillwick.saver"
"$d/PreviewScroll" Motion/West.jpg "$d/ScrollWest.png" 3440 1440 "$PWD/Build/Stillwick.saver"
```

## Verify an existing village on a copy

Follow [backup and restore](../Recovery/README.md) before changing a live installation. Keep the format 15 copy and both Stage 21 bundles for reversal. Set `snapshot` to the absolute path of the private backup directory. This path, the database and the preference exports stay outside Git.

```sh
bash Mac/Recovery/village.sh verify "$snapshot"
STILLWICK_STAGE21_SNAPSHOT="$snapshot" bash Mac/Tests/Stage22/check.sh --long
bash Mac/Recovery/village.sh verify "$snapshot"
```

[MigrationTests](Stage17/MigrationTests.swift) opens a disposable copy, compares all old fields, and allows only the format and council mode to change at upgrade. The next watched settlement creates profiles. Pre-existing votes, terms and forecasts survive. An older build requires restoration of its matching save and both binaries.

## Check the Metal grid and the language model

Install the [pinned local MLX environment and weights](../Language/README.md) first. Run on external power at nominal temperature with the other Stillwick worker inactive. The optional model command runs the independent grid check first. To test only the grid use the Python command below. Its [integer reference](Stage22/stress_test.py) enumerates the levels without MLX, checks a quiet control and rejects malformed inputs.

```sh
"$HOME/Library/Application Support/StillwickModels/mlx/bin/python" -I -B Mac/Tests/Stage22/stress_test.py
d="$PWD/Build/Stage22"
mkdir -p "$d"
for age in 0 1; do
    STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py" \
    STILLWICK_TEST_LLM=14 STILLWICK_MATURE_COUNCIL="$age" \
    STILLWICK_COUNCIL_PROOF="$d/trial-$age.json" bash Mac/Tests/Stage22/check.sh --model-only
done
bash Mac/Tests/Stage22/Community.sh "$PWD/Build/Stillwick.saver" "$d/trial-0.json"
```

The [shared worker trial](Stage21/PolicyTrial.swift) uses the Stage 22 engine when compiled with `STILLWICK_COMPROMISE`. Seed 71 runs in Generations on Market and East. The second run starts after twelve watched dates under ordinary resident rules. Each run selects six successive eligible policy comparisons. It never forces an option. The companion must accept each response before a second copy 120 ticks ahead checks the same decision. The test follows the village under its own rules for six more dates. The gallery can follow an adopted rule through day fourteen. Use `trial-1.json` instead to inspect the older village.

Keep the same worker and rolling headroom as the app. It can use up to 54 seconds per minute at low load and 12.5 seconds per available slot. Heat, load, lost power and missed deadlines can stop the test. Give competing builds time to settle. Decisions and timings vary with context and available decode time. Count stress cases once per alternative, across all horizons together. The case count, decode throughput, rolling occupied time and the separate Metal goal batch measure different work.

## Observations on 1 January 2027

Apple M3 Pro, 36 GiB, 12 CPU cores, macOS 27.3.1 build 26C91, Apple Swift 6.2. The trial used the local four-bit Qwen3 14B and MLX Metal. These are development results on one machine.

- Both ad hoc signatures and bundle checks passed, including media, resident artwork, reversed and three-display layouts, pause and recovery, saver preview, delayed callbacks and the packed scroll. The 1728 × 1117 and 3440 × 1440 previews were inspected offscreen.
- The format 15 upgrade matched the original copy, then ran 30 commits and reloads with 1,426 indexed choices. The largest sampled save was 173,903 bytes against a 262,144-byte ceiling. The original backup verified again.
- [Council tests](Stage22/CompromiseTests.swift) covered 36 fixed and 500 changing-layout dates. The 500-date run recorded 101 amendment offers, 92 accepted, 84 amended rules enacted and 83 reviewed. [All four conditions](../Village/Compromise.md) occurred. This run used resident rules.
- The [90-date decision test](Stage22/LearningTests.swift) applied 819 prepared replies, exercised 29 menu choices on copies and followed the first measured amended rule out to 14 days. The longest encoded receipt was 1,340 characters. It checked nine 14-day studies, invalid evidence, delayed projection, saved state and 141 points of agreement between the original three-day tracker and the extended record.
- A 60-date review found 4 debates, 9 amendments, 11 evidence meetings and 8 lessons. The journal replay covered 92 council choices over 20 dates. The [twelve-arm comparison](Research.md#stage-22--can-a-compromise-help) reproduced 36 paired runs after daily reloads. Closures rose on one seed and fell on two.
- The exhaustive grid and independent reference agreed on all three cumulative readings at 1,048,576 stress cases. The two-path Metal fixture took 0.07 seconds in one run with 124 MiB peak MLX allocation. Those figures exclude the language model and scalar check.

### One real negotiation

Ida proposed rotating orders between streets. Aya asked her to prioritise closed sites. Ida accepted and reopened voting. Silas, Flora and Theo backed the revised proposal. Six applied model decisions covered 16 paths and 16,777,216 matched cases. The worker logged 4,145 input and 295 generated tokens, 67,922 ms of total reported request time, 12.3 to 14.0 decode tokens per second and 8,507 MiB peak MLX allocation. The six requests spanned a longer wall interval because of model loading and rolling headroom.

The final ballot forecast 176.5 closed site-hours and five completed jobs with ordinary rules, compared with zero and eight with the amendment. The follow-up under resident rules observed zero and eight after fourteen watched days. That is one realised trajectory. The alternative was simulated. The record cannot establish how many hours the law saved. Inspect `LocalTrial.png`, `LocalForecast14.png`, `LocalPolicy.png` and `LocalFollowup.png` in the gallery.

### A later council

During one repeat while other builds were running, the power and load guard stopped the worker after three choices. No partial trial was counted. When the load subsided a fresh run with the signed app’s packaged script completed six decisions after the twelve-day warm-up. Otto proposed ending the amended rotation rule. Aya, Taro and Louis supported repeal. Nora opposed it. Jules later proposed protecting household savings. The worker compared 14 paths with 14,680,064 matched cases, processed 4,631 input and 280 generated tokens and recorded 70,142 ms, 12.3 to 13.7 tokens per second and 8,545 MiB peak MLX allocation. The last proposal did not yield an enacted rule with that forecast. No fourteen-day observation is attributed to it.

### Scope

The checks used isolated worlds, test hosts and offscreen artwork. They leave installation, a physical two-display saver run with sound, sustained power, thermal soak, and lower-memory Mac performance for separate verification.

### Subsequent installation on 1 January 2027

The signed pair from [`59c6322`](https://github.com/rob-linton/Stillwick-release/commit/59c6322e66842406a1fa7056c5f9f465c2aa6d19) ran on the M3 Pro after a fresh backup. The final pre-upgrade copy matched field for field and passed 30 saves and reloads with 1,435 fixture choices. The installed companion resumed the same Generations village in format 16. The native saver reported Skygarden at 1728 × 1117 and East at 3440 × 1440. Both reported advancing frames and a visible AI meter. Skygarden started a shared stereo 48 kHz audio queue with advancing timestamps. The owner accepted a Qwen3 14B overnight reflection. macOS dismissed the saver after about 27 seconds of playback. This short check did not reach daylight debate or establish sustained energy use.
