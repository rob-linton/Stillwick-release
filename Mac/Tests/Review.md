# Stage 23 · A village that questions itself

[Research rules](../Village/Research.md) · [Public inquiries](../Village/Inquiries.md) · [Controlled comparison](Research.md#stage-23--what-changes-when-residents-review-decisions) · [Local worker](../Language/README.md)

## Rebuild and check

Use the [rebuild guide](../../REBUILD.md) for the checkout, Apple toolchain, original art, Git LFS and exact local MLX installation. From the repository root, use a separate checkout if the current menu app is running from Build. Nothing here needs a login change or installation.

```bash
bash Mac/build.sh
bash Mac/test.sh --bundles-only
bash Mac/Tests/Stage23/check.sh --long
bash Mac/Tests/Stage23/Journal.sh "$PWD/Build/Stillwick.saver"
bash Mac/Tests/Stage23/Fieldwork.sh "$PWD/Build/Stillwick.app"
```

The [inquiry tests](Stage23/InquiryTests.swift) cover approvals, declines, expiry, clearing a record, another witness, contested votes and lessons. The [review tests](Stage23/ReviewTests.swift) check dated observations, the difference between supporting and predicting, historical retention, signed corrections, invalid records, menu identity, interrupted projections and the second display advancing 120 ticks before applying the owner's decision. These tests use in-memory villages, scripted legal choices and artificial stress totals. For the shorter run omit `--long`. The general suite `bash Mac/test.sh` includes the short checks, journal replay and street stills.

For a real migration, first follow the [backup and verification steps](../Recovery/README.md). Set `backup` to the full path of the verified format 16 backup directory. Run the tests on copies. Never use the live database as an input.

```bash
bash Mac/Recovery/village.sh verify "$backup"
STILLWICK_STAGE22_SNAPSHOT="$backup" bash Mac/Tests/Stage23/check.sh --long
```

The [migration test](Stage17/MigrationTests.swift) compares all fields after replacing the schema and council mode, checks the new ledgers start empty, saves and reopens thirty times and verifies the source bytes remain unchanged. For a format 17 backup the replay checks the full council record, including work in progress, without changing its schema or mode. To return to format 16, restore the matching Stage 22 binaries and backup together.

## Previews

The [journal gallery](../App/Research.md) and [fieldwork films](../Scenes/Fieldwork.md) document inputs, fixture labels, frame selection and outputs. The latter uses FFmpeg for MP4 encoding. Append `--stills` for images alone. To review both display crops with the actual scroll in the signed saver, run the following from the same checkout.

```bash
d="$PWD/Build/Stage23"
mkdir -p "$d"
xcrun swiftc -parse-as-library Mac/Tools/{ScrollText,PackScroll}.swift -o "$d/PackScroll"
"$d/PackScroll" Mac/Resources/ScrollPaper.png "$d/Scroll.png"
cmp "$d/Scroll.png" Build/Stillwick.saver/Contents/Resources/VillageScroll.png
xcrun swiftc -parse-as-library Mac/{Saver/VillageScroll,Tools/PreviewScroll}.swift -o "$d/PreviewScroll"
"$d/PreviewScroll" Motion/sky.jpg "$d/ScrollMarket.png" 1728 1117 "$PWD/Build/Stillwick.saver"
"$d/PreviewScroll" Motion/West.jpg "$d/ScrollWest.png" 3440 1440 "$PWD/Build/Stillwick.saver"
```

## Metal, tokenizer and live model

Run on external power with normal temperature, adequate memory and MLX installed as described in the [model guide](../Language/README.md). Use a disposable village. The [grid test](Stage23/grid_test.py) compiles an [independent integer oracle](Stage23/grid_reference.cpp) with the Apple C++ toolchain in a temporary directory. It checks budgets around each threshold, extreme values, reorderings, two- and eight-path batches and input rejection. It needs no weights.

```bash
"$HOME/Library/Application Support/StillwickModels/mlx/bin/python" -I -B Mac/Tests/Stage23/grid_test.py
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage23/check.sh --tokenizer-only
```

The [tokenizer probe](Stage23/token_probe.py) uses the installed tokenizer, normal policy rollouts, the actual Metal grid and the normal pipe. It gives every allowed letter the same score. It never loads model weights. The first shuffled letter wins. Its timings are meaningless as model throughput.

Before a live trial allow the installed worker to stop. Keep the saver and any other MLX sessions idle while the trial runs. There is only one worker per production owner. A separate research executable can compete for the same memory and GPU. A pressure or thermal warning, a deadline miss or excessive load should interrupt a trial. Do not weaken those limits to obtain a sample.

```bash
mkdir -p Build/Stage23
export STILLWICK_SCRIPT="$PWD/Build/Stillwick.app/Contents/Resources/Language/infer.py"
STILLWICK_TEST_LLM=14 STILLWICK_COUNCIL_PROOF="$PWD/Build/Stage23/Fresh.json" \
    bash Mac/Tests/Stage23/check.sh --model-only
STILLWICK_TEST_LLM=14 STILLWICK_MATURE_COUNCIL=1 STILLWICK_INQUIRIES=0 \
    STILLWICK_COUNCIL_PROOF="$PWD/Build/Stage23/Mature.json" \
    bash Mac/Tests/Stage23/check.sh --model-only
```

Set `STILLWICK_TEST_LLM=8` for the compact model. The [trial](Stage21/PolicyTrial.swift) selects six eligible decisions for seed 71 on market and east, with real choices and a rolling work limit. The first command targets inquiry menus. The second begins after twelve dates and accepts other council decisions too. Each response must survive the owner and a delayed receiver. The optional JSON is written after the sixth decision, before a further thirty days of follow-up. There is no requirement that a motion passes. The trial runs offline. It never opens a personal village.

## Local observations on 1 January 2027

Apple M3 Pro, 36 GiB, macOS 27.3.1 build 26C91, Swift 6.2. These measurements describe this checkout and machine.

- Both ad hoc signed bundles passed the resource and playback checks. The final binaries were compiled again from the corrected sources using the release flags and the same packed resources, then signed and checked again. Both scroll sizes were inspected. The gallery and films are offscreen previews.
- A verified format 16 backup matched on a private copy. Thirty commits and reloads with 1,435 fixture decisions reached 190,223 bytes. No personal data belongs in Git.
- The 1,100-day review run included 32 controlled forecast studies. The longest packet in that run used 4,616 Base64 characters. Samples aligned at all four horizons. The archive reached its 256-entry cap, old reviews were consulted and an alternate queue changed first place. The largest daily save was 210,830 bytes.
- The independent oracle matched all six tested budget points. The maximum grid covered eight paths of 4,194,304 cases each over thirty days. The worst cumulative closure count was 59,999,723,520. All twenty bad inputs were rejected. One warm full-grid run took 29 ms and the isolated MLX peak was 24.1 MiB. Those numbers exclude the model, rollouts and renderer.
- The 14B tokenizer run passed six scripted decisions with 48 paths and 201,326,592 path-cases. The largest payload was 4,708 Base64 characters. This check did not run Qwen inference.
- A live Qwen3 8B trial completed one inquiry over 33,554,432 matched cases. The owner and worker took 11,616 ms, including the Swift copies. The worker reported 935 prompt tokens, 26 draft tokens, 9.5 decode tokens per second and 5,054 MiB peak MLX allocation. The decision reached both simulated readers. The installed Stage 22 worker was also active. The test worker was stopped during the next request under sustained memory pressure. The result cannot be treated as isolated throughput or a completed six-decision run.
- The Stage 21 and 22 offline suites passed. Targeted earlier checks covered owner handoff, power cancellation, dialogue, adaptation, commitments, projects, the live feed and historical journal. Those checks did not measure physical speaker output, battery discharge, overnight energy or performance on a smaller Mac.

### Installation and follow-up

- A subsequent isolated Qwen3 14B run completed two petitions, two commissions and two reports about uneven street investment and meal shortages. Six choices reached the owner and delayed reader. The trial covered 48 forecast paths and 201,326,592 matched cases. Worker totals were 5,997 input and 188 output tokens over 67,590 ms. Decode speeds ranged from 13.2 to 14.1 tokens per second with an 8,592 MiB peak MLX allocation. These counts describe one run with a deadline. They do not measure the quality of the remedies or guarantee every role ran on each choice.
- The initial installed Stage 23 build started East at 3440 × 1440 and Skygarden at 1728 × 1117. Both reported a local AI meter. Skygarden owned the sound queue. Playback logs and the companion handoff establish software activity. They do not establish audible volume. The original village retained its identity and advanced from format 16 to 17 in Generations.
- A repeat rehearsal on copies of the stopped format 16 snapshot and a subsequent format 17 backup matched every field, then completed 30 saves and reloads each. These runs applied 1,438 and 1,434 fixture decisions and reached 198,696 and 199,074 bytes respectively.
- A historical clearance check exposed a library gathering overlapping a delivery at two counters. [The two lunchtime previews](../Scenes/Gatherings.md) cover the revised meeting places. Only the staging changed. The simulation and scroll description remain the same. The installed display observations above precede this correction.
