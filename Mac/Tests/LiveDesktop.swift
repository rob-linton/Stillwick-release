import AppKit
import AVFoundation

extension LivePlayback {
    static func testDesktop() async throws {
        let desktop = DesktopController()
        defer { desktop.stop() }
        desktop.enabled = true
        let windows = NSApp.windows.compactMap { $0 as? DesktopWindow }.filter(\.isVisible)
        guard windows.count == StreetPanel.screens.count,
              Set(windows.compactMap(\.screen)).count == windows.count else {
            throw Failure("Unexpected desktop window count \(windows.count)")
        }
        try await wait("Expose each desktop and try again") {
            windows.allSatisfy { $0.occlusionState.contains(.visible) }
        }
        desktop.preview()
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
        print("Desktop passed on \(windows.count) display(s), including teardown")
    }
}
