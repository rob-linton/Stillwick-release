import AppKit
import AVFoundation

struct Failure: Error, CustomStringConvertible {
    let description: String
    init(_ message: String) { description = message }
}

/// Opt-in, temporary AppKit host. No menu, installation or preference writes.
@main
@MainActor
struct LivePlayback {
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        Task {
            do {
                guard !StreetPanel.screens.isEmpty else { throw Failure("No active screen") }
                if let reason = PowerPolicy.reason { throw Failure("Motion unavailable • \(reason)") }
                if CommandLine.arguments.contains("--soak") {
                    try await testSoak()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--cycles") {
                    try await testCycles()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--places") {
                    try await withPanels(testPlaces)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--post") {
                    try await withPanels(testPost)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--stories") {
                    try await withPanels(testStories)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--economy") {
                    try await withPanels(testEconomy)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--seasons") {
                    try await withPanels(testSeasons)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--families") {
                    try await withPanels(testFamilies)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--social") {
                    try await withPanels(testSocial)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--work") {
                    try await withPanels(testWork)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--trade") {
                    try await withPanels(testTrade)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--audio-flow") {
                    try await withPanels(testAudioFlow)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--wakeups") {
                    try await withPanels(testWakeups)
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--pauses") {
                    try await withPanels(testPauses)
                    exit(EXIT_SUCCESS)
                }
                let longRest = CommandLine.arguments.contains("--rest")
                if longRest || CommandLine.arguments.contains("--village") {
                    try await withPanels { try await traceVillage($0, restSeconds: longRest ? 600 : 4) }
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--peers") {
                    try await LivePeers.run()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--streets") {
                    try await testStreets()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--continuity") {
                    try await testContinuity()
                    try await testRecoveredReply()
                    try await testInterruptedPlayback()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--projection") {
                    try await testProjection()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--queues") {
                    try await testQueues()
                    exit(EXIT_SUCCESS)
                }
                if CommandLine.arguments.contains("--remote") {
                    try await testRemote(sound: CommandLine.arguments.contains("--sound"))
                    exit(EXIT_SUCCESS)
                }
                try await testDesktop()
                try await testSaver()
                exit(EXIT_SUCCESS)
            } catch {
                fputs("Live playback check failed • \(error)\n", stderr)
                exit(EXIT_FAILURE)
            }
        }
        app.run()
    }

    static func videoLayer(in scene: NSView) throws -> AVPlayerLayer {
        scene.layoutSubtreeIfNeeded()
        scene.displayIfNeeded()
        guard let layer = scene.layer, layer.contents != nil,
              let video = layer.sublayers?.compactMap({ $0 as? AVPlayerLayer }).first,
              video.frame.contains(scene.bounds), video.videoGravity == .resizeAspectFill else {
            throw Failure("Missing poster or incorrectly sized video layer")
        }
        return video
    }

    static func playing(_ video: AVPlayerLayer, on screen: NSScreen) async throws -> AVQueuePlayer {
        let expected = StreetPanel.panel(for: screen).rawValue + ".mp4"
        try await wait("No moving frames for \(expected). Keep the screen visible and avoid input.") {
            video.isReadyForDisplay && (video.player?.currentTime().seconds ?? 0) > 0.3
        }
        guard let player = video.player as? AVQueuePlayer, player.rate > 0, player.isMuted,
              !player.preventsDisplaySleepDuringVideoPlayback,
              let asset = player.currentItem?.asset as? AVURLAsset,
              asset.url.lastPathComponent == expected else {
            throw Failure("Wrong movie, audio or sleep policy for \(expected)")
        }
        try await checkResident(video, panel: StreetPanel.panel(for: screen))
        print("Decoded \(expected) silently with display sleep allowed")
        return player
    }

    static func stopped(_ video: AVPlayerLayer, _ player: AVQueuePlayer) throws {
        guard video.player == nil, player.rate == 0, player.items().isEmpty, walkStage(video) == nil else {
            throw Failure("Player remained attached or queued after stop")
        }
    }

    static func wait(_ message: String, attempts: Int = 100, until ready: () -> Bool) async throws {
        for _ in 0..<attempts {
            if ready() { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw Failure(message)
    }
}
