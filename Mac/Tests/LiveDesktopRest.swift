import AppKit
import AVFoundation

extension LivePlayback {
    /// Simulate occlusion without hiding anything on the user's desktop.
    static func testDesktopRest() async throws {
        let session = VillageSession.shared
        let windows = StreetPanel.screens.compactMap { DesktopWindow.make(on: $0) }
        guard let first = windows.first else { throw Failure("No desktop windows") }
        defer {
            session.settle(removing: windows.map(\.scene))
            for window in windows { window.close() }
        }
        func apply(_ visible: [DesktopWindow], active: Bool, retry: Bool = false) {
            DesktopWindow.apply(windows, visible: visible, active: active, sound: false, retry: retry)
        }
        func hasActors(_ window: DesktopWindow) -> Bool {
            window.scene.layer?.sublayers?.contains { $0.name?.hasPrefix("Stillwick.") == true } == true
        }
        apply(windows, active: true)
        try await wait("Desktop did not start") {
            windows.allSatisfy { hasActors($0) && $0.scene.video.player?.rate == 1 }
        }
        let players = try windows.map { window -> AVQueuePlayer in
            guard let player = window.scene.video.player as? AVQueuePlayer else { throw Failure("Missing player") }
            return player
        }
        apply(windows, active: false)
        let frozen = session.runtime.state
        guard session.resting && windows.allSatisfy({ hasActors($0) }),
              players.allSatisfy({ $0.rate == 0 && $0.isMuted }) else {
            throw Failure("Visible panels did not settle together")
        }
        for window in windows { try checkRest(window.scene.video) }
        let others = Array(windows.dropFirst())
        apply(others, active: false)
        try stopped(first.scene.video, players[0])
        apply(windows, active: false)
        guard !hasActors(first), first.scene.video.player == nil,
              others.allSatisfy({ hasActors($0) }), session.runtime.state == frozen else {
            throw Failure("Uncover restored a stale actor or disturbed the paused neighbour")
        }
        apply(windows, active: true)
        try await wait("No fresh desktop on re-entry") {
            windows.allSatisfy { hasActors($0) && $0.scene.video.player?.rate == 1 }
        }
        first.scene.failPlayback()
        apply(windows, active: true)
        guard !first.isPlaying && !hasActors(first) && first.scene.video.player == nil,
              others.allSatisfy({ $0.isPlaying && $0.scene.video.player?.rate == 1 }) else {
            throw Failure("Terminal failure restarted or interrupted a neighbour")
        }
        for window in others { window.scene.failPlayback() }
        apply(windows, active: true)
        try await wait("Failed decoders kept a deadline") { session.resting && windows.allSatisfy { !$0.isPlaying } }
        apply(windows, active: true, retry: true)
        try await wait("Explicit retry did not start") {
            windows.allSatisfy { $0.scene.video.player?.rate == 1 }
        }
        apply([], active: false)
        try await wait("Covered desktop stayed active") { session.resting && session.visible.isEmpty }
        print("Shared freeze, hidden actor release, terminal poster and explicit retry passed")
    }
}
