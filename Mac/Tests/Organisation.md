# Stage 20 · A village that organises itself

[Project rules](../Village/Collective.md) · [Local reasoning](../Language/README.md) · [Site meetings](../Scenes/Gatherings.md) · [Village Journal](../App/Journal.md) · [Matched comparisons](Research.md) · [Rebuild](../../REBUILD.md)

## Repeat from a checkout

Use the Apple silicon toolchain in the rebuild guide. Build in a separate checkout when the installed companion is running from the repository. The default tests below use synthetic villages, fixture choices and local assets. They leave the user’s installation, startup settings and village alone.

```sh
bash Mac/build.sh
bash Mac/test.sh --bundles-only
bash Mac/Tests/Stage20/check.sh --long
bash Mac/Tests/Stage20/CivicJournal.sh "$PWD/Build/Stillwick.saver"
bash Mac/Tests/Stage20/Gathering.sh "$PWD/Build/Stillwick.app"
bash Mac/Research/run.sh --days 30 --seeds 71,142,213 --projects --verify --json
```

The [journal check](Stage20/CivicJournal.swift) renders regular and compact pages, Live, AI Activity and banner layouts into `Build/Stage20/CivicJournal`. The scripted choices use a model label for layout. The saved village contains no live GPU sample. The [site review](Stage20/Gathering.sh) writes stills and four silent 16-second films under `Build/Stage20/Gatherings`. Use FFmpeg for the films or add `--stills` to skip them. Run the [scroll preview](../../MAC.md#the-village-scroll) for both leftmost layouts. The slower `bash Mac/test.sh` includes the ordinary Stage 20 and journal checks after the historical suites.

## Rehearse an upgrade

Keep the original app and saver. Follow the [private backup procedure](../Recovery/README.md) to export the village and preferences. For a format 13 backup use its directory as follows.

```sh
STILLWICK_STAGE19_SNAPSHOT="/absolute/path/to/backup" bash Mac/Tests/Stage20/check.sh
```

The [migration test](Stage17/MigrationTests.swift) reads the verified archive, opens a new temporary database with the copied bytes and checks all existing fields. The new schema is 14. The collective ledger begins empty. The test changes street availability, applies fixture decisions and commits and reopens 30 watched days. It compares the source bytes again. The first format 14 write is one-way. Reverting requires the matching earlier pair and its format 13 backup.

## Verify the GPU and the local worker

Use the [pinned MLX runtime and model](../Language/README.md) on external power. Allow motion and let heavy jobs finish. The optional model trial bypasses the idle delay on a disposable two-street village. The governor still checks power, memory, thermal state, load, the rolling allowance and individual deadlines. An interruption stops the trial. It cannot replace a failed model request with a fixture answer.

```sh
bash Mac/Language/setup.sh 14
export STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py"
export STILLWICK_CIVIC_PROOF="$PWD/Build/Stage20/LocalTrial.json"
mkdir -p Build/Stage20
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage20/check.sh
bash Mac/Tests/Stage20/CivicJournal.sh "$PWD/Build/Stillwick.saver" "$STILLWICK_CIVIC_PROOF"
```

Use `STILLWICK_TEST_GPU=1` without the LLM variable for just the [Metal comparison](Stage20/civic_test.py) alongside the simulation checks. It requires the MLX environment. It compares two counts for each of 20 option rows against an independent enumeration of 65,536 conditions each, including delayed orders. It checks shuffled letters and invalid input. The comparison is advisory. Only the village can admit a choice or spend money.

The [local trial](Stage20/CivicTrial.swift) starts from seed 71 in Generations. It takes the first eligible public project question in each half-hour until six have been answered. It advances the fixture clock between requests. The whole private draft stays in the worker. Every selected action, menu, revision, resident and tick must survive the normal packet reader and replay with the display 120 ticks ahead. A model may decide to wait. The trial does not require a particular response or six favourable votes.

## Observations on 31 December 2026

M3 Pro, 36 GiB, macOS 27.3.1 (26C91), external power. Tests used temporary working directories and source snapshots to avoid replacing a running companion.

- Two verified format 13 backups preserved all earlier fields on migration. Each copy passed 30 commit/reload cycles with changing streets. The first run applied 1,440 fixture decisions and peaked at 137,218 sampled JSON bytes. The second applied 1,439 and peaked at 139,026 bytes. Both archives remained unchanged.
- The short [decision and relay trial](Stage20/CivicTests.swift) applied 79 civic receipts from 14 different speakers. Forty ranked first in the full queue. Each possible action in each sampled menu was also tried on a separate copy. All eleven actions were reached. Obsolete revisions, substituted IDs, changed option order, duplicate and late replies and injected speech were refused. The largest sampled token was 284 Base64 characters. The separate journal trial applied 55 scripted choices.
- [The 500-day run](../Village/Collective.md) compared two clock stepping patterns and periodic reloads with changing streets. The [five-policy study](Research.md) compared three seeds over 30 days with identical replays. It recorded longer periods of closure in the collective arm. Neither experiment used language inference.
- Metal counts agreed with all 20 scalar rows. An early live trial stopped on the load veto after two choices. A second missed a deadline. The worker now reserves extra time on a busy GPU for the two constrained selections. A subsequent six-choice Qwen3 14B run used 2,819 input and 216 generated tokens over 61.035 seconds of request time. MLX reported a peak of 8,478 MiB and 5.5–13.5 decode tokens/s across those requests. The 23 alternatives represented 1,507,328 option-scenario pairs. Other work was running on this Mac. These request totals exclude loading and waits for budget.
- In that run Otto proposed a bakery sign. Aya waited, Louis offered a coin for materials, Nora waited, Silas backed the proposal and Otto held off. The journal correctly showed three supporters, no purchase and zero completed shifts. The model trial and the scripted pier meeting show different villages.
- Two further trials missed deadlines while the earlier companion was also using the GPU. With that companion briefly quit, the final Qwen3 14B trial loaded in 2.662 seconds and applied all six choices. The 25 alternatives represented 1,638,400 option-scenario pairs. Over 60.915 seconds of request time the worker processed 2,854 input tokens and generated 408, reporting 14.4–15.0 decode tokens/s and a peak of 8,487 MiB. Decode speed excludes prompt processing. These small runs do not isolate the effect of contention.
- In the final trial Otto proposed the sign. Louis and Silas backed it. Aya, Nora and then Otto waited. The journal showed three supporters, no money spent and a vacancy for a craftsperson. The replay with the display 120 ticks ahead matched the owner after each decision. The installed companion resumed with its format 13 village in Generations.
- Both signed bundles passed strict signature verification and `bash Mac/test.sh --bundles-only`. The journal rendered the final model run. The same packed scroll was checked on the 1,728 × 1,117 market and 3,440 × 1,440 west layouts. These checks used a separate build directory.
- Selected regression tests covered the earlier negotiation and planning paths, the live meter, interrupted inference, scene continuity and the journal. On the final source snapshot, [changing streets](Stage05/ChangingStreetsTests.swift) passed 2,471 layout and clock boundary checks. The [family register](Stage08/RegisterTests.swift) reached 200 simulated years with 75 identities and 517 entries. [Supplies](Stage10/SupplySeasons.swift) covered 364 watched dates on seven layouts. The [repair journal](Stage09/JournalRepairs.swift) exercised 80 entries across pending, duplicate and restored saves. The complete historical test script was not run end to end.

## Remaining physical checks

A signed bundle test covers loading, preview, dismissal, poster and scroll placement, layouts, clocks and media consistency. It does not start the installed host. For an installed trial, back up the latest save and rehearse the upgrade again. Install both components from the same commit. Verify one writer, two active streets, one audio mix, journal and meters, re-entry from the hot corner, an actual proposal through payment and completion, and a clean return to the desktop. Repeat on battery and with a display removed. Measure sustained energy and foreground impact separately on the [hardware matrix](../../PLANS/07-delivery.md).

## Installed check, 31 December 2026

The locally signed pair from [`227d5e2`](https://github.com/rob-linton/Stillwick-release/commit/227d5e27650cc4c5026495b4f107832e8b8fedd2) ran on the M3 Pro in Generations after a verified backup and 30 watched days of trial upgrades on a copy. The same village advanced in format 14 with one writer. The saver started without logout. Skygarden (1728 × 1117) and East (3440 × 1440) advanced with no drops in the sampled frame intervals. One audio queue advanced on Skygarden. Both meters and the Skygarden journal appeared.

While load was high, the village rules opened a repair and recorded an offer of materials and labour. Qwen3 14B resumed on power. Its first confirmed civic decision was to wait. The worker reported 450 input tokens, 60 generated tokens, 10.951 seconds and 12.7 decode tokens/s. Subsequent records included a model-proposed repair, requests for more time, replies from the village rules and a site inspection. These observations establish delivery and persistence on one Mac. They do not compare the quality of the policies or establish sustained power use.
