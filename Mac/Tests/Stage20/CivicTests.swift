import Foundation

/// Exercise the ordinary candidate queue, closed-menu validation, projection
/// relay and migration, without loading a model or a live account.
@main enum CivicTests {
    static let half = NeighbourShift.midpoint
    static let streets = District([.market, .east, .west])
    static let fixtureModel = "Qwen3 14B"

    static func main() throws {
        var fresh = VillageState(seed: 71, streets: streets)
        fresh.setPace(.generations)
        try upgrade(fresh)
        fresh.useStage20Policy()
        let slots = CommandLine.arguments.contains("--long") ? 48 * 120 : 48 * 12
        var total = 0, firsts = 0, maxBytes = 0, peak = 0, peers = Set<Int>()
        var seen = Set<CollectiveChoice>()
        var compared = false
        var village = fresh
        for slot in 0..<slots {
            village.advance(slot * half + 30 - village.elapsed, streets: streets)
            let jobs = CognitionOpportunity.candidates(in: village)
            guard let job = jobs.first(where: { $0.kind == .civic }) else { continue }
            if jobs.first == job { firsts += 1 }
            precondition(village.date.hour >= 7 && village.date.hour <= 17)
            precondition(!CognitionOpportunity.candidates(in: village, initiative: false).contains { $0.kind == .civic })
            let question = village.collective.issue(for: job.actor, in: village)!
            let choices = question.choices
            precondition(job.options == choices.map { $0.stance.phrase } && job.agreement == question.id)
            precondition(job.dialogue == nil && job.forecast == nil && job.civicForecast?.actions.count == choices.count)
            precondition(job.context.contains(question.context))
            let menu = choices.map(\.stance)
            for (index, stance) in menu.enumerated() {
                let decision = job.makeRecord(in: village, choice: index, aim: .create, model: fixtureModel,
                                              line: "This is an untrusted sentence.")!
                precondition(decision.wireValid && decision.line == nil && decision.stance == stance)
                precondition(decision.considered == menu && decision.civicRevision == question.revision)
                let token = SceneReflection(decision)!.token
                precondition(SceneReflection.read(token[...]) == decision)
                var viewer = village, owner = village
                viewer.advance(120, streets: streets)
                precondition(owner.applyReflection(decision), "Rejected at slot \(slot) for \(stance)")
                precondition(owner.valid, "Slot \(slot) \(stance) ledger \(owner.collective.valid(in: owner)) matches \(owner.collective.matches(decision)) social \(owner.social.valid(in: owner)) base \(village.valid)")
                precondition(!owner.applyReflection(decision))
                owner.advance(120, streets: streets)
                precondition(viewer.applyReflection(decision) && viewer == owner && viewer.valid)
                precondition(owner.collective.matches(decision))
                precondition(owner.homes == village.homes, "A decision charged the household before settlement")
                try rejectChanges(decision, village)
                seen.insert(choices[index])
                peak = max(peak, token.count)
            }
            // Let a supporter ask for time so that both possible answers
            // are checked against the original terms in the following slot.
            let fixed = choices.firstIndex(of: .postpone) ?? choices.firstIndex(of: .agree) ?? choices.firstIndex(where: { [.propose, .work, .supply, .fund, .back].contains($0) }) ?? choices.count - 1
            let row = job.makeRecord(in: village, choice: fixed, aim: .support, model: fixtureModel)!
            precondition(village.applyReflection(row) && village.valid)
            precondition(job.makeRecord(in: village, choice: fixed, aim: .support, model: fixtureModel) == nil)
            precondition(!CognitionOpportunity.candidates(in: village).contains { $0.kind == .civic })
            let data = try JSONEncoder().encode(village)
            let restored = try JSONDecoder().decode(VillageState.self, from: data)
            precondition(restored == village && restored.valid && data.count < VillageState.byteLimit)
            maxBytes = max(maxBytes, data.count)
            peers.insert(job.actor)
            total += 1
            compared = compared || village.collective.projects.filter { $0.status.active }.count >= 2
        }
        print("Civic receipts", total, "first in queue", firsts, "speakers", peers.count, "choices", seen.count,
              "peak token", peak, "peak save", maxBytes)
        precondition(compared && firsts > 0 && peers.count >= 3 && total > 10)
        precondition(seen == Set(CollectiveChoice.allCases))
    }

    static func rejectChanges(_ row: CognitionRecord, _ state: VillageState) throws {
        var copy = state
        var wrong = row
        wrong.civicRevision = row.civicRevision! + 1
        precondition(!copy.applyReflection(wrong))
        wrong = row
        wrong.agreement = row.agreement! + 1
        precondition(!copy.applyReflection(wrong))
        wrong = row
        wrong.considered?.reverse()
        precondition(!copy.applyReflection(wrong))
        wrong = row
        wrong.line = "I will pay."
        precondition(!wrong.wireValid && !copy.applyReflection(wrong))
        precondition(!copy.applyBaselineReflection(row) && copy == state)
        copy.advance(half, streets: streets)
        precondition(!copy.applyReflection(row))
    }

    static func upgrade(_ initial: VillageState) throws {
        var object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(initial)) as! [String: Any]
        object["collective"] = nil
        func decode() throws -> VillageState {
            try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: object))
        }
        do { _ = try decode(); preconditionFailure("Missing collective ledger") } catch is DecodingError {}
        object["schema"] = 13
        let migrated = try decode()
        precondition(migrated == initial && migrated.valid && migrated.schema == VillageState.currentSchema)
    }
}
