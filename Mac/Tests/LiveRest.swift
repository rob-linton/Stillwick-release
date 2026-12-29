import AppKit
import AVFoundation

extension LivePlayback {
    /// One suspending wait. Do not wake the process to sample paused scenes.
    /// The power plan's ten-minute target is diagnostic, not a hardware claim.
    static func traceRest(_ views: [SkygardenView], seconds: Int) async throws {
        let session = VillageSession.shared
        session.settle(holding: views)
        let frozen = session.runtime.state
        // Let any outstanding AVFoundation work drain before the measurement.
        try await Task.sleep(for: .seconds(1))
        func inspect() throws -> [CMTime] {
            guard session.resting, session.runtime.state == frozen, session.visible.isEmpty else {
                throw Failure("Paused world advanced or retained a deadline")
            }
            return try views.map { view in
                try checkRest(view.video)
                guard let player = view.video.player, player.rate == 0, player.isMuted,
                      player.currentTime().isNumeric else { throw Failure("Resting film still active") }
                for root in view.layer?.sublayers ?? [] where root.name?.hasPrefix("Stillwick.") == true {
                    let layers = [root] + (root.sublayers ?? []) + [root.mask].compactMap { $0 }
                    guard layers.allSatisfy({ $0.animationKeys()?.isEmpty ?? true }) else {
                        throw Failure("Resting village retained animation keys")
                    }
                }
                return player.currentTime()
            }
        }
        let positions = try inspect()
        let initial = sampleRSS()
        print(String(format: "Resting for %d s at tick %d, RSS %.1f MiB", seconds, frozen.elapsed, initial))
        fflush(stdout)
        let start = ProcessInfo.processInfo.systemUptime
        let quiet = clock()
        try await Task.sleep(for: .seconds(seconds), clock: .suspending)
        let cost = Double(clock() - quiet) / Double(CLOCKS_PER_SEC)
        let duration = ProcessInfo.processInfo.systemUptime - start
        guard try inspect() == positions, duration >= Double(seconds) - 0.05 else {
            throw Failure("A resting movie advanced or test interval was incomplete")
        }
        print(String(format: "Resting %.2f s, RSS %.1f MiB, CPU %.4f s (%.4f%% of one core), clocks unchanged",
                     duration, sampleRSS(), cost, 100 * cost / duration))
    }
}
