import Foundation
import SQLite3

/// Exercise the owner, projection and ledger with deterministic stand-ins
/// for completed inference and forecast scores. Never opens a live writer.
@main enum PlanReplay {
    static let half = NeighbourShift.midpoint
    static let streets = District([.market, .east])
    static let ticket = "BC7ED1A8-0039-4B89-A690-C391ECC8DDB6"
    static let answer = LanguageEngine.Answer(choice: 0, aim: .connect, model: "Qwen3 14B")

    static func main() throws {
        signals()
        try decisions()
        if let path = ProcessInfo.processInfo.environment["STILLWICK_STAGE15_SNAPSHOT"], !path.isEmpty {
            let dir = URL(fileURLWithPath: path, isDirectory: true)
            let file = dir.appendingPathComponent("Village.sqlite")
            try upgrade(FileManager.default.fileExists(atPath: file.path) ? file :
                        dir.appendingPathComponent("Stillwick/Village.sqlite"))
        }
    }

    static func signals() {
        let last = 1_000_000_000_000 / half
        var codes = Set<Int>()
        for revision in [1, last] {
            for slot in 0..<(9 * 6) {
                let visit = slot % 6
                for aim in MindAim.allCases {
                    for model in LanguageReading.models {
                        for changed in [false, true] {
                            let plan = LanguageDecision(revision: revision, label: slot / 6,
                                visit: visit == 0 ? nil : visit - 1, aim: aim, model: model, changed: changed)
                            let code = plan.signal!
                            precondition(codes.insert(code).inserted && LanguageDecision.read(code) == plan)
                            let wire = ticket + ".1." + String(code)
                            precondition(SceneSignal(.ack, object: wire)?.invitation == code)
                            precondition(SceneSignal(.pulse, object: wire) == nil)
                        }
                    }
                }
            }
        }
        func token(_ revision: Int = 1, _ label: Int = 0, _ visit: Int? = nil,
                   _ model: String = "Qwen3 8B") -> Int? {
            LanguageDecision(revision: revision, label: label, visit: visit, aim: .connect,
                             model: model, changed: false).signal
        }
        precondition(codes.count == 2160 && token(0) == nil && token(last + 1) == nil)
        precondition(token(1, -1) == nil && token(1, 9) == nil && token(1, 1, -1) == nil)
        precondition(token(1, 1, 5) == nil && token(1, 0, nil, "remote") == nil)
        for invalid in [Int.min, 0, codes.min()! - 1, codes.max()! + 1, Int.max] {
            precondition(LanguageDecision.read(invalid) == nil)
            precondition(SceneSignal(.ack, object: ticket + ".1." + String(invalid)) == nil)
        }
        let code = String(token()!)
        for suffix in [".0." + code, ".1.0" + code, ".1.+" + code, ".1." + code + ".1"] {
            precondition(SceneSignal(.ack, object: ticket + suffix) == nil)
        }
        print(codes.count, "unique plan signals at both revision limits")
    }

    /// Leave only a controlled margin between the first two tea guests.
    /// The secondary visit must still follow its own simulation score.
    static func comparison(_ state: VillageState, margin: Double) -> (VillageForecast, ThoughtBrief, [[Double]]) {
        let menu = VillageDecision(state)!
        guard case .tea(let request) = menu else { fatalError("Expected tea") }
        let original = VillageForecast.Result(label: 1, visit: request.visits.indices.first, futures: 0)
        let plan = VillageForecast(menu, in: state, streets: streets, original: original, limit: 25)!
        let brief = ThoughtBrief(menu, state: state, previous: state.thoughts)!
        let scores = plan.choices.enumerated().map { i, choice in
            let guest = choice.label == 0 ? 0 : choice.label == 1 ? margin : -10
            let visit = choice.visit == request.visits.indices.last ? 0.0 : -5.0
            return guest + visit - choice.preference - plan.personalScores[i]
        }
        return (plan, brief, [scores])
    }

