import Foundation

/// Optional recording from a disposable village. Each preview draws
/// only the measurements and retained journal rows from that run.
struct FeedLanguageProof: Decodable {
    let village: VillageState
    let sample: LanguageReading
    let active: LanguageReading?
    let activeVillage: VillageState?
    let futures: Int?
    let microseconds: Int?
    let activeFutures: Int?
    let gpuPackets: [String]?

    struct Moment {
        let performance: AIPerformance
        let trace: FeedGPUTrace
        let entries: [FeedChange]
    }

    static func load() throws -> Self? {
        guard let path = ProcessInfo.processInfo.environment["STILLWICK_LANGUAGE_PROOF"] else { return nil }
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let run = try JSONDecoder().decode(Self.self, from: data)
        precondition(run.village.valid && run.sample.packet != nil && run.sample.phase == "ready")
        precondition(run.village.thoughts.contains { run.village.lineage.person($0.actor) != nil }
                     || run.village.reflections.contains { $0.text(in: run.village.lineage) != nil })
        if let active = run.active { precondition(active.packet != nil && active.phase == "thinking") }
        if let state = run.activeVillage {
            precondition(state.valid && state.village == run.village.village && state.elapsed <= run.village.elapsed)
        }
        print("Local model proof", run.sample.model, run.village.thoughts.count, "plans,",
              run.village.reflections.count, "reflections")
        return run
    }

    func moment(_ language: LanguageReading) -> Moment {
        let thinking = language.phase == "thinking"
        let packets = (gpuPackets ?? []).map { packet in
            AIReading(performanceFields: packet.split(separator: ".")[...])!
        }
        let end = packets.lastIndex(where: { $0.language == language })
            ?? (thinking ? packets.lastIndex(where: { $0.searching && $0.liveFutures == activeFutures })
                         : packets.indices.last)
        var trace = FeedGPUTrace()
        if let end {
            for packet in packets[...end] { trace.receive(packet.gpu) }
        }
        let latest = end.map { packets[$0] }
        var planner = AIPerformance()
        if let elapsed = latest?.microseconds ?? (thinking ? nil : microseconds) {
            planner.record(seconds: Double(elapsed) / 1_000_000, futures: latest?.futures ?? futures ?? 0)
        }
        let count = thinking ? activeFutures ?? (latest?.searching == true ? latest?.liveFutures : nil) : nil
        let performance = planner.snapshot(busyMicroseconds: latest?.busyMicroseconds ?? 0,
                                           searching: count != nil, liveFutures: count ?? 0,
                                           gpu: latest?.gpu, language: language, cognition: latest?.cognition)
        precondition(performance.reading.performanceToken != nil)
        // Stage 16 recordings predate the separate live projection.
        let entries = FeedChange.recent(thinking ? activeVillage ?? village : village).filter {
            guard thinking && activeVillage == nil else { return true }
            return ![.reflection, .commitment, .negotiation].contains($0.source) &&
                !($0.source == .plan && $0.tick == village.thoughts.last?.tick)
        }
        return Moment(performance: performance, trace: trace, entries: entries)
    }
}
