# How a seasonal comparison can change a decision

The [Metal worker](MetalStrategy.swift) compares the actual options in one daytime menu. It estimates the extra chance of completing a goal by acting now and the extra risk of ending at least one season without a household reserve. The [existing outlook](GPU.md) answers a separate question about residents’ current intentions. Neither computation advances time or makes a booking.

## What counts as an opportunity

[Inputs](MetalStrategyInputs.swift) come from [the same actors and offers as the personal score](MindChoiceOptions.swift). A matching goal and partner retain the resident’s progress. Another project starts at zero. A solo visit uses the planning prior of 0.85. Partnered offers use the resident’s private cooperation estimate and confidence, with the same uncertainty range as the outlook. The household reserve probability reflects surplus after family and supper commitments. A price or private gift can use up that cushion in proportion to its cost. A loaf from the market carries no private charge.

One menu uses 16,384 matched pairs per distinct set of model inputs. For each pair, all options share the same random quantiles for cooperation, initial reserves, expense, progress and seasonal shocks. Stochastic rounding between adjacent milestones preserves fractional progress in expectation. The [kernel](MetalStrategyKernel.swift) forces one path to pursue the offer now and the other to spend this season rebuilding reserves. Both follow the [personal strategy](Strategy.md) policy for the next three seasons, recomputed for the sampled cooperation level. Completed goals stay complete and allow restocking. The same four seasons count towards exposure in both branches.

The estimate weights the change in completion probability by 0.65 times personal priority and subtracts the change in exposure probability weighted by 0.35 times caution. These are prototype weights. The policy optimises the existing discounted utility. The extra term measures two specific outcomes under that policy. It shares assumptions with the CPU model and can reinforce its preferences. It cannot predict actual harvests, future appointments or another resident’s response with certainty.

Tea and evening offers contribute equally to a joint choice. Identical inputs share results, including repeated guests in combinations. Each adjustment is relative to the menu average and clipped to ±0.5. A menu with a single distinct profile needs no GPU work. More than 16 profiles, incomplete inputs, cancellation, unavailable hardware or invalid timing discard the whole comparison. The ordinary forecast remains usable.

## Hardware check

Run the [opt-in test](../Tests/Stage16/MetalStrategyTests.swift) on external power.

```bash
mkdir -p Build/Stage16/Metal
xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 \
    -parse-as-library -whole-module-optimization -O \
    Mac/Shared/StreetPanel.swift Mac/Routes/StreetTimes.swift \
    Mac/Village/{,Generations/}*.swift Mac/Tests/Stage16/MetalStrategyTests.swift \
    -o Build/Stage16/Metal/Trial
Build/Stage16/Metal/Trial
```

The test advances an isolated three-street village in Generations for 30 days with seed 71. It resolves the same complete CPU round twice, adding the GPU term only the second time. Neither choice changes the next test menu. The first comparison for each hour or season is repeated and checked against an independent double-precision policy on the same draws. The adjustment tolerance is 0.0002 for differences at floating-point thresholds.

On 31 December 2026 on an Apple M3 Pro plugged into AC, one of 140 menus had identical inputs and required no GPU submission. Across the other 139, the worker ran 24,018,944 paths. Two winners changed, the tea guest on family day 211 and a 17:00 appointment on day 415. The CPU replay covered 983,040 paths over all seven appointment hours and four seasons. Maximum observed adjustment error was zero.

GPU start and end timestamps gave a median 95 µs, 95th percentile 6,727 µs and maximum 10,605 µs per command. Wall time including submission and waiting was 945 µs at the median and 8,027 µs at the 95th percentile. An earlier run recorded 81 µs and 1,214 µs median and 95th percentile GPU times. Repeating with the new language modules included in the build gave 76 µs and 231 µs respectively with the same two winners changed. That run used the seasonal comparison alone, without loading language model weights. These are elapsed measurements under variable load. They provide no bound on latency or energy. The isolated trial establishes that the term can change a competitive choice. It does not establish improved village outcomes or measure live animation performance.