    static func decisions() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(25 * half, streets: streets)
        // The regular test suite can also exercise a version 9 payload
        // with no backup. Only old saves may omit the thought history.
        var fields = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! [String: Any]
        fields.removeValue(forKey: "thoughts")
        let missing = try JSONSerialization.data(withJSONObject: fields)
        precondition((try? JSONDecoder().decode(VillageState.self, from: missing)) == nil)
        // A current village already has learned traits after twelve hours.
        // A version 9 village has no such evidence. Compare every field and
        // require empty defaults for all later ledgers.
        fields["schema"] = 9
        fields.removeValue(forKey: "social")
        fields.removeValue(forKey: "collective")
        fields.removeValue(forKey: "council")
        fields.removeValue(forKey: "reflections")
        let migrated = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: fields))
        fields["schema"] = VillageState.currentSchema
        fields["thoughts"] = [String]()
        fields["reflections"] = [String]()
        fields["social"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(SocialLedger()))
        fields["council"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(VillageCouncil()))
        fields["collective"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(CollectiveLedger()))
        let current = try JSONSerialization.jsonObject(with: JSONEncoder().encode(migrated)) as! NSDictionary
        precondition(migrated.valid && current.isEqual(to: fields))
        let (plan, brief, scores) = comparison(state, margin: 1.25)
        let baseline = plan.resolve(scores)!
        precondition(baseline.label == 1 && baseline.language == nil && baseline.visit != nil)
        precondition(plan.resolve([], metal: nil, brief: brief, answer: answer) == plan.original)
        for bad in [nil, LanguageEngine.Answer(choice: -1, aim: .learn, model: answer.model),
                    .init(choice: brief.options.count, aim: .create, model: answer.model),
                    .init(choice: 0, aim: .support, model: "unknown")] {
            precondition(plan.resolve(scores, metal: nil, brief: brief, answer: bad) == baseline)
        }
        let metal = MetalAssessment(adjustments: plan.choices.map { $0.label == 1 ? 0.5 : 0 },
                                    microseconds: 1, paths: 1)
        precondition(plan.resolve(scores, metal: metal, brief: brief, answer: answer) == baseline)
        let (_, _, distant) = comparison(state, margin: 10)
        precondition(plan.resolve(distant, metal: nil, brief: brief, answer: answer) == baseline)
        let winner = plan.resolve(scores, metal: nil, brief: brief, answer: answer)!
        let decision = winner.language!
        precondition(winner.label == 0 && winner.visit == baseline.visit && decision.changed)
        let intent = LocalDeliberation.appointment(plan.menu)
        var owner = VillageAgent(state, streets: streets)
        precondition(!intent.apply(winner, to: &owner))
        owner.start(0, streets: streets)
        var reader = owner, plain = owner
        let stale = LanguageDecision(revision: decision.revision + 48, label: 0, visit: winner.visit,
                                     aim: answer.aim, model: answer.model, changed: true)
        for invalid in [stale, LanguageDecision(revision: decision.revision, label: 8, visit: winner.visit,
                                                aim: answer.aim, model: answer.model, changed: false)] {
            let bad = VillageForecast.Result(label: invalid.label, visit: invalid.visit, futures: 1, language: invalid)
            precondition(!intent.apply(bad, to: &owner))
            reader.project(invalid.signal!)
        }
        for (label, visit) in [(1, winner.visit), (0, nil)] {
            let bad = VillageForecast.Result(label: label, visit: visit, futures: 1, language: decision)
            precondition(!intent.apply(bad, to: &owner))
        }
        precondition(reader.state == state && owner.state == state && owner.languageSignal == nil)
        precondition(intent.apply(winner, to: &owner) && !intent.apply(winner, to: &owner))
        let code = owner.languageSignal!
        reader.project(code)
        reader.project(code)
        precondition(reader.state == owner.state && owner.state.valid && owner.state.thoughts.count == 1)
        var sameBooking = winner
        sameBooking.language = nil
        precondition(intent.apply(sameBooking, to: &plain))
        var remembered = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(owner.state))
        var forgotten = plain.state
        remembered.advance(ThoughtRecord.day, streets: streets)
        forgotten.advance(ThoughtRecord.day, streets: streets)
        var late = VillageAgent(remembered, streets: streets)
        late.start(0, streets: streets)
        late.project(code)
        precondition(!intent.apply(winner, to: &late) && late.state == remembered && late.languageSignal == nil)
        let (next, fresh, near) = comparison(remembered, margin: 1.65)
        let (control, empty, same) = comparison(forgotten, margin: 1.65)
        let combined = next.resolve(near, metal: nil, brief: fresh, answer: answer)!
        precondition(combined.label == 0 && combined.language?.changed == true)
        precondition(control.resolve(same, metal: nil, brief: empty, answer: answer)?.label == 1)

        // At this narrower margin the saved prior alone would suffice.
        // Credit a change only if the fresh answer was decisive.
        let (_, _, narrow) = comparison(remembered, margin: 0.1)
        let fallback = next.resolve(narrow)!
        precondition(fallback.label == 1)
        precondition(next.resolve(narrow, metal: nil, brief: brief, answer: answer) == fallback)
        precondition(next.resolve(narrow, metal: nil, brief: fresh, answer: nil) == fallback)
        let continued = next.resolve(narrow, metal: nil, brief: fresh, answer: answer)!
        precondition(continued.label == 0 && continued.language?.changed == false)
        print("A saved intention tipped a close call. Stronger forecasts held and invalid or repeated replies had no effect.")
    }
}

