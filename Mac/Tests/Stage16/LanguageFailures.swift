import Foundation

/// Exercise the actual child-process boundary without MLX, model weights
/// or access to any installed village. Each case gets its own local child.
@main
enum LanguageFailures {
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static let mock = #"""
    import json, sys, time
    from pathlib import Path

    marker = Path(sys.argv[1])
    mode = marker.name
    def stall_once():
        if not marker.exists():
            marker.touch()
            time.sleep(15)

    def row(id, phase, count=0, **fields):
        return json.dumps(dict(id=id, phase=phase, input=120 if id else 0,
            output=count, tenthsPerSecond=75, milliseconds=10, memoryMB=32, **fields))

    if mode == "stallLoad":
        stall_once()
    print(row(0, "thinking" if mode == "badLoad" else "ready"))
    for line in sys.stdin:
        data = json.loads(line)
        i = data["id"]
        assert data["context"] and len(data["options"]) >= 2
        print(row(i, "thinking", 4))
        if mode in ("stallInference", "timeout"):
            stall_once()
        text = row(i + (mode == "wrongID"), "ready",
            data["tokens"] + 1 if mode == "tooMany" else 8,
            choice=len(data["options"]) if mode == "badChoice" else 1,
            aim="invent" if mode == "badAim" else "learn")
        if mode == "badJSON":
            text = "{"
        if mode == "partial":
            sys.stdout.write(text)
            break
        if mode == "oversize":
            # Whitespace keeps this valid JSON. The delimiter arrives
            # in a later read than the first 2048 bytes.
            text = text.ljust(2049)
        print(text)
    """#

    static func wait(until test: () -> Bool) async throws {
        let end = now + 6
        while !test() {
            precondition(now < end, "Timed out waiting for mock process")
            try await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    static func main() async throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fm.createDirectory(at: root, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: root) }
        let script = root.appendingPathComponent("reply.py")
        try mock.write(to: script, atomically: true, encoding: .utf8)
        func engine(_ mode: String) -> LanguageEngine {
            LanguageEngine(LanguageModel(size: 8, python: URL(fileURLWithPath: "/usr/bin/python3"),
                                         script: script, weights: root.appendingPathComponent(mode)))
        }
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        town.advance(NeighbourShift.midpoint, streets: streets)
        let menu = VillageDecision(town)!
        let brief = ThoughtBrief(menu, state: town, previous: [])!
        let revision = town.neighbourhood.revision
        let original = VillageForecast.Result(label: 0, visit: nil, futures: 0)
        let plan = VillageForecast(menu, in: town, streets: streets, original: original, limit: 9)!
        let rounds = [plan.round(0) { true }!]
        let baseline = plan.resolve(rounds)!

        for mode in ["badLoad", "badJSON", "partial", "wrongID", "badChoice", "badAim",
                     "tooMany", "timeout", "oversize"] {
            let worker = engine(mode)
            defer { worker.stop() }
            worker.prepare()
            try await wait { worker.reading.phase != "loading" }
            if mode != "badLoad" { precondition(worker.reading.phase == "ready", mode) }
            let result = await worker.infer(brief, revision: revision, deadline: now + 2.5)
            precondition(result == nil && worker.reading.phase == "unavailable", mode)
            precondition(plan.resolve(rounds, metal: nil, brief: brief, answer: result) == baseline, mode)
            worker.prepare()
            precondition(worker.reading.phase == "unavailable", "Unexpected immediate retry for \(mode)")
        }
        print("Invalid startup, malformed replies, missing delimiter, wrong ID, invalid choice, aim, token count, deadline and row limit preserved the CPU decision")

        for mode in ["stallLoad", "stallInference"] {
            let worker = engine(mode)
            defer { worker.stop() }
            worker.prepare()
            var pending: Task<LanguageEngine.Answer?, Never>?
            if mode == "stallInference" {
                try await wait { worker.reading.phase == "ready" }
                pending = Task { await worker.infer(brief, revision: revision, deadline: now + 10) }
                try await wait { worker.reading.phase == "thinking" }
            }
            try await wait { fm.fileExists(atPath: worker.model.weights.path) }
            worker.stop()
            precondition(worker.reading.phase == "paused")
            worker.prepare()
            try await wait { worker.reading.phase == "ready" }
            if let pending {
                let stale = await pending.value
                precondition(stale == nil)
            }
            let answer = await worker.infer(brief, revision: revision, deadline: now + 5)
            precondition(answer?.choice == 1 && answer?.aim == .learn && answer?.model == "Qwen3 8B")
            precondition(worker.reading.phase == "ready" && worker.reading.output == 8)
        }
        print("Stopping during load or inference invalidated old work and allowed a fresh session")
    }
}
