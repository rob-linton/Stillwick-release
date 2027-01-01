# Stage 21 · A village that governs itself

[Council and policy rules](../Village/Council.md) · [On-device decisions](../Language/README.md) · [Assemblies](../Scenes/Assembly.md) · [Community journal](../App/Community.md) · [Matched villages](Research.md) · [Rebuild](../../REBUILD.md)

## Repeat from a checkout

Use the Apple silicon toolchain and assets in the rebuild guide. Use a separate checkout if the running companion lives under `Build`. Start at the repository root. The ordinary trials use disposable villages and scripted decisions or resident rules. They leave the installed village and its preferences alone.

```sh
bash Mac/build.sh
bash Mac/test.sh --bundles-only
bash Mac/Tests/Stage21/check.sh --long
bash Mac/Tests/Stage21/Community.sh "$PWD/Build/Stillwick.saver"
bash Mac/Tests/Stage21/Assembly.sh "$PWD/Build/Stillwick.app"
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --governance --verify --json
```

The [decision trial](Stage21/DecisionTests.swift) checks each available response on a separate copy. It checks the ordered choices, actor, revision, argument, replay on a display 120 ticks ahead and rejection of stale, repeated or altered responses. It also checks upgrade defaults and the task label on the live meter. The [council trials](../Village/Council.md#repeat-the-checks) cover elections, dissent, spending, review and succession. The full `bash Mac/test.sh` includes the shorter Stage 21 checks and the earlier suites.

[Community.sh](Stage21/Community.sh) renders journal pages and overlays into `Build/Stage21/Community`. [Assembly.sh](Stage21/Assembly.sh) writes stills and four silent 16-second films under `Build/Stage21/Assembly`. Add `--stills` after the app path to skip FFmpeg. The art and layers are reproducible from the checked-in sources and packed assets. See the [scroll preview](../../MAC.md#the-village-scroll) for the laptop and wide display.

## Rehearse an upgrade

Preserve the previous pair and use the [private backup procedure](../Recovery/README.md) before changing installations. Supply the directory of a verified format 14 backup. Keep it outside Git.

```sh
STILLWICK_STAGE20_SNAPSHOT="/absolute/path/to/backup" bash Mac/Tests/Stage21/check.sh --long
```

The [migration check](Stage17/MigrationTests.swift) compares all existing fields, checks the new empty council ledger and exercises a disposable database across 30 watched days with changing streets. It verifies the original bytes again at the end. Stage 21 uses format 15. After the first write, going back to Stage 20 requires its matching backup and binaries.

## Reproduce the on-device comparison

Follow the [pinned MLX and Qwen instructions](../Language/README.md) on external power. Give the worker headroom and avoid running another model at the same time. The Metal comparison uses the local MLX environment. The optional language trials bypass the idle wait in an isolated process. Power, memory, load, thermal state, time limits and rolling work allowance still apply. Interruption stops the trial. The trial never substitutes scripted answers.

```sh
bash Mac/Language/setup.sh 14
mkdir -p Build/Stage21
export STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py"
STILLWICK_TEST_GPU=1 bash Mac/Tests/Stage21/check.sh
STILLWICK_TEST_LLM=14 STILLWICK_COUNCIL_PROOF="$PWD/Build/Stage21/EarlyTrial.json" \
    bash Mac/Tests/Stage21/check.sh --model-only
STILLWICK_TEST_LLM=14 STILLWICK_MATURE_COUNCIL=1 \
    STILLWICK_COUNCIL_PROOF="$PWD/Build/Stage21/LocalTrial.json" \
    bash Mac/Tests/Stage21/check.sh --model-only
bash Mac/Tests/Stage21/Community.sh "$PWD/Build/Stillwick.saver" "$PWD/Build/Stage21/LocalTrial.json"
```

The [Metal test](Stage21/policy_test.py) independently counts the outcomes of eight levels on each of six axes. It checks malformed inputs, reordered comparisons and cumulative effects. [PolicyTrial.swift](Stage21/PolicyTrial.swift) starts a two-street Generations village with seed 71, once at the start and once after twelve dates under resident rules. Each trial takes the first available policy question each half-hour until six decisions are admitted. The language worker considers the current arrangement alongside the alternatives, including the ordinary queue. Swift projects three days per path and MLX tests 262,144 stresses per path. Each stress is a calculation on daily aggregates. The number of stresses does not count independent simulated villages or measure the likelihood of an outcome.

Each decision must replay through the display packet. The optional JSON records the village after the sixth choice. The trial follows a copy for six more dates to check later reviews. The [trial gallery](Stage21/CommunityTrial.swift) repeats the follow-up from that JSON. It renders LocalTrial for a decision, LocalPolicy for a retained comparison and LocalReview if a rule with a forecast reaches review. A tie, delay or rejected proposal is a valid result. Repeating the procedure can give different choices and timings. The journal renders recorded decisions, public arguments and measurements. It does not save a private model draft.

## Observations on 31 December 2026

M3 Pro, 36 GiB, macOS 27.3.1 (26C91), AC power. Builds and test villages used separate working directories.

- A verified format 14 copy preserved all earlier fields. It passed 30 commit and reload cycles with 1,436 fixture decisions and peaked at 159,447 sampled JSON bytes.
- The 500-date rules replay rotated seven display layouts. It reached all nine policies, 176 elections, 19 vote switches, 126 trials and 125 reviews. Eleven trials ended in early repeal. Refusal to stand and recall needed directed cases. The [council report](../Village/Council.md) includes accounting checks, limits and the shorter replay.
- The 90-date decision test admitted 865 scripted council responses from 17 speakers. Of these, 244 ranked first in the whole queue. It exercised five detailed studies and 188 public argument cases. The largest sampled transport token was 516 Base64 characters.
- The [seven-arm comparison](Research.md#stage-21--who-sets-the-rules) matched after daily reloads in all 21 runs. Two villages saw fewer closed site-hours relative to Stage 20 and one saw more. Eight of 19 completed reviews met their goals. A further run of all seven arms with `--days 10 --seeds 71 --turns-per-slot 3 --governance --verify --json` also matched on replay.
- The [assembly replay](../Scenes/Assembly.md) recorded three petitions, seven discussions, eight notices and five handovers in 24 dates. The [journal check](../App/Community.md) covered an 18-date replay and separate scripted choices for layout.
- MLX on Metal agreed with the independent scalar counts in five paths of 262,144 stresses each. The standalone test reported a 36 MiB MLX peak.
- In the first Qwen3 14B trial Ida proposed rotating orders between streets. Louis and Taro backed rotation. Otto, Aya and Nora deferred. The four initial paths tied on the displayed measures with one job, zero closed site-hours and 17% household strain. The six replies covered 14 paths, 3,186 input and 458 output tokens, 69.240 seconds of requests, 12.0–13.6 decode tokens/s and an 8,498 MiB MLX peak. Loading took 4.648 seconds. This trial preceded retention of the selected forecast for comparison at review.
- The first attempt with twelve dates of history stopped at the load guard after two choices. The second used the signed companion’s worker files with the Stage 20 owner closed. Qwen3 14B loaded in 3.273 seconds. Six decisions covered 14 paths, 3,726 input and 437 output tokens, 69.021 seconds of requests, 13.9–14.1 decode tokens/s and an 8,498 MiB MLX peak. Each completed trial covered 3,670,016 path and stress combinations.
- Both signed components passed the bundle checks, including display order, clock recovery, animation resources, movie durations, the single soundtrack, saver preview, detach, late callbacks and the scroll. The scroll was examined in 1728 × 1117 and 3440 × 1440 renders. Selected earlier checks passed for the archive and repair journal, families, encounters, post, civic work and sound, feed, cognition, cancellation, relay, social choices, negotiation and collective work.

### What happened to Louis’s proposal

Six sites and two previous reviews were present before the first policy question in the second village. On day 14 at 07:00, Louis proposed rotating deliveries between streets. The ordinary queue projected two completed jobs and 12.5 closed site-hours. Rotation projected one job and 36.5 closed site-hours. Otto, Aya, Taro, Nora and Silas deferred in the next five Qwen turns. Each later question used the state at its own time. The reference for evaluation remained Louis’s proposal because the later replies were deferrals.

The replay continued under resident rules. Flora, Hugo, Taro and Bea joined Louis and passed the motion at 14:00. Over 144 observed half-hours from the proposal, one job finished and closed sites accumulated 36.5 hours, matching the proposed path on both measures. That observation included seven hours before adoption. The separate day 18 review recorded two orders on two streets, meeting the public target. The journal reproduced the original motion, the pending vote and the completed review after a save and reload.

The ordinary queue remained hypothetical. This one match cannot establish forecast accuracy or tell us why any resident chose to wait. The two model trials together contain eight deferrals out of twelve decisions. They demonstrate a working pipeline and a reason to investigate abstention on more questions and seeds.

### Scope

These trials did not install Stage 21, migrate the live village, exercise a hot corner on physical displays, judge audible playback or measure sustained power draw. The targeted checks did not run the entire historical test script in sequence. The two model runs used accelerated disposable villages. Request times exclude idle waits. The MLX peak covers the worker’s tracked allocations, not total system memory.

## Installed check, 1 January 2027

The signed pair from [`b8cc7ec`](https://github.com/rob-linton/Stillwick-release/commit/b8cc7ecd630d39be165408ac7e510a459e9c8b58) ran on the M3 Pro in Generations. Before installation a verified format 14 backup passed 30 save and reload cycles with 1,427 fixture decisions on a copy. The same village then advanced in format 15 with one writer. The first launch was dismissed during startup. Two short runs followed. A subsequent session ran for 108 seconds without a logout. Core Media reported advancing displayed counts with zero drops in the sampled intervals on Skygarden (1728 × 1117) and East (3440 × 1440). One audio queue fed the built-in speakers. Both AI meters and the Skygarden journal reported visible.

The village rules nominated Theo. The local Qwen3 14B worker subsequently recorded a deferral on the nomination. This verifies a live council handoff. It does not establish why the nominee waited or what caused the short launches to end. The inactivity setting was retained. No sustained energy measurement was made.
