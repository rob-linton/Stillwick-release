import AppKit
import AVFoundation

extension LivePlayback {
    static func testDesktop() async throws {
        let desktop = DesktopController()
        defer { desktop.stop() }
        // Use the first menu click from a disabled desktop. AppKit has not
        // necessarily published its initial window visibility yet.
        desktop.preview()
        let windows = NSApp.windows.compactMap { $0 as? DesktopWindow }.filter(\.isVisible)
        guard windows.count == StreetPanel.screens.count,
              Set(windows.compactMap(\.screen)).count == windows.count else {
            throw Failure("Unexpected desktop window count \(windows.count)")
        }
        try await wait("Expose each desktop and try again") {
            windows.allSatisfy { $0.occlusionState.contains(.visible) }
        }
        try await wait("First preview was lost while opening the windows") {
            windows.allSatisfy(\.isPlaying)
        }
        var checks = [(AVPlayerLayer, AVQueuePlayer)]()
        for window in windows {
            guard let screen = window.screen, window.frame == screen.frame,
                  window.ignoresMouseEvents, !window.canBecomeKey, !window.canBecomeMain,
                  window.level.rawValue > Int(CGWindowLevelForKey(.desktopWindow)),
                  window.level.rawValue < Int(CGWindowLevelForKey(.desktopIconWindow)) else {
                throw Failure("Desktop placement or click-through failed")
            }
            let video = try videoLayer(in: window.scene)
            let player = try await playing(video, on: screen)
            guard !checks.contains(where: { $0.1 === player }) else { throw Failure("Shared movie queue") }
            checks.append((video, player))
        }
        if windows.count > 1 {
            windows[0].orderOut(nil)
            try await wait("Hiding one panel did not withdraw just its own player") {
                checks[0].0.player == nil && checks.dropFirst().allSatisfy { $0.1.rate > 0 }
            }
            try stopped(checks[0].0, checks[0].1)
            windows[0].orderFrontRegardless()
            guard let screen = windows[0].screen else { throw Failure("Missing screen after return") }
            let fresh = try await playing(checks[0].0, on: screen)
            guard fresh !== checks[0].1 else { throw Failure("Reused a covered queue") }
            checks[0].1 = fresh
        }
        // Post in this process alone. Do not sleep the actual displays.
        let center = NSWorkspace.shared.notificationCenter
        center.post(name: NSWorkspace.screensDidSleepNotification, object: nil)
        try await wait("Display sleep did not stop playback") {
            checks.allSatisfy { $0.1.rate == 0 && $0.1.isMuted }
        }
        for (video, _) in checks { try checkRest(video) }
        center.post(name: NSWorkspace.screensDidWakeNotification, object: nil)
        try await Task.sleep(for: .milliseconds(150))
        guard checks.allSatisfy({ $0.1.rate == 0 }) else { throw Failure("Preview resumed after wake") }
        desktop.enabled = false
        for (video, player) in checks { try stopped(video, player) }
        guard windows.allSatisfy({ !$0.isVisible }) else { throw Failure("Desktop windows remained") }
        try await testContinuousDesktop(desktop)
        print("Desktop passed on \(windows.count) display(s), including teardown")
    }

    private static func testContinuousDesktop(_ desktop: DesktopController) async throws {
        desktop.animateWhileWorking = true
        desktop.enabled = true
        let windows = NSApp.windows.compactMap { $0 as? DesktopWindow }.filter(\.isVisible)
        guard windows.count == StreetPanel.screens.count else { throw Failure("Missing desktop") }
        try await wait("Visible desktops did not start immediately at normal speed") {
            windows.allSatisfy { $0.scene.video.player?.rate == 1 }
        }
        for window in windows { window.orderOut(nil) }
        try await wait("Covered desktops kept the village awake") {
            VillageSession.shared.resting && windows.allSatisfy { $0.scene.video.player == nil }
        }
        for window in windows { window.orderFrontRegardless() }
        try await wait("Revealing the desktop did not restore full motion") {
            windows.allSatisfy { $0.scene.video.player?.rate == 1 }
        }
        desktop.enabled = false
        let session = VillageSession.shared
        guard !session.runtime.playing, session.visible.isEmpty,
              windows.allSatisfy({ $0.scene.video.player == nil }) else {
            throw Failure("Desktop kept playing after disable")
        }
        // Turning the desktop off mid-load cancels any artwork decode.
        // The session releases the task when the utility thread returns.
        try await wait("Desktop decode did not drain") { session.resting }
        print("Continuous motion, full coverage and immediate return passed")
    }
}
