import Foundation

/// Real owner and reader processes, using only a private ledger and channel.
@main @MainActor enum PlanningRelay {
    static let streets = District([.market, .east])
    static var now: Double { ProcessInfo.processInfo.systemUptime }
    static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.015)) }

    struct Observation: Codable {
        let state: VillageState
        let microseconds: Int
        let busy: Int
        let futures: Int
    }

    static func main() throws {
        let args = CommandLine.arguments
        if args.count == 3 {
            try project(URL(fileURLWithPath: args[1]), channel: args[2])
            return
        }
        try verify(overnight: false)
        try verify(overnight: true)
        try interrupt()
    }

    static func verify(overnight: Bool) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.PlanningTest." + UUID().uuidString
        var initial = VillageState(seed: 71, streets: streets)
        initial.setPace(.generations)
        let history = initial.advance((overnight ? 37 : 1) * NeighbourShift.midpoint, streets: streets)
        try VillageLedger(directory: root).commit(initial, events: history)
        // Opt in on AC for a hardware trial with the same renewal cadence.
        let gpu = ProcessInfo.processInfo.environment["STILLWICK_TEST_GPU"] == "1"
        let worker = TeaWorker(planning: true, meter: gpu ? IntentionMeter() : nil, permitted: { true })
        let owner = VillageRuntime(source: { nil })
        try owner.activate(support: root, channel: channel, streets: streets,
                           decisionWorker: worker) { $0 == streets }
        let child = Process()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = [root.path, channel]
        try child.run()
        defer { if child.isRunning { child.terminate() } }
        let deadline = now + 16
        var responsive = 0
        while now < deadline && (child.isRunning || owner.reserved) {
            step()
            if worker.working { responsive += 1 }
        }
        precondition(!child.isRunning && child.terminationStatus == 0 && !owner.reserved)
        let data = try Data(contentsOf: root.appendingPathComponent("observation.json"))
        let seen = try JSONDecoder().decode(Observation.self, from: data)
        let measured = worker.performance
        precondition(measured.count == 1 && measured.reading.futures == seen.futures && seen.futures > 0)
        precondition(measured.reading.microseconds == seen.microseconds && seen.microseconds > 0)
        precondition(measured.reading.busyMicroseconds == seen.busy && seen.busy == seen.microseconds)
        precondition(seen.microseconds < 50_000 || responsive > 1)
        let stopped = owner.state
        if overnight {
            precondition(stopped.outlook.signal != nil && stopped.outlook == seen.state.outlook)
        } else {
            precondition(stopped.post.pending != nil && stopped.post.pending == seen.state.post.pending)
        }
        owner.close()
        var saved = try VillageLedger(directory: root).restore()!
        var shown = seen.state
        precondition(saved == stopped && saved.valid && shown.valid)
        // Compare both timelines when the decision takes effect.
        let end = (overnight ? 83 : 2) * NeighbourShift.midpoint
        saved.advance(end - saved.elapsed, streets: streets)
        shown.advance(end - shown.elapsed, streets: streets)
        precondition(saved == shown && saved.valid)
        if overnight {
            precondition(saved.outlook.settled && !saved.outlook.history.isEmpty)
        } else {
            precondition(saved.post.goals.last?.learned == true)
        }
        print(overnight ? "Overnight" : "Morning", "owner and projection agreed on", seen.futures,
              "futures in", seen.microseconds, "µs, main loop samples", responsive)
    }

    /// Lose eligibility while a group is already evaluating. The owner
    /// must drain the task without saving a label or a successful reading.
    static func interrupt() throws {
        final class Permit { var enabled = true }
        let permit = Permit()
        let worker = TeaWorker(planning: true, permitted: { permit.enabled })
        var initial = VillageState(seed: 71, streets: streets)
        initial.advance(NeighbourShift.midpoint, streets: streets)
        var agent = VillageAgent(initial, streets: streets)
        agent.start(0, streets: streets)
        precondition(!worker.sample(&agent, now: 0) && worker.working)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.075))
        permit.enabled = false
        let start = now
        precondition(!worker.sample(&agent, now: 0.1))
        while worker.working && now - start < 2 { step() }
        permit.enabled = true
        precondition(!worker.working && !worker.sample(&agent, now: 0.6))
        precondition(worker.performance.count == 0 && agent.state == initial)
        print("Eligibility withdrawal discarded the group after", Int((now - start) * 1000), "ms")
    }

    static func project(_ root: URL, channel: String) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        let deadline = now + 12
        var live = Set<Int>(), batches = [Int: Int]()
        while now < deadline {
            step()
            view.renew()
            view.sample(now)
            guard let reading = view.reading else { continue }
            if let gpu = reading.gpu { batches[gpu.batch] = gpu.microseconds }
            if reading.searching && reading.liveFutures > 0 { live.insert(reading.liveFutures) }
            guard view.state.post.pending != nil || view.state.outlook.signal != nil,
                  let us = reading.microseconds, reading.futures > 0 else { continue }
            precondition(view.playing && view.projection && view.performance == nil && reading.enabled)
            precondition(!reading.searching && reading.liveFutures == 0)
            if ProcessInfo.processInfo.environment["STILLWICK_TEST_GPU"] == "1" {
                print("Live CPU counts", live.sorted(), "Metal times in µs", batches.sorted { $0.key < $1.key }.map(\.value))
                precondition(!batches.isEmpty && !live.isEmpty && live.allSatisfy { $0 <= reading.futures })
            }
            let seen = Observation(state: view.state, microseconds: us,
                                   busy: reading.busyMicroseconds, futures: reading.futures)
            view.rest(now)
            precondition(view.reading == nil)
            try JSONEncoder().encode(seen).write(to: root.appendingPathComponent("observation.json"))
            return
        }
        preconditionFailure("Missing forecast reading or applied morning choice on a live renewal")
    }
}
