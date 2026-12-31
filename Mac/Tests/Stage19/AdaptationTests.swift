import Foundation

/// Exercise the real planner, a fast and deliberately deterministic pipe,
/// two projections and an archive. The trials with weights are separate.
@main @MainActor enum AdaptationTests {
    static let streets = District([.market, .east, .west])
    static let program = #"""
    import json, sys
    def send(i, **fields):
        print(json.dumps(dict(id=i, phase="ready", memoryMB=21, activeMB=20, input=180 if i else 0,
              output=10 if i else 0, tenthsPerSecond=220, milliseconds=100, **fields)), flush=True)
    send(0)
    seen = set()
    for line in sys.stdin:
        row = json.loads(line)
        seq = row["id"]
        assert seq not in seen and row["reflection"]
        seen.add(seq)
        assert 2 <= len(row["options"]) <= 9
        if "forecast" in row:
            assert len(row["forecast"]["actions"]) == len(row["options"])
            assert set(row["dialogue"]) == {"asks","topic","tone"}
        send(seq, choice=0, aim="connect")
    """#

    static func main() async throws {
        try LearningTests.run()
        try await repeatedTurns()
        try consent()
        try publicTerms()
    }

    static func repeatedTurns() async throws {
        let files = FileManager.default
        let dir = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.createDirectory(at: dir, withIntermediateDirectories: false)
        defer { try? files.removeItem(at: dir) }
        let script = dir.appendingPathComponent("mock.py")
        try program.write(to: script, atomically: true, encoding: .utf8)
        let engine = LanguageEngine(LanguageModel(size: 14, python: URL(fileURLWithPath: "/usr/bin/python3"),
                                                  script: script, weights: dir))
        let worker = TeaWorker(planning: true, resources: StrategicPlanning(language: engine),
                               permitted: { true }, load: { 0.1 })
        defer { worker.stop() }
        let town = VillageState(seed: 71, streets: streets)
        var owner = VillageAgent(town, streets: streets)
        var early = owner, late = owner
        owner.start(0, streets: streets)
        early.start(0, streets: streets)
        late.start(0, streets: streets)
        engine.prepare()
        for _ in 0..<400 where engine.reading.phase == "loading" {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        precondition(engine.reading.phase == "ready")
        let opening = CognitionOpportunity.candidates(in: owner.state)
        precondition(opening.count >= 3)
        var count = 0
        for step in 1...105 {
            let t = Double(step) / 10
            owner.update(t)
            late.update(t + 1)
            if worker.sample(&owner, now: t) {
                guard let record = owner.state.reflections.last else { fatalError("No decision") }
                count += 1
                let wire = SceneReflection(record)!
                let copy = SceneReflection.read(wire.token[...])!
                early.projectReflection(copy)
                late.projectReflection(copy)
                late.projectReflection(copy)
                precondition(owner.state.valid && late.state.valid && late.state.reflections == owner.state.reflections)
                if count == 1 {
                    // Rebuild the queue with the first answer before asking someone else.
                    var next = owner.state
                    next.advance(CognitionRecord.spacing, streets: streets)
                    let stale = opening.first { $0.actor != record.actor }!
                    precondition(stale.makeRecord(in: next, choice: 0, aim: .connect, model: record.model) == nil)
                }
            }
            early.update(t)
            precondition(early.state == owner.state)
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        let rows = owner.state.reflections
        precondition(count == 3 && rows.count == 3 && worker.performance.reading.cognition?.runs == 3)
        precondition(Set(rows.map(\.actor)).count == 3 && CognitionOpportunity.candidates(in: owner.state).isEmpty)
        precondition(zip(rows, rows.dropFirst()).allSatisfy { $1.tick - $0.tick >= CognitionRecord.spacing })
        let restored = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(owner.state))
        precondition(restored == owner.state && restored.valid)
        precondition(CognitionBudget.reflectionWindow(tick: 460, remaining: 5, warmRate: 160) != nil)
        precondition(CognitionBudget.reflectionWindow(tick: 460, remaining: 5, warmRate: 159) == nil)
        print("Three distinct decisions in one slot, refreshed queue, stale prompts, duplicate, early and late replies passed")
    }

    static func publicTerms() throws {
        let town = VillageState(seed: 71, streets: streets)
        let issue = NegotiationIssue(id: 1, partner: 5, choices: [.acceptTask, .requestFee, .withdraw],
                                     context: "Private facts", topic: "A neighbour needs a delivery.",
                                     priority: 130, due: 9000, street: nil, helper: 2)
        let event = CognitionIssue(kind: .negotiation, priority: 130, partner: 5, negotiation: issue)
        let voice = town.minds.mind(2)!.traits
        let cue = DialogueCue(issue: event, voice: voice, choices: issue.choices, actor: 2, in: town)!
        let data = try JSONEncoder().encode(cue)
        precondition(!String(decoding: data, as: UTF8.self).contains(issue.context))
        func allowed(_ line: String, _ choice: Int) -> Bool {
            cue.grounded(line, for: issue.choices[choice], choice: choice, aim: .support)
        }
        precondition(allowed("Yes, I can bring them some food.", 0))
        precondition(!allowed("Yes, I'll share some of my food with you.", 0))
        precondition(allowed("Would one coin on delivery suit?", 1))
        precondition(!allowed("Would one coin in advance be fair?", 1))
        precondition(!allowed("Could I have two coins?", 1))
        precondition(!DialogueCue.consistent("I'll lend you one coin for the food.", with: .payFee))
        precondition(DialogueCue.consistent("Yes, one coin on delivery.", with: .payFee))
        precondition(!DialogueCue.consistent("Yes, I'll rearrange the garden as you suggested.", with: .agree))
        precondition(DialogueCue.consistent("Yes, let's try the new arrangement.", with: .agree))
        print("Public delivery speech distinguished sponsor and recipient and rejected changed terms")
    }

    static func consent() throws {
        var town = VillageState(seed: 71, streets: streets)
        let half = NeighbourShift.midpoint
        for _ in 0..<96 {
            if let item = CognitionOpportunity.candidates(in: town).first(where: { $0.kind == .initiative }) {
                let row = item.makeRecord(in: town, choice: 0, aim: .connect, model: "Qwen3 14B")!
                precondition(row.considered?.count == item.options.count && row.wireValid)
                var wrong = row
                wrong.agreement = 0
                precondition(!wrong.wireValid && !town.applyReflection(wrong))
                wrong = row
                wrong.considered = [.invite, .invite]
                precondition(!wrong.wireValid)
                wrong.considered = Array(row.considered!.reversed())
                precondition(!town.applyReflection(wrong))
                precondition(town.applyReflection(row))
                town.advance(CognitionRecord.spacing - 1, streets: streets)
                precondition(CognitionOpportunity.candidates(in: town).isEmpty)
                town.advance(1, streets: streets)
                let reply = CognitionOpportunity.candidates(in: town).first { $0.actor == row.partner }!
                precondition(reply.kind == .response && reply.turn == 1 && reply.partner == row.actor)
                let no = reply.makeRecord(in: town, choice: 3, aim: .provide, model: row.model)!
                precondition(town.applyReflection(no) && town.valid && town.social.commitments.last?.status == .declined)
                print("Separate same-slot consent, refusal and altered menus passed")
                return
            }
            town.advance(half, streets: streets)
        }
        fatalError("No initiative in fixture")
    }
}
