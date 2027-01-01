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

    static let environment = ProcessInfo.processInfo.environment

    struct Recording: Encodable {
        let village: VillageState
        let sample: LanguageReading
        let active: LanguageReading
        let activeFutures: Int
        let microseconds: Int
        let futures: Int
        let gpuPackets: [String]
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
        var resources: StrategicPlanning?
        if !overnight, let size = environment["STILLWICK_TEST_LLM"] {
            let script = URL(fileURLWithPath: environment["STILLWICK_SCRIPT"] ?? "Mac/Language/infer.py")
            let model = LanguageModel.installed(size == "14" ? .full : .compact, script: script)!
            let engine = LanguageEngine(model)
            engine.prepare()
            let timeout = now + 32
            while engine.reading.phase == "loading", now < timeout { step() }
            precondition(engine.reading.phase == "ready")
            resources = StrategicPlanning(language: engine)
        }
        let worker = TeaWorker(planning: true, meter: gpu ? IntentionMeter() : nil,
                               resources: resources, permitted: { true })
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
        if let engine = resources?.language {
            precondition(engine.reading.phase == "paused")
            precondition(stopped.thoughts.count == 1 && stopped.thoughts == seen.state.thoughts)
            print("Relayed and saved", stopped.thoughts[0])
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
        var active: AIReading?, packets = [String]()
        while now < deadline {
            step()
            view.renew()
            view.sample(now)
            guard let reading = view.reading else { continue }
            if let packet = reading.performanceToken, packets.last != packet { packets.append(packet) }
            if let sample = reading.language, sample.phase == "thinking", sample.output > 0 { active = reading }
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
            if view.state.post.pending != nil, environment["STILLWICK_TEST_LLM"] != nil {
                guard let sample = reading.language, let active, sample.phase == "ready",
                      sample.output > 0, sample.tenthsPerSecond > 0, view.state.thoughts.count == 1
                else { preconditionFailure("Missing live model response on the reader") }
                if let path = environment["STILLWICK_LANGUAGE_PROOF"] {
                    let proof = Recording(village: view.state, sample: sample, active: active.language!,
                                          activeFutures: active.liveFutures, microseconds: us,
                                          futures: reading.futures, gpuPackets: packets)
                    try JSONEncoder().encode(proof).write(to: URL(fileURLWithPath: path), options: .atomic)
                }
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
