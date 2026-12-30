# 02 · One village across macOS

The screensaver and desktop need different hosts. They can share a renderer, a clock and every household. Closing the desktop and later starting the saver should show the same apprentice carrying the same parcel.

The [native playback prototype](../DESIGN/build-and-playback.md) uses a separate MP4 for each stretch of street in both hosts. An [AVPlayerLooper](https://developer.apple.com/documentation/avfoundation/avplayerlooper) supplies frames while Core Animation plays the residents over the films.

Stage 04 introduced a [scripted delivery](../Motion/residents/README.md) with independent bookmarks. Stage 05 puts the agent in the accessory app. It owns SQLite and a monotonic clock, and uses the [atomic scene experiment](../Mac/Transport) for the saver. The scene handoff (up to 260 KiB in [Stage 15](../Mac/Village/Outlook.md), previously 64 KiB) is valid for 1.8 seconds and has a fresh generation for each display set. A [two-screen trial](../Mac/Tests/Playback.md) confirmed scene access and resume in the installed Apple host on one M3 Pro running macOS 27.3.1. The [Stage 09 restart trial](../Mac/Tests/Seasons.md#installed-hot-corner-restart) confirmed the acknowledgement on both a direct launch and a hot-corner restart. Keep the companion listening for saver starts even with desktop playback disabled. On this Mac a hot corner uses the remote service without launching a separate engine. Reliable demand across the hardware and OS matrix and the release gates below remain open. With the app closed, only a separate full-screen engine can run the unsaved demonstration. The production ownership contract below still targets an optional registered service.

Use the [macOS display arrangement](../Mac/Shared/StreetPanel.swift) to place up to three panels. One screen shows Skygarden. With two, keep the market on the primary screen and show West on a left neighbour or East on a right neighbour. With three, read from left to right regardless of the primary screen. West has the post office and tram, Skygarden the market and East the baths. Where horizontal centres coincide, read from top to bottom.

Check each panel's visibility independently. Choose the next trips from the union of eligible views. Both people visit the available side streets. Finish an existing crossing if a view leaves, then book from the new set. A covered desktop panel pauses while an exposed neighbour can keep playing if power and activity permit. Share one desktop eligibility check and stop polling when all panels are covered. Verify the installed saver separately, especially where two screens have identical dimensions.

**First simulation experiment** — prove that a signed, installed saver can receive a scene and reliably stop drawing. Use a square for the apprentice and two streets for this experiment. Run it on an 8 GB M1 MacBook Air and a Mac mini before investing in animation or model integration. Start with native arm64 on macOS 15 and test each intended macOS release separately.

## What existing projects demonstrate

| Observed implementation or guidance | Decision for Stillwick |
| --- | --- |
| [ScreenSaverMinimal](https://github.com/AerialScreensaver/ScreenSaverMinimal) includes a standalone test app. Its [Swift view](https://github.com/AerialScreensaver/ScreenSaverMinimal/blob/master/ScreenSaverMinimal/ScreenSaverMinimalView.swift#L154-L181) guards duplicate lifecycle calls. Its [workarounds](https://github.com/AerialScreensaver/ScreenSaverMinimal/blob/master/ScreenSaverMinimal/ScreenSaverMinimalView.swift#L300-L350) include forcibly exiting the process. | Keep the harness and per-instance tracing. Never terminate an Apple host. Reproduce the [reported failures](https://developer.apple.com/forums/thread/787444) in the installed saver before drawing conclusions about a particular OS build. |
| [Aerial](https://github.com/AerialScreensaver/Aerial#app-extension) documents moving from a saver extension in 4.0 to the private WallpaperExtensionKit in 4.1 for seamless desktop and saver continuity. Its [minimal example](https://github.com/AerialScreensaver/AppexSaverMinimal) identifies the extension API as private. | Preserve continuity through shared scene state. Exclude undocumented extension points, host settings edits and private window interfaces from the shipping design. |
| [Random Video Wallpaper](https://github.com/Sunwood-ai-labs/random-video-wallpaper-macos/blob/main/Sources/RandomVideoWallpaper/main.swift#L252-L276) creates a borderless window, ignores mouse events and computes its level from a desktop constant. [deskloop](https://github.com/bobinx/deskloop) describes pausing playback on occlusion. | Replace video with an explicitly drawn scene. Measure whether occlusion actually tracks visibility on each display. Avoid copying a fixed level offset or forcing the window in front of other apps. |
| [Plash](https://sindresorhus.com/plash) separates a passive website wallpaper from a deliberate browsing mode. | Leave the village click-through at all times. Give people a normal Watch window when they want to look closely. |

## Targets and ownership

| Target | Contract |
| --- | --- |
| `Stillwick.app` | Settings, journal, installation, preview and Watch. Register the optional per-user agent using [SMAppService](https://developer.apple.com/documentation/servicemanagement/smappservice). Explain an approval or disabled status and respect it. |
| `VillageAgent` | One launchd-managed job per logged-in user. Own SQLite writes, clock, simulation, resource decisions, scene revisions, audio arbitration and the desktop windows. Use an AppKit accessory process without a Dock icon. Closing Settings leaves the chosen ambient mode available. |
| `Planner` | At most one replaceable local inference worker under the agent. No view loads weights or has a command to start inference. |
| `StillwickScene` | Shared Swift scene types, asset catalog and Metal renderer. No database or planner dependency. Compile into each presenting target so the saver can draw offline. |
| `Stillwick.saver` | Small, separately signed ScreenSaver.framework bundle. Read-only consumer inside a system host. Bundle a resting illustration that works with no companion installed. |

Use a single active world even if six views exist. Measure the initial Air profile with one animated display before qualifying additional displays under the same energy budget. A single eligible sound source follows the selected presentation. System Settings previews, stale views and fallback scenes remain silent.

## Surface contracts

### System screensaver

Follow Apple's [ScreenSaver framework](https://developer.apple.com/documentation/screensaver). Set the bundle's principal class to the Swift `ScreenSaverView` subclass with a stable Objective-C name. Initialize cheaply in `init(frame:isPreview:)`. Draw the bundled illustration immediately. Keep System Settings previews static, even when the agent is already running. Treat ambiguous preview status as a preview.

1. On a genuine `startAnimation()`, call the superclass, create a new presentation generation and asynchronously request a scene. Ignore duplicate starts for that generation.
2. Use the host's `animateOneFrame()` as the sole frame source. Request a suitable `animationTimeInterval` and enforce the actual frame cap by elapsed time. Never block this callback on IPC, disk or a GPU fence.
3. On `stopAnimation()`, invalidate the generation first, detach subscriptions, clear motion buffers and call the superclass. Repeat cleanup safely on detachment or loss of the session. Apple explicitly allows additional frame callbacks after stop. Drop late callbacks and replies before acquiring a drawable.
4. Input belongs to macOS. Dismiss immediately. Never hold the screen for a closing sequence, simulate a lock window, ask for credentials or prevent sleep.

### Optional desktop

Create one borderless, non-key, non-main window per selected display. Use `NSScreen.frame`, disable shadows and set `ignoresMouseEvents`. Test a level above [desktopWindow and below desktopIconWindow](https://developer.apple.com/documentation/coregraphics/cgwindowlevelkey). Start with [canJoinAllSpaces, stationary and ignoresCycle](https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct). Verify ordering on real Spaces and Stage Manager configurations. If Finder interaction fails, remove the overlay and reveal the user's untouched wallpaper. Apple's [desktop image API](https://developer.apple.com/documentation/appkit/nsworkspace/setdesktopimageurl(_:for:options:)) is suitable only for an explicit still-image option.

Reconcile windows on display changes, including scale and mirroring. Remove obsolete instances before replacing them. Observe [window occlusion](https://developer.apple.com/documentation/appkit/nswindow/didchangeocclusionstatenotification), screen sleep and session changes. A partially visible strip can count as visible.

Remember **Animate While I Work** separately from **Show Desktop Background** in the leaf menu. Leave it off by default. When enabled, waive the Finder and idle checks for visible desktop motion only. Keep the [power safeguards](03-idle-and-energy.md) and let the saver take over normally. In the default mode, settle on input. If still visible and safe, finish a cached gesture such as setting down a basket or sitting on the step. Then retain the frame and cease drawing.

### Watch and settings

Settings displays a still image. Watch is a separate, deliberately opened, ordinary window that can show live village life while focused. Minimize it, cover it, switch user or close it and its demand expires. Watch never overrides power, load or thermal limits. If the agent is disabled, offer the still preview and clear setup guidance.

## Prove the connection in the installed host

The app can control its helpers' entitlements. A saver inherits its [host's entitlements](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution). Adding an app group to the saver bundle cannot establish access. [Apple DTS](https://developer.apple.com/forums/thread/839190) suggests a product-owned file and distributed notification for preferences. Test whether this extends to our small scene files. Treat both paths below as experiments.

| Probe | Implementation and acceptance test |
| --- | --- |
| Public XPC | Register the agent's Mach service. Connect from the installed saver in the same GUI session. Check peer signing requirements and user identity in both directions. The peer may be the Apple host, which does not identify the loaded plug-in. Expose only bounded, nonsensitive scene reads there. Reserve settings and world mutations for a separate authenticated app interface. Reject unexpected peers. Log denied lookup, interruption and reconnect results. |
| Atomic file | Independently publish a user-only file under `~/Library/Application Support/Stillwick/Presentation/`. Write a sibling temporary file, then atomically replace it. Send a coalesced distributed notification with no payload. Read only the agreed path, once on start and on eligible invalidations. Reject links, wrong ownership, invalid lengths and malformed data. Never poll or reach into Apple's containers. |
| Both unavailable | Show a validated resting frame or the bundled illustration. Record the unsupported mode in Settings. A successful file read establishes data access only. It cannot by itself establish demand for live simulation. |

Start with a 256 KiB scene cap. Include schema and art versions, world ID, agent session ID, revision, capture time, resident poses and short motion segments referencing bundled asset IDs. Exclude journal text, personal details, executable content and external URLs. Check bounds before allocation. Discard out-of-order revisions within a session. On incompatible versions clear interpolation state and select the bundled still. Test truncation, old files after restart, invalid asset IDs, dropped notifications and an agent upgrade during display.

## Separate world permission from permission to draw

The agent decides whether any eligible presenter warrants world time. For each presenter it separately issues a short-lived permission keyed by agent session, view ID, generation and display. Check the monotonic expiry immediately before submitting GPU work. Use [MTKView explicit drawing](https://developer.apple.com/documentation/metalkit/mtkview) with `isPaused = true` and `enableSetNeedsDisplay = false`. A retained resting image needs a redraw only after an actual invalidation such as a resize.

An active connection, repeated callbacks, new scene revision or heartbeat cannot renew a permission. Combine independently available display, session, activity and resource signals with host lifecycle evidence. If a hidden saver cannot be distinguished reliably, allow only a finite prepared sequence followed by a still. Never keep the world running on its behalf. A missed stop must terminate drawing by expiry even while another presenter legitimately keeps the world alive.

## Release gates

1. **Harness.** Exercise duplicate starts, repeated stops, callbacks after stop and an old reply arriving after restart. Verify zero new GPU submissions from a revoked generation. Ensure a second desktop or saver does not create a second writer, model or sound stream.
2. **Installed host.** Run 100 start and dismissal cycles per supported OS build on the baseline machines. Include System Settings previews, lock and unlock, screen sleep, fast user switching, an interrupted agent and a deliberately stale saver while Watch runs. Check per-view signposts for the last draw, revocation, model admissions and audio cessation. Fail if there is continuing saver work two seconds after dismissal, unbounded memory growth or any delay to authentication.
3. **Desktop.** Drag icons, open Finder context menus and use Show Desktop, Mission Control, Spaces, Stage Manager and full-screen apps. Test display removal, external-only clamshell mode and reconnect. Confirm the original wallpaper reappears when disabled. Record supported surfaces separately for each OS, machine and display setup.
4. **Distribution.** Follow [Apple DTS guidance on traditional savers](https://developer.apple.com/forums/thread/805361). Sign nested code, the app and the saver with Developer ID Application. Enable Hardened Runtime for executables, use secure timestamps and verify signatures. [Notarize](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) the signed disk image, staple its ticket and exercise a quarantined download on a clean account. Test installation under `~/Library/Screen Savers/` and manual selection in System Settings. Uninstall should stop audio, remove windows, unregister the helper and remove only Stillwick's saver. Keep the village save unless the owner separately requests deletion.

Publish live-saver support only where state exchange, visible demand and shutdown all pass. A static fallback is useful protection for an unsupported host. It does not satisfy the live-saver release gate.
