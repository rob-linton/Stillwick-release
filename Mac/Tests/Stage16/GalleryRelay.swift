import AppKit

/// Same morning and private two-process handoff as PlanningRelay. This
/// recorder also retains the times of changes and works without a model.
struct GalleryRecording: Codable {
    let village: VillageState
    let sample: LanguageReading?
    let active: LanguageReading?
    let activeFutures: Int?
    let microseconds: Int?
    var activeVillage: VillageState? = nil
    let futures: Int
    let gpuPackets: [String]
    let seconds: [Double]? // Older PlanningRelay recordings omit this.
}

struct GalleryError: Error {
    let message: String
    init(_ message: String) { self.message = message }
}

@main @MainActor
enum GalleryRelay {
    static let reflect = ProcessInfo.processInfo.environment["STILLWICK_REFLECT"] == "yes"
    static let streets = District([.market, .east])
    static var now: Double { ProcessInfo.processInfo.systemUptime }
    static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.015)) }

    static func main() {
        let args = CommandLine.arguments
        do {
            guard args.count == 5 else { throw GalleryError("Use recreate-gallery.sh") }
            let file = URL(fileURLWithPath: args[2])
            switch args[1] {
            case "receive": try receive(file, channel: args[3], output: URL(fileURLWithPath: args[4]))
            case "capture": try capture(file, size: args[3], script: URL(fileURLWithPath: args[4]))
            case "render":
                let recording = try JSONDecoder().decode(GalleryRecording.self, from: Data(contentsOf: file))
                try GalleryDial.render(recording, in: URL(fileURLWithPath: args[3]), movie: args[4] == "yes")
            default: throw GalleryError("Unknown recording operation")
            }
        } catch {
            let detail = (error as? GalleryError)?.message ?? String(describing: error)
            FileHandle.standardError.write(Data(("Gallery failed. " + detail + "\n").utf8))
            exit(1)
        }
    }

    private static func capture(_ file: URL, size: String, script: URL) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.Gallery." + UUID().uuidString
        var initial = VillageState(seed: 71, streets: streets)
        initial.setPace(.generations)
        var history = initial.advance(NeighbourShift.midpoint, streets: streets)
        if reflect {
            // Use a settled encounter between appointments. No fabricated
            // cognition or meter samples are inserted into the gallery.
            for _ in 0..<96 {
                history += initial.advance(NeighbourShift.midpoint, streets: streets)
                if initial.date.minute == 0, CognitionOpportunity.candidates(in: initial).first?.kind == .exchange {
                    break
                }
            }
            guard initial.date.minute == 0, CognitionOpportunity.candidates(in: initial).first?.kind == .exchange
            else { throw GalleryError("No eligible shared event in the test village.") }
        }
        try VillageLedger(directory: root).commit(initial, events: history)

        var engine: LanguageEngine?
        if size != "off" {
            guard let model = LanguageModel.installed(size == "14" ? .full : .compact, script: script) else {
                throw GalleryError("The requested MLX model or the required memory is unavailable. See Mac/Language/README.md.")
            }
            let worker = LanguageEngine(model)
            worker.prepare()
            let deadline = now + 32
            while worker.reading.phase == "loading", now < deadline { step() }
            guard worker.reading.phase == "ready" else { throw GalleryError("The local model did not load.") }
            engine = worker
        }
        defer { engine?.stop() }
        let worker = TeaWorker(planning: true, meter: IntentionMeter(),
                               resources: StrategicPlanning(language: engine), permitted: { true })
        let owner = VillageRuntime(source: { nil })
        try owner.activate(support: root, channel: channel, streets: streets, decisionWorker: worker) { $0 == streets }
        defer { owner.close() }
        let reader = Process()
        reader.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        reader.arguments = ["receive", root.path, channel, file.path]
        try reader.run()
        defer { if reader.isRunning { reader.terminate() } }
        let deadline = now + 17
        while now < deadline && (reader.isRunning || owner.reserved) { step() }
        guard !reader.isRunning, reader.terminationStatus == 0, !owner.reserved else {
            throw GalleryError("The isolated reader did not complete its handoff.")
        }
        let recording = try JSONDecoder().decode(GalleryRecording.self, from: Data(contentsOf: file))
        let decision = worker.performance.reading
        guard decision.futures == recording.futures, decision.microseconds == recording.microseconds,
              owner.state.thoughts == recording.village.thoughts,
              owner.state.reflections == recording.village.reflections,
              owner.state.social == recording.village.social,
              owner.state.post.pending == recording.village.post.pending else {
            throw GalleryError("The owner and projection disagreed.")
        }
        if let engine {
            guard let result = recording.sample, let live = recording.active,
                  result.model == engine.model.name, result.phase == "ready",
                  live.model == result.model, live.phase == "thinking",
                  (reflect ? recording.village.reflections.count : recording.village.thoughts.count) == 1 else {
                throw GalleryError("No confirmed model plan with both live and completed readings. Check the local model and available headroom.")
            }
            // Require the new measurements only for a fresh capture. Archived
            // recordings with just a session peak still replay through render.
            guard live.input > 0, live.input <= result.input, live.output > 0, result.output >= live.output,
                  live.milliseconds <= result.milliseconds, live.tenthsPerSecond > 0, result.tenthsPerSecond > 0,
                  live.activeMB != nil, result.activeMB != nil, live.memoryMB <= result.memoryMB else {
                throw GalleryError("Incomplete token, timing or MLX memory measurements from the model worker.")
            }
        } else if recording.sample != nil {
            throw GalleryError("Unexpected language reading during a model-free run.")
        }
        if let elapsed = recording.microseconds {
            print("Owner and reader agreed on", recording.futures, "futures in", elapsed, "µs")
        } else {
            print("Owner and reader agreed on a resident reflection.")
        }
    }

    private static func receive(_ root: URL, channel: String, output: URL) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        defer { view.rest(now) }
        let start = now
        var packets = [String](), offsets = [Double]()
        var active: AIReading?, activeVillage: VillageState?
        while now - start < 14.95 {
            step()
            view.renew()
            view.sample(now)
            guard view.projection, let reading = view.reading, let packet = reading.performanceToken else { continue }
            if packets.last != packet {
                offsets.append(now - start)
                packets.append(packet)
            }
            if let model = reading.language, model.phase == "thinking", model.output > 0 {
                active = reading
                activeVillage = view.state
            }
            if reflect {
                guard !view.state.reflections.isEmpty, reading.language?.phase == "ready",
                      reading.cognition?.runs == 1, (reading.cognition?.ageSeconds ?? 0) >= 1 else { continue }
            } else {
                guard reading.microseconds != nil, reading.futures > 0, !reading.searching,
                      view.state.post.pending != nil else { continue }
            }
            guard view.state.valid else { throw GalleryError("Invalid projection.") }
            let recording = GalleryRecording(village: view.state, sample: reading.language,
                active: active?.language, activeFutures: active?.searching == true ? active?.liveFutures : nil,
                microseconds: reading.microseconds, activeVillage: activeVillage,
                futures: reading.futures, gpuPackets: packets, seconds: offsets)
            try JSONEncoder().encode(recording).write(to: output, options: .atomic)
            return
        }
        throw GalleryError("Timed out before receiving a morning plan.")
    }
}
