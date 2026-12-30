import AppKit
import AVFoundation

extension LivePlayback {
    /// Keep the windows and paused movies alive as on a visible desktop.
    /// Time only the synchronous operation, without printing or flushing in it.
    static func testPauses(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        var durations = [Double]()
        func stages(_ view: SkygardenView) -> [CALayer] {
            view.layer?.sublayers?.filter { $0.name?.hasPrefix("Stillwick.") == true } ?? []
        }
        for cycle in 1...10 {
            guard PowerPolicy.permitsMotion else { throw Failure("Power policy changed") }
            let held = views.flatMap(stages)
            let start = CACurrentMediaTime()
            let tick = session.runtime.state.elapsed
            views.forEach { $0.play(sound: false) }
            try await wait("Movies or new village layers missing", attempts: 160) {
                session.runtime.playing && held.allSatisfy { $0.superlayer == nil } &&
                    views.allSatisfy { !$0.isHidden && !stages($0).isEmpty &&
                        $0.video.isReadyForDisplay && $0.video.player?.rate == 1 && $0.video.player?.isMuted == true }
            }
            let ready = CACurrentMediaTime() - start
            try await Task.sleep(for: .milliseconds(300))
            let before = LiveResources()
            let pause = CACurrentMediaTime()
            session.settle(holding: views)
            let elapsed = (CACurrentMediaTime() - pause) * 1000
            let after = LiveResources()
            let state = session.runtime.state
            durations.append(elapsed)
            guard state.elapsed > tick, session.resting, views.allSatisfy({
                $0.video.player?.rate == 0 && $0.video.player?.isMuted == true && !stages($0).isEmpty
            }) else { throw Failure("World or queues failed to settle together") }
            for root in views.flatMap(stages) {
                for layer in [root] + (root.sublayers ?? []) + [root.mask].compactMap({ $0 }) {
                    guard layer.animationKeys()?.isEmpty ?? true else { throw Failure("Paused animation") }
                }
            }
            try await Task.sleep(for: .milliseconds(500))
            let rest = LiveResources()
            print(String(format: "Cycle %d, ready %.2f s, pause %.1f ms, RSS %.1f → %.1f → %.1f MiB, peak footprint %.1f MiB",
                         cycle, ready, elapsed, before.rss, after.rss, rest.rss, rest.peakFootprint))
            fflush(stdout)
            guard session.runtime.state == state, rest.rss < 600, before.rss < 2300 else {
                throw Failure("Resting world advanced or held excess memory")
            }
        }
        durations.sort()
        print(String(format: "Synchronous pause median %.1f ms, worst %.1f ms",
                     (durations[4] + durations[5]) / 2, durations.last!))
    }
}
