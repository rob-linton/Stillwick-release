# 03 · When the village rests

In the default desktop mode, the moment someone returns to their Mac the smith lowers her hammer, a porter shifts his basket onto the wall and a child sits down on the step. Then the drawing holds. **No clock ticks, animation frames, bird calls or plans accumulate while it rests.**

The release gate is a fanless **8 GB M1 MacBook Air** with one display. It must show a coherent village and make occasional genuine local model decisions on external power. All numbers here are initial engineering targets to verify on hardware.

Stage 04 uses [the apprentice](../Motion/residents/README.md) at 60 fps as the minimum visual quality for subsequent work. The [offscreen measurements](../Mac/Tests/Playback.md) exceed the Air memory target below. Stage 05 now [loads smaller sheets by movement](../Mac/Village/README.md#resource-bounds). The M3 Pro trial used less active memory and more CPU time and disk space. Compare the results against the full drawings on actual displays, including the intermediate profiles, short steps, gestures and still behaviour. Recheck actual energy and cadence on the target hardware.

The [Stage 05 measurements](../Mac/Tests/Playback.md) compare active and resting process memory and CPU time on two offscreen views. The drawing sheets are shared and released on the last pause. Packing lossless resting poses at build time shortened the median synchronous pause from 1,267.4 to 30.7 ms in ten trials per build. A separate index kept the median at 30.9 ms and brought resting footprint back within 1 MiB of the original run. Measure the complete path from input to silence separately. The presenter has one animation deadline during playback. The app stops on a memory warning. The installed-host traces and hardware energy targets below still need measurement.

## One decision for the whole Mac session

The Village Agent owns the governor on a serial control path independent of inference, database writes and drawing. Use a monotonic clock, immutable observations and a pure decision function. Each decision returns the state, limiting reason, allowed work, per-view permissions and earliest useful recheck. Restrict immediately on a negative signal. Relax only after fresh evidence.

Reconcile in this order. Every restriction still applies when a lower row grants permission.

| Priority | Observation | Decision |
| --- | --- | --- |
| 1 | Sleep, inactive session, critical heat or critical memory pressure | **Suspended**. Revoke every permit, silence immediately, release expendable resources and stop polling. Never prevent sleep. On lid closure stop the laptop scene. Requalify any active external display independently. |
| 2 | View dismissed, hidden, disconnected, obsolete or no longer verifiable | Cut that view immediately. If no eligible surface remains, suspend the world and all audio. A headless Mac mini has no audience. |
| 3 | User pause, excluded work, Low Power Mode, low battery, unknown power, serious heat or memory warning | **Resting** on any remaining display. Stop the worker, release caches and hold a safe frame. Skip decorative motion under pressure. |
| 4 | On battery | Hold the village still in both desktop modes. Resume automatically after external power returns and the recovery interval passes. No automatic inference. A mains-powered mini needs no battery sensor. |
| 5 | Input resumes, ordinary app takes focus or sustained workload appears | Close automatic inference globally. Settle the default desktop on input or focus changes. A workload veto applies to both modes. Dismiss a saver immediately. |
| 6 | Eligible view, healthy resources and any required idle wait complete | **Waking**, then **Living**. Admit AI separately. Fair thermal state restricts presentation to inexpensive routines and blocks AI. |

**Desktop motion.** Require credible exposure on each display. By default, require Finder in front and 60 seconds without input. With **Animate While I Work** on, begin playback immediately on eligible streets and keep playing through input and changes of app. Preserve the recovery intervals after restrictions clear. The shared clock runs while any street plays. Sound and local AI retain their own eligibility checks.

**Other views.** System Settings previews are silent stills and create no demand. An independently verified active system saver can qualify. A deliberate, visible foreground Watch session may play through interaction, subject to resource limits. Input still closes automatic AI and fades ambient sound. Watch cannot authorise background views.

Key each short-lived rendering permit by agent session, presenter, display, generation and expiry. Check it immediately before submitting a frame. Invalidate the generation on dismissal, remove subscriptions and ignore late [saver callbacks](https://developer.apple.com/documentation/screensaver). Trial a one-second maximum permit lifetime, refreshed from current evidence during motion. A heartbeat, snapshot or stale visibility flag cannot renew it. If positive evidence is unavailable, hold a static image. Never wait for the worker before returning control to macOS.

## Detect quiet without creating work

- Use [input age](https://developer.apple.com/documentation/coregraphics/cgeventsource/secondssincelasteventtype%28_%3Aeventtype%3A%29) for keyboard, pointer movement, buttons and scrolling. Test trackpads and external devices. Keep no input content, coordinates or screen captures. Treat an unavailable signal conservatively.
- Subscribe to [power source changes](https://developer.apple.com/documentation/iokit/1523868-iopsnotificationcreaterunloopsou), [power and thermal notifications](https://developer.apple.com/documentation/xcode/responding-to-power-notifications), [memory pressure](https://developer.apple.com/documentation/dispatch/dispatchsource/makememorypressuresource%28eventmask%3Aqueue%3A%29), workspace activation, sleep, wake, session and display changes. Rebuild observations after wake or monitor changes. Discard elapsed sleep time.
- Sample host CPU counter deltas on the existing schedule. Track aggregate and busiest-core utilisation to catch a single-threaded build. Trial a busy veto at 35% aggregate or 85% on one core over two consecutive five-second windows. Back off sooner on pressure or persistent frame overruns. Calibrate against builds, exports and local inference. [Metal command timings](https://developer.apple.com/documentation/metal/mtlcommandbuffer/gpuendtime) measure our submitted work. A quiet CPU cannot rule out somebody else's GPU workload. Provide persistent pause and app exclusions.
- In Resting, use at most **one coalesced eligibility check every 5–10 seconds** across the product, only when time could change eligibility. Otherwise wait for events. Suspended has no poll. In motion, reuse frame scheduling for input checks and recheck before each inference slice. Follow Apple's [timer guidance](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/Timers.html) and [wind down before App Nap](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/power_efficiency_guidelines_osx/AppNap.html).

For the default desktop, trial a staggered two-second wake from cached commitments after **60 seconds without input** and **30 continuous healthy seconds**. Explicit Watch and **Animate While I Work** may waive the input wait for motion. Start the world clock only in Living. After a workload veto require 30 healthy seconds again, or 60 after pressure. Repeated activity resets the idle interval. No missed years, queued chores or unused compute credits accrue.

## Make the last frame believable

Every clip ships with an interrupt marker, nearby anchor, short exit and in-place fallback. When the last eligible view settles, freeze logical time, save the committed action phase, revoke new work and use only prepared exits. Choose small offsets by stable resident ID. Repeated input cannot extend the deadline.

| Elapsed from detection | Example of a visible desktop settling |
| --- | --- |
| 0–0.25 s | Stop spawning jobs and sounds. The porter completes a step. The butcher pauses behind the counter. |
| 0.25–0.75 s | The smith sets down the hammer. The baker rests the tray. Fade the entire mix to silence by **0.75 s** and stop playback. |
| 0.75–2 s | Children sit on steps, an elder dozes and a customer studies a pear. A wedding or funeral group holds at its next mark. |
| 3 s maximum | Snap any unfinished exit to its safe pose. Retain the image and end frame scheduling. |

Hard stops cut motion and sound immediately. Sound starts **off**. One shared audio owner may play enabled ambience in eligible Living time. Cancel scheduled buffers, decoder tasks and cue timers, then [stop the audio engine](https://developer.apple.com/documentation/avfaudio/avaudioengine/stop%28%29). Verify zero ongoing callbacks in Resting. On wake the baker lifts the tray before walking. Resume ceremonies from their recorded phase without repeating a marriage or burial.

Pause display links, sprite ticks, water, smoke, particles, cloth, shader time and implicit layer animations. Use [MTKView explicit drawing](https://developer.apple.com/documentation/metalkit/mtkview) with `isPaused = true` and `enableSetNeedsDisplay = false`. Coalesce genuine resize or display invalidations into bounded redraws. A static desktop still incurs ordinary macOS composition costs.

## Bound every worker

**Stage 23 on external power.** Give a pending investigation the same serial slot as a council decision. Stop a copy at a half-hour boundary if time or permission runs out. Fit all four horizons, [matched Metal stresses and private reviews](../Mac/Language/README.md) into the existing request allowance. Leave the rolling ceiling at 54 seconds in a quiet minute and reduce it with load. Keep battery, sleep, pressure, thermal and owner vetoes. A second street must not start another worker.

**Stage 22 on external power.** Budget the full 14-day rollout, matched Metal grid and private decision together. Under the existing limits, run one, two or four blocks per variant, up to 1,048,576 stress cases. The [meter](../Mac/Saver/Feed.md) distinguishes completed comparisons from current load. Retain the battery still, stop on a loss of eligibility and verify acceptable playback separately from throughput. The [stage trial](../Mac/Tests/Deliberation.md) measures a short burst.

**Stage 21 on external power.** Use the same warm model and rolling ceiling of 54 seconds per minute at low load. Give real decisions priority. Run the three-day copies only after the scheduler admits an eligible policy question. Stop between simulated half-hours on cancellation. Use the remaining deadline for matched GPU stresses and a local response. A second display must not repeat this work. Keep the meter’s task, decode rate, request time and GPU samples distinct.

**Stage 20 on external power.** Project comparisons share the same worker, deadline, rolling allowance and cancellation path. Keep the full 54-second allowance on a lightly loaded Mac. Give way under load and discard replies that miss the timing or consent checks. A second display shares the result. It never runs a second planner.

**Stage 19 on external power.** On a lightly loaded Mac try a ceiling of 54 seconds per rolling minute across all attempted planning. Taper above a normalised load of 0.50. Retain vetoes on battery, thermal or memory pressure, foreground work, motion limits and high or unknown load. Measure the fraction of time actually in requests separately. Treat 80–90% on busy scenes as a target to investigate. Never invent a decision to fill the minute.

**Stage 18 on external power.** Test budgeting up to 51 seconds of attempted planning per rolling minute with one model and spare capacity. Aim for 70–85% request time on a busy, eligible village. Measure how often the Mac has that capacity, report time below target and keep idle, battery, accessibility, thermal and load vetoes. Separate MLX activity, measured Metal batch time and system power. See [trial design and observations](../Mac/Tests/Initiative.md).

**Stage 17 on external power.** Let one eligible model stay ready during watched nights. Use the existing owner samples, recheck pressure and stop on pause. Trial 42 seconds of attempted planning in a rolling minute with MLX configured. Keep the 16-second allowance for the CPU planner without MLX. Reserve scheduled searches first. Give a free half hour up to 12 seconds for one [resident decision](../Mac/Village/Reflection.md). Measure the duration of actual requests separately, including partial work. Retain the still desktop on battery. [The trial](../Mac/Tests/Cognition.md) leaves wattage, fanless thermals and sustained duty open.

**Stage 16 on external power.** Admit [the local language worker](../Mac/Language/README.md) on the same idle, thermal, memory and load checks as the simulation. Use an eight-second maximum for a warm daytime decision with up to 5.5 seconds of parallel CPU search. Retain the 16-second rolling minute allowance across the village. This is wall time for attempted decisions. Measure startup, total CPU, Metal command times, MLX memory and energy separately. Preload one model during eligible watched hours, release it at night or on interruption and test cancellation during both loading and generation. The earlier low-memory trial below is a distinct proposal.

**Stage 15 on external power.** Extend the simulation trial to eight concurrent utility tasks at most, targeting 5.5 seconds per decision and 16 seconds of elapsed work per rolling minute. Keep the same inactivity requirements and vetoes. One batch covers every resident overnight. Never wake or catch up to do this work. The [accelerated replay](../Mac/Tests/Minds.md) tests compute capacity. Measure real playback energy, frame delivery, dismissal and thermal changes separately. These settings supersede the Stage 14 prototype for local simulation only.

**Live GPU measurement.** In the full saver, use the confirmed renewal for the [four-season estimate](../Mac/Village/GPU.md). Repeat the same measurement on other streets when requested. Share one command across all displays, send at most 30 batches per watched half hour and leave at least 400 ms between submissions. Start no new batch after 500 ms of measured GPU execution in the previous minute. This admission threshold can be exceeded by the last command. Stop on dismissal, lost eligibility or hidden meter. No additional wakeups for sampling. Measure physical power separately from command timing.

**Stage 14 on external power.** Use one owner with up to four concurrent CPU tasks for [local simulation](../Mac/Village/Foresight.md). Admit a scheduled decision after 120 idle seconds on the desktop or two on a confirmed full saver renewal. Keep the load, thermal, accessibility, memory and power vetoes. The prototype targets 550 ms per search and two seconds of elapsed worker time per rolling minute, shared by all residents. Record CPU time separately in tests because multiple cores can run together.

### Original low-memory language model proposal

Admit one serial model worker only in eligible Living time after **120 seconds without input**, on external power at nominal temperature. Measure cold load separately and allow one bounded attempt per eligible session. Require fresh sustained eligibility before reloading after cancellation. Charge each prefill or decode slice from submission through completion against **1–2 seconds per rolling 60 seconds** shared across all residents. Reserve the predicted upper bound before submission, record actual time, and stop on overrun. Retain at most one still-valid partial request while eligible.

Check before loading, each prefill chunk and every decode step. Keep one bounded unit outstanding. On revocation invalidate its request ID, [cancel generation](https://github.com/ml-explore/mlx-swift-lm/blob/main/skills/mlx-swift-lm/references/concurrency.md), drain off the UI thread and discard late results. On 8 GB start unloading weights and request caches immediately after safe drain. If the worker misses its qualified deadline, disable further admissions and retire only our worker. Measure submitted GPU work through completion.

The same veto covers route searches, summaries, asset decoding, cache refills, checkpoints beyond a bounded committed-state write and database compaction. Cancel scheduled callbacks. [Invalidating a background scheduler](https://developer.apple.com/documentation/foundation/nsbackgroundactivityscheduler/invalidate%28%29) leaves running work to finish, so split maintenance into cancellable batches.

## Evidence required before release

Use local signposts and bounded counters by process, generation and reason. Record input detection, revocation, final submission, actual completion, sound stop, memory return and wakeups. Include helpers, orphan instances and incremental saver-host cost. Compare identical runs disabled, static, living without AI and living with AI, with audio off and on.

| Measure | Initial pass condition or investigation threshold |
| --- | --- |
| Resting for 10 minutes | Zero periodic frames, world ticks, inference and audio callbacks. Aim below 0.1% of one core total, or 0.6 CPU seconds over 600 seconds. Investigate above 0.25%. |
| Air memory | At most 250 MiB steady scene and core footprint, plus about 1.5 GiB peak worker increment. Confirm return to baseline. Pressure always wins. |
| Air motion | One animated display, 12–15 fps and event-driven behaviour at 2–5 Hz where necessary. Additional screens share the budget. |
| Return to work | Aim for admission closed within 250 ms of input. Trial 25–100 ms or shorter inference units. Record p95 and worst drain separately. No dismissed saver submissions by 2 s. Reject persistent host work. |
| Foreground comparison | Investigate median workload regression above 2% and any perceptible input lag. Repeat on battery, mains and under sustained heat. Reject growing queues, memory drift and reload loops. |

## Deterministic regression traces

Inject observations, a fake monotonic clock and completion events. The first two traces use the default desktop mode.

1. **Desktop on mains.** Healthy from 0 s, Waking at 60, Living at 62. A 70 ms slice starts at 120. Input at 120.010 is detected at 120.050. Close admission then, discard completion at 120.070, start unloading and silence by 120.800. With a 1.6 s exit, hold the drawing at 121.650. Repeated mouse movement never restarts that exit.
2. **Long read, then pressure.** A document stays frontmost for 900 s. Expect zero world ticks. A visible desktop returns with fresh input at 900. Memory warning at 955 clears at 970. Earliest Waking is 1030 after 60 healthy seconds. No catch-up.
3. **Mini with two displays.** Remove one saver while Watch remains eligible. Deliver its late callback and a fresh snapshot. Expect zero frames from the old generation and one world. Disconnect the last screen. Expect no timers, audio or worker. Reconnect into Resting with fresh evidence required.
4. **Animate While I Work.** Type in another app with two streets visible on mains. Cover one and expect only its player to stop. Cover both and expect zero world ticks. Reveal one, then unplug the Mac. Expect a still image until power returns and the 30-second recovery completes.

Two implementations inform these tests. [LiveWall](https://github.com/Ostailor/LiveWallpaper_Mac) shares playback across displays and allows display sleep. [WallpaperMachine](https://github.com/TheNightlyGod/WallpaperMachine-intel/blob/main/docs/features/performance.md) reconciles per-display pauses and describes the menu-bar sliver left by a maximised window. Test that sliver explicitly because [AppKit occlusion changes](https://developer.apple.com/documentation/appkit/nswindow/didchangeocclusionstatenotification) do not describe the visible region.
