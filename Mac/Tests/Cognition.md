# Stage 17 · A village that thinks

[Resident decisions](../Village/Reflection.md) · [Offline model](../Language/README.md) · [Projection](../Transport/Reflection.md) · [Gallery](RecreateGallery.md) · [Rebuild](../../REBUILD.md)

## Repeat the checks

From the repository root on Apple silicon with the Apple developer tools, run the first command for the isolated checks. The second command runs them again followed by a one-minute trial and one night decision using the locally installed model. Follow the [model provisioning guide](../Language/README.md) first, stay on external power and substitute `8` on a suitable smaller Mac.

```bash
bash Mac/Tests/Stage17/check.sh
STILLWICK_TEST_LLM=14 bash Mac/Tests/Stage17/check.sh
```

The [resident tests](Stage17/ResidentTests.swift) exercise the menu, memory, privacy and subsequent scoring with controlled answers. [Scheduler checks](Stage17/SchedulerTests.swift) use a private mock over the actual process pipes, including an eligibility change while inference is in flight. [Projection checks](Stage17/ReflectionRelay.swift) exercise a missing acknowledgement, duplicate delivery and differences between clocks. The [separate reader](Stage17/OwnerRelay.swift) runs the owner and saver with a temporary ledger and overlays hidden, then reopens the stopped owner's save. No GPU estimator should start in this case. These four tests also run in `Mac/test.sh`.

For migration, set `backup` to a [verified Stage 16 backup directory](../Recovery/README.md) containing `Stillwick/Village.sqlite`. Never use a live database as a test input.

```bash
bash Mac/Recovery/village.sh verify "$backup"
STILLWICK_STAGE16_SNAPSHOT="$backup" bash Mac/Tests/Stage17/check.sh
bash Mac/Recovery/village.sh verify "$backup"
```

The [migration trial](Stage17/MigrationTests.swift) copies the database to a private temporary directory before opening it. It checks every old field against the upgraded snapshot with only the format number and empty reflection list added. It advances a copy with fixed replies across the seven nonempty street layouts and compares the source bytes again. A format 10 copy passed 30 commits and reloads with 1,440 fixture decisions and a peak encoded state of 66,435 bytes. The backup passed verification before and after. The model trial always uses a separate synthetic village.

## Measured on 31 December 2026

Apple M3 Pro, 36 GiB unified memory, macOS 27.3.1, AC power. The [timed test](Stage17/ReflectionTrial.swift) starts a disposable seed 71 village in Generations mode with the market and east streets visible. It advances to a 16:00 meeting and preloads Qwen3 14B 4-bit on MLX. It samples the real planner and intention meter about every 450 ms for a continuous minute with a test admission closure that checks the power policy. This bypasses the usual idle wait. Other builds were running on the same Mac. Treat the timings as observations under that load.

| Time from start to observed completion | Question | Generated tokens | Request time | Decode rate |
| --- | --- | ---: | ---: | ---: |
| 7 s | Noel considers seeing Hugo again | 51 | 7.868 s | 12.1 tok/s |
| 23 s | Hugo weighs a response | 54 | 8.144 s | 12.4 tok/s |
| 38 s | Mina weighs household needs | 58 | 7.920 s | 12.5 tok/s |
| 53 s | Otto weighs household needs | 64 | 8.516 s | 12.3 tok/s |

The owner accepted all four decisions. The model loaded in 5.25 seconds before the timed minute. There were 66 samples during active inference. The last reading showed **54% LLM active** with a peak allocation of 8,375 MiB reported by MLX. A separate jump to the evening of that village produced a 52-token decision to give a memory more weight in 8.046 seconds. This extra request is outside the measured minute.

The first trial with a single unstructured draft used 31% of the minute. A repeat after introducing separate prompts for the initial choice, the strongest alternative and the next day's consequence used 52%. The final figures above include the adaptive token ceiling. The extra passes increased request time. These measurements cannot establish whether model judgement improved.

**What the numbers mean.** The [counter](../Village/InferenceTelemetry.swift) measures monotonic wall time inside serial language requests intersecting the last 60 seconds. This includes prompt processing, generation, constrained choice and pipe overhead, including interrupted work. It excludes load, idle, and work done solely by the CPU and the separate Metal forecast. Generation speed measures greedy decoding of draft tokens. The dial measures GPU command time for a separate forecast batch. None of these is whole-device GPU utilisation or a wattage reading.

A watched half hour lasts 15 seconds. One request can start per free half hour if a question qualifies. Scheduled searches take priority and the 00:30 outlook remains simulation-only. A veto can consume an appointment attempt. At night a resident gets at most one review across midnight, so even a warm model can run out of questions. On battery the normal policy keeps a still village. On power an eligible full saver needs two idle seconds and a desktop needs 120. A session's run count resets with the watched day or a new engine.

## Replay the meters and journal

Build matching bundles, install the optional model and follow [the gallery guide](RecreateGallery.md) with `--mlx 14 --reflect --movie`. This captures a fresh private notification exchange, then renders the measured readings offscreen. A paired 14B run delivered 23 changed packets and a confirmed reflection after 245 input and 51 generated tokens in 7.608 seconds. Its MLX readings were 7,922 MiB active after completion and 8,375 MiB at peak. Another paired run using 8B completed a 43-token reflection in 3.835 seconds. The normal 14B appointment check agreed on 6,843 simulated futures. With the model omitted both processes agreed on 5,343 futures. Timings and counts vary.

The [long replay](../Village/Reflection.md) covers 500 watched days with fixed choices. It isolates the effects of individual replies and memory weighting. It cannot demonstrate sustained GPU or thermal behaviour. The Metal checks compared the four seasons with the CPU and found a maximum difference of zero on the tested menus. A clean native build and `bash Mac/test.sh --bundles-only` passed for the signed app and saver. These checks cover resource identity, desktop policy, layout, movement assets, media, saver loading, a preview and dismissal. The previews include 3440 × 1440, 1728 × 1117 and a compact 1024 × 768 layout. They exercise actual display components offscreen. Still outstanding are an installed full-saver session with both physical displays and audio, a physical unplug and reconnect, extended energy measurements and fanless Mac testing.

## Installed Stage 17, 31 December 2026

After normal companion shutdown, the format 10 backup passed verification. The signed Stage 17 pair reopened the same village in Generations, wrote format 11 and restarted in the current login session. The system saver reported Skygarden at 1728 × 1117 with sound enabled and East at 3440 × 1440 sharing that mix. Core Media reported presented frames on both queues. Both displays reported a visible AI meter. This checks the audio route only.

An observer of the [performance and acknowledgement messages](../Transport/Reflection.md) saw the installed 14B worker process 232 input tokens and produce 57 draft tokens in 7.808 seconds at 13.3 decode tokens/s, with a peak MLX allocation of 8,349 MiB. The owner confirmed a reflection and the saved village subsequently held two. This is one full-screen launch on the M3 Pro. The longer energy and fanless tests above remain open.
