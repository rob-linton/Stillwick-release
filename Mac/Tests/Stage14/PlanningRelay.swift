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
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.PlanningTest." + UUID().uuidString
        var initial = VillageState(seed: 71, streets: streets)
        initial.setPace(.generations)
        let history = initial.advance(NeighbourShift.midpoint, streets: streets)
        try VillageLedger(directory: root).commit(initial, events: history)
        let worker = TeaWorker(planning: true, permitted: { true })
        let owner = VillageRuntime(source: { nil })
        try owner.activate(support: root, channel: channel, streets: streets,
                           decisionWorker: worker) { $0 == streets }
        let child = Process()
        child.executableURL = URL(fileURLWithPath: args[0])
        child.arguments = [root.path, channel]
        try child.run()
        defer { if child.isRunning { child.terminate() } }
        let deadline = now + 9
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
        precondition(stopped.post.pending != nil && stopped.post.pending == seen.state.post.pending)
        owner.close()
        var saved = try VillageLedger(directory: root).restore()!
        var shown = seen.state
        precondition(saved == stopped && saved.valid && shown.valid)
        // The last frame and dismissal can differ by a few ticks. Compare
        // both timelines at 07:00, when the accepted ambition takes effect.
        saved.advance(NeighbourShift.duration - saved.elapsed, streets: streets)
        shown.advance(NeighbourShift.duration - shown.elapsed, streets: streets)
        precondition(saved == shown && saved.valid && saved.post.goals.last?.learned == true)
        print("Owner and projection agreed on", seen.futures, "futures in", seen.microseconds,
              "µs and the saved morning plan. Main loop samples during planning", responsive)
    }

    static func project(_ root: URL, channel: String) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        let deadline = now + 6
        while now < deadline {
            step()
            view.renew()
            view.sample(now)
            guard view.state.post.pending != nil, let reading = view.reading,
                  let us = reading.microseconds, reading.futures > 0 else { continue }
            precondition(view.playing && view.projection && view.performance == nil && reading.enabled)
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
