# Stage 15 · Where should tea ranking run?

The [offline benchmark](Stage15/RankBenchmark.swift) compares [the trained scorer](../Village/TeaRanker.swift) in double precision on the CPU with the same 192 weights and activation in a single-precision Metal kernel. It creates seed 71 on three streets in Generations and collects the actual five guest and five evening visit options on each of 128 watched dates under ordinary schedules. The executable never opens the playing village.

Run on external power from the repository root.

```bash
mkdir -p Build/Stage15/Rank
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage15/RankBenchmark.swift \
    -o Build/Stage15/Rank/RankBenchmark
Build/Stage15/Rank/RankBenchmark
```

## Results on Apple M3 Pro

31 December 2026, macOS 27.3.1, on AC. Each measurement discarded the first three calls and timed the next 31. Both implementations receive Swift feature vectors and return score arrays. Metal reuses buffers, weights, command queue and pipeline. Timing includes conversion and packing, dispatch, synchronous completion and reading the results. The separate setup took 56.43 ms on the first run and 1.81 ms on a repeat.

| Batch | CPU median | CPU p95 | Metal median | Metal p95 |
| --- | ---: | ---: | ---: | ---: |
| Five guest options | 0.708 µs | 0.708 µs | 156.875 µs | 327.708 µs |
| Both menus, ten options | 1.458 µs | 1.458 µs | 154.458 µs | 936.750 µs |
| All 1,280 options pooled | 161.000 µs | 164.542 µs | 248.292 µs | 944.333 µs |

The repeat gave 1.167 µs on CPU and 229.500 µs on Metal for ten options. Small CPU timings are close to the clock's resolution. Across all 256 menus the maximum absolute score difference was 7.6623 × 10⁻⁷ and the two policies agreed on every winner or abstention. Agreement here cannot guarantee identical results on nearly tied inputs outside the sample.

A full serial round of 25 tea and evening combinations took a median of 39.75 ms on the first run and 37.64 ms on the repeat. That includes the later decisions inside each rollout. The ten-option measurement covers one batch of scores only. These timings do not isolate the total fraction of planning spent inside the scorer.

**Keep this scorer on CPU.** A normal menu is ready immediately and later menus depend on intervening events. Even pooling 128 days did not offset this Metal implementation's costs. Core ML reported CPU, GPU and Neural Engine availability. No Core ML model was converted or timed. Other GPU implementations, asynchronous overlapped work, energy, real-time animation contention and other Macs remain untested. The benchmark is opt-in and adds no device or framework work to playback.
