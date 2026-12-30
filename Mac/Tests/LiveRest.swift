import AppKit
import AVFoundation

extension LivePlayback {
    /// One suspending wait. Do not wake the process to sample paused scenes.
    /// The power plan's ten-minute target is diagnostic, not a hardware claim.
    static func traceRest(_ views: [SkygardenView], seconds: Int) async throws {
        let session = VillageSession.shared
        let pause = ProcessInfo.processInfo.systemUptime
        session.settle(holding: views)
        let elapsed = ProcessInfo.processInfo.systemUptime - pause
        print(String(format: "Synchronous pause %.1f ms", elapsed * 1000), LiveResources())
        try await measureRest(views, seconds: seconds)
    }

    static func measureRest(_ views: [SkygardenView], seconds: Int) async throws {
        // Doors and props can move beneath several empty positioning layers.
        // Inspect masks as well, without polling during the rest interval.
        func still(_ layer: CALayer) -> Bool {
            guard layer.animationKeys()?.isEmpty ?? true else { return false }
            if let mask = layer.mask, !still(mask) { return false }
            return (layer.sublayers ?? []).allSatisfy(still)
        }
        let session = VillageSession.shared
        let frozen = session.runtime.state
        // The apprentice remains on duty during an outing. The market
        // drawing disappears between leaving the gate and returning.
        let span = frozen.schedule.activity(at: frozen.phase)
        var away = frozen.onDuty(.apprentice) == nil
        if !away, span.action == .east || span.action == .west {
            let plan = span.action == .east ? EastWalk.plan : WestWalk.plan
            let rate = Double(StreetJourney.fps)
            let leave = span.begin + Int((plan.leave.duration * rate).rounded())
            let back = span.end - Int((plan.returnHome.duration * rate).rounded())
            away = (leave..<back).contains(frozen.phase)
        }
        // Let any outstanding AVFoundation work drain before the measurement.
        try await Task.sleep(for: .seconds(1))
        func inspect() throws -> [CMTime] {
            guard session.resting, session.runtime.state == frozen, session.visible.isEmpty else {
                throw Failure("Paused world advanced or retained a deadline")
            }
            return try views.map { view in
                try checkRest(view.video, offDuty: away)
                guard let player = view.video.player, player.rate == 0, player.isMuted,
                      player.currentTime().isNumeric else { throw Failure("Resting film still active") }
                for root in view.layer?.sublayers ?? [] where root.name?.hasPrefix("Stillwick.") == true {
                    guard still(root) else {
                        throw Failure("Resting village retained animation keys")
                    }
                }
                return player.currentTime()
            }
        }
        let positions = try inspect()
        print("Resting for", seconds, "s at tick", frozen.elapsed, LiveResources())
        fflush(stdout)
        let initial = LiveResources()
        let start = ProcessInfo.processInfo.systemUptime
        let quiet = clock()
        try await Task.sleep(for: .seconds(seconds), clock: .suspending)
        let cost = Double(clock() - quiet) / Double(CLOCKS_PER_SEC)
        let duration = ProcessInfo.processInfo.systemUptime - start
        let final = LiveResources()
        guard try inspect() == positions, duration >= Double(seconds) - 0.05 else {
            throw Failure("A resting movie advanced or test interval was incomplete")
        }
        print(String(format: "Resting %.2f s, CPU %.4f s (%.4f%% of one core), clocks unchanged",
                     duration, cost, 100 * cost / duration))
        print("End of rest", final)
        print("Process wakeups during rest", final.interrupts - initial.interrupts, "interrupt,",
              final.idleWakeups - initial.idleWakeups, "package idle")
    }
}
