import AppKit
import AVFoundation

/// Keep numeric observations only. Retaining even one old AVPlayerItem
/// or image here would distort the memory check after dismissal.
@MainActor
struct SoakTrace {
    private struct Film {
        var queue: ObjectIdentifier?
        var last = -1.0
        var progressed = 0.0
        var loops = 0

        @MainActor mutating func sample(_ view: SkygardenView, at now: Double) throws {
            guard let layer = view.layer, view.video.superlayer === layer,
                  view.video.frame.contains(view.bounds), view.video.videoGravity == .resizeAspectFill,
                  let player = view.video.player, queue == nil || queue == ObjectIdentifier(player) else {
                throw Failure("Missing layer, wrong crop or replaced queue on \(view.panel)")
            }
            if queue == nil {
                queue = ObjectIdentifier(player)
                progressed = now
            }
            let time = player.currentTime()
            if player.rate > 0, view.video.isReadyForDisplay, time.isNumeric {
                let seconds = time.seconds
                if last - seconds > 5 { loops += 1 }
                if seconds > last || last - seconds > 5 { progressed = now }
                last = seconds
            }
            guard now - progressed < 3 else { throw Failure("Stalled movie on \(view.panel)") }
        }
    }

    private var films = [StreetPanel: Film]()
    private var movement = LiveStreetTrace()
    private var writer, reader: VillageState
    private var skew = 0
    private let start = ProcessInfo.processInfo.systemUptime
    private let cpu = clock()
    private let initial = LiveResources()
    private let firstTick: Int
    private var samples = [Double]()
    private var peakRSS = 0.0

    init(start state: VillageState, readyAt tick: Int) {
        writer = state
        reader = state
        // Measure drift after both films are ready. Replay still covers startup.
        firstTick = tick
    }

    mutating func sample(_ views: [SkygardenView], writer saved: VillageState,
                         reader projected: VillageState, at now: Double) throws {
        skew = max(skew, abs(saved.elapsed - projected.elapsed))
        let ticks = Int((now - start) * Double(VillageClock.rate))
        guard skew < 120, saved.elapsed >= writer.elapsed, projected.elapsed >= reader.elapsed,
              abs(saved.elapsed - firstTick - ticks) < 120 else { throw Failure("Village clocks diverged") }
        writer.advance(saved.elapsed - writer.elapsed, streets: .east)
        reader.advance(projected.elapsed - reader.elapsed, streets: .east)
        guard saved == writer, projected == reader, saved.valid, projected.valid else {
            throw Failure("Clock, booking or stock disagreed with replay")
        }
        try movement.observe(views, state: projected)
        for view in views { try films[view.panel, default: Film()].sample(view, at: now) }
        let usage = LiveResources()
        samples.append(usage.footprint)
        peakRSS = max(usage.rss, peakRSS)
    }

    func finish() throws {
        let elapsed = ProcessInfo.processInfo.systemUptime - start
        let cost = Double(clock() - cpu) / Double(CLOCKS_PER_SEC)
        let final = LiveResources()
        guard samples.count >= 450, let market = films[.market], let east = films[.east],
              market.loops >= 12, east.loops >= 5 else { throw Failure("Missing samples or film loops") }
        try movement.verifyPair()
        let values = samples.sorted()
        let median = (values[values.count / 2] + values[(values.count - 1) / 2]) / 2
        let p95 = values[Int(ceil(0.95 * Double(values.count))) - 1]
        print("Loops market", market.loops, "East", east.loops, "maximum clock skew", skew,
              "interrupt wakeups", final.interrupts - initial.interrupts,
              "package idle wakeups", final.idleWakeups - initial.idleWakeups)
        print(String(format: "%.2f s, %.3f CPU s, %.2f%% of one core, %d samples, median %.1f, p95 %.1f, max %.1f MiB, peak RSS %.1f MiB",
                     elapsed, cost, 100 * cost / elapsed, values.count, median, p95, values.last!, peakRSS))
    }
}
