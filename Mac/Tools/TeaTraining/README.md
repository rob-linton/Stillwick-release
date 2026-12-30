# Choosing a guest for tea

The [Swift ranker](../../Village/TeaRanker.swift) compares people the village has already found free to visit. It runs on the CPU using a [compiled table](../../Village/TeaWeights.swift). The app needs no Python, model download, framework or network connection for scoring.

## What it learns

[examples.py](examples.py) makes 16,384 synthetic pairs. Both guests share one host. The training preference favours returning a kindness, helping an acquaintance in difficulty and remembering a lesson. A generous host gives hardship more weight. A curious host values a teacher. An outgoing host has more interest in a long-absent neighbour and less interest in another visit from yesterday's guest. Rivalry and repeat visits reduce preference. The examples use generated observations, never a user's village.

[train.py](train.py) draws batches of 192 pairs with replacement and takes 3,000 Adam steps with seed 87103. The training target is the logistic function of the difference between two authored preferences. The loss is cross entropy against the logistic function of the network's score difference. Both guests pass through the same network.

Each of 12 hidden units has 14 input weights in the order declared in `TeaFeatures`, one bias and one output weight. The input fractions are clipped to 0…1 and centred at 0.5. NaN counts as missing evidence and maps to zero before centring. Each unit transforms its weighted sum `z` to `z / sqrt(1 + z²)`. A weighted sum of the 12 outputs gives a relative preference. Only differences between guests of the same host have meaning.

After each training step, projection keeps output weights nonnegative. Rivalry, meeting today and recent tea have nonpositive input weights. Other guest attributes have nonnegative weights. The host's three traits can affect different units in either direction. This allows personality to change the relative importance of a memory while preserving the direction of each individual piece of evidence.

## Reproducing the table

From the repository root, these commands check the existing weights and run the native comparison independently. Only the first command needs NumPy.

```sh
python3 -B Mac/Tools/TeaTraining/train.py --check
mkdir -p Build/Stage07/dev
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -O Mac/Village/Tea{Ranker,Weights}.swift \
    Mac/Tests/Stage07/Ranker*.swift -o Build/Stage07/dev/ranker
Build/Stage07/dev/ranker --benchmark
```

Omit `--benchmark` for the tests alone. Omit `--check` from the Python command to **replace** the Swift table. Review the reference values in the native tests and existing invitation records before accepting a new model version.

The recorded training environment was CPython 3.8.3, NumPy 1.24.4 with OpenBLAS, x86_64 on macOS. Training sets the BLAS thread count to one. Repeated local runs produced the same seven-decimal weights. Other numerical libraries can round differently. Version `tea-v1-cfc7880eed3dee55` uses the first 16 hexadecimal digits of the weight rows' SHA-256. The full generated Swift file has SHA-256 `f112971c7adb555dc9713716cde14bb65875d0a7b48417aa5c656435e6db6c6b`. Its 192 Double values occupy 1,536 bytes before array and executable overhead.

## What the held-out examples show

[RankerHistories.swift](../../Tests/Stage07/RankerHistories.swift) constructs 72 pairs of histories separately from training. For each pair, one event changes which guest it concerns. The two previous relationships and the host stay fixed. The expected guest follows a favour, known need, long absence or lesson. A business meeting today or tea yesterday favours the other guest. These fixtures isolate feature changes and need not be reachable market saves.

The comparison uses the Stage 06 two-guest rule with affection capped at four and a penalty of eight for meeting today. It averages the two independent draws of 0…5 over all 36 outcomes and both guest orders. An equal draw counts as half a win. This gives an expectation under uniform draws, independent of the day's seed.

| Authored preference | Model matches out of 48 | Both histories match out of 24 | Expected rule matches out of 48 | Rule ties out of 1,728 draws |
| --- | ---: | ---: | ---: | ---: |
| Mutual aid | 46 | 22 | 24 | 248 |
| Visits | 44 | 20 | 32 | 164 |
| Mentorship | 48 | 24 | 24 | 248 |

The model tied on zero choices. Reassigning labels preserved every guest's score across 21,888 orderings of two through five options. [RankerTests.swift](../../Tests/Stage07/RankerTests.swift) also checks the NumPy reference scores, extreme numeric inputs, feature directions and how personality changes the value of a memory.

These results measure agreement with authored expectations. The training preferences and held-out examples share the same design goals. The new model also receives evidence unavailable to the old rule. This experiment cannot establish a benefit over a richer hand-written rule, show whether a viewer prefers the resulting scenes or measure how often real invitations change.

## Local timing sample

One optimized arm64 run used a 36 GB M3 Pro MacBook Pro, macOS 27.3.1 build 26C91, Swift 6.2 and the macOS 26.0 SDK. [RankerTiming.swift](../../Tests/Stage07/RankerTiming.swift) reports nearest-rank percentiles from a monotonic clock. All table values are **microseconds**.

| Guests | Sample | Count | p50 | p95 | Worst |
| ---: | --- | ---: | ---: | ---: | ---: |
| 4 | Process launch through pipe close | 20 | 3,712.833 | 4,009.917 | 4,103.541 |
| 4 | First scoring and selection in child | 20 | 7.792 | 8.459 | 8.500 |
| 4 | Warm scoring and selection | 100 | 0.542 | 0.542 | 1.583 |
| 5 | Process launch through pipe close | 20 | 4,695.959 | 10,794.875 | 11,469.667 |
| 5 | First scoring and selection in child | 20 | 10.250 | 19.500 | 20.750 |
| 5 | Warm scoring and selection | 100 | 2.041 | 2.084 | 20.375 |

Each cold trial starts a fresh test executable. Its first-use time sits **inside** the parent measurement, which also includes process setup, input preparation and output. OS caches remain warm. The warm test varies already-assembled options in one process. At this scale, clock resolution, scheduling and background work can materially affect the numbers.

This test excludes the app, worker queues, retrieval, saving, animation, energy and cancellation. It does not qualify the MacBook Air or Mac mini. The [local AI plan](../../../PLANS/05-local-ai.md) describes the separate hardware and observer trials.