extension PlanReplay {
    /// Compare the checkpoint before and after decoding, allowing only the
    /// version change and empty history. Open SQLite only on the private copy.
    static func migrated(_ ledger: VillageLedger) throws -> VillageState {
        var query: OpaquePointer?
        defer { sqlite3_finalize(query) }
        try ledger.check(sqlite3_prepare_v2(ledger.db, "SELECT state FROM village WHERE id=1", -1, &query, nil))
        precondition(sqlite3_step(query) == SQLITE_ROW)
        let data = Data(bytes: sqlite3_column_blob(query, 0)!, count: Int(sqlite3_column_bytes(query, 0)))
        let state = try ledger.restore()!
        precondition(state.valid && state.thoughts.isEmpty && state.schema == VillageState.currentSchema)
        var old = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        precondition(old["schema"] as? Int == 9 && old["thoughts"] == nil)
        old["schema"] = state.schema
        old["thoughts"] = [String]()
        old["reflections"] = [String]()
        old["social"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(SocialLedger()))
        old["council"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(VillageCouncil()))
        old["collective"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(CollectiveLedger()))
        let current = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! NSDictionary
        precondition(current.isEqual(to: old))
        return state
    }

    /// Pick legal options in rotation. A direct trial uses the same
    /// accept-and-project round trip as the owner and saver.
    static func replay(_ town: inout VillageState, _ lanes: District, index: Int) -> Bool {
        guard let menu = VillageDecision(town) else { return false }
        let brief = ThoughtBrief(menu, state: town, previous: town.thoughts)!
        let choice = index % brief.options.count
        let visit = menu.decide(VillageDecision.teaRank).1
        let answer = LanguageEngine.Answer(choice: choice, aim: MindAim.allCases[index % MindAim.allCases.count],
                                           model: LanguageReading.models[index % 2])
        let original = VillageForecast.Result(label: choice, visit: visit, futures: 0)
        let forecast = VillageForecast(menu, in: town, streets: lanes, original: original, limit: 25)!
        let scores = forecast.choices.enumerated().map { i, item in
            (item.visit == visit ? 0.0 : -5.0) - item.preference - forecast.personalScores[i]
        }
        let result = forecast.resolve([scores], metal: nil, brief: brief, answer: answer)!
        precondition(result.label == choice && result.visit == visit)
        var owner = VillageAgent(town, streets: lanes), reader = owner
        owner.start(0, streets: lanes)
        reader.start(0, streets: lanes)
        precondition(LocalDeliberation.appointment(menu).apply(result, to: &owner))
        let wire = ticket + ".1." + String(owner.languageSignal!)
        reader.project(SceneSignal(.ack, object: wire)!.invitation!)
        town = owner.state
        precondition(reader.state == town && town.thoughts.last?.action == brief.options[choice])
        return true
    }

    static func upgrade(_ source: URL) throws {
        let bytes = try Data(contentsOf: source)
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: dir) }
        try bytes.write(to: dir.appendingPathComponent("Village.sqlite"), options: .withoutOverwriting)
        var town = try migrated(VillageLedger(directory: dir))
        let initial = town
        var count = 0, peak = 0
        for day in 0..<365 {
            let lanes = District(rawValue: [0, 1, 2, 3, 5, 6, 7][day % 7])
            var events = [Receipt]()
            for _ in 0..<48 {
                events += town.advance(half - town.elapsed % half, streets: lanes)
                if replay(&town, lanes, index: count) { count += 1 }
                precondition(town.valid && town.thoughts.count == min(count, ThoughtRecord.limit))
            }
            events += town.advance(initial.elapsed % half, streets: lanes)
            try VillageLedger(directory: dir).commit(town, events: events)
            let restored = try VillageLedger(directory: dir).restore()!
            precondition(restored.valid && restored == town && restored.village == initial.village)
            peak = max(peak, try JSONEncoder().encode(restored).count)
            town = restored
        }
        let unchanged = try Data(contentsOf: source)
        precondition(bytes == unchanged && count > ThoughtRecord.limit && peak < VillageState.byteLimit)
        precondition(town.elapsed == initial.elapsed + 365 * ThoughtRecord.day)
        print("Stage 15 copy passed 365 daily commits and reloads,", count, "projected plans, peak bytes", peak)
    }
}
