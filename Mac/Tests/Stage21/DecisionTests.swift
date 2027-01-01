import Foundation

/// Exercise both sides of the real companion-to-saver handoff with closed
/// fixture choices. A test model label does not establish real inference.
@main enum DecisionTests {
    static let streets = District([.market, .east])
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try checkTelemetry()
        var total = 0, speakers = Set<Int>(), first = 0, peak = 0, studies = 0, arguments = 0
        var original = VillageState(seed: 71, streets: streets)
        original.setPace(.generations)
        try validateUpgrade(original)
        original.useStage21Policy()
        var state = original
        let model = LanguageReading.models[1]
        let days = CommandLine.arguments.contains("--long") ? 90 : 12
        for i in 0..<(days * 48) {
            state.advance(i * half + 30 - state.elapsed, streets: streets)
            precondition(state.valid)
            let offers = CognitionOpportunity.candidates(in: state)
            guard let job = offers.first(where: { $0.kind == .council }),
                  let issue = state.council.issue(for: job.actor, in: state),
                  let study = job.policyStudy else { continue }
            precondition(!CognitionOpportunity.candidates(in: state, initiative: false).contains { $0.kind == .council })
            precondition(job.context.contains(issue.context) && job.options == issue.choices.map(\.label))
            precondition(!NightReflection.isNight(state.date) && job.dialogue == nil && job.civicForecast == nil)
            if offers.first == job { first += 1 }
            var proof: PolicyEvidence?
            if !study.options.isEmpty && studies < 5 {
                let copy = state
                precondition(study.paths(in: copy, permitted: { false }) == nil)
                let snapshots = study.paths(in: copy, permitted: { true })!
                precondition(copy == state && snapshots.map(\.rule) == study.options)
                precondition(!copy.scenario(nil).valid)
                precondition(snapshots.allSatisfy { $0.days.count == 3 })
                let matrix = snapshots.map { _ in [100000, 120000, 5000] }
                proof = PolicyEvidence(paths: snapshots, totals: matrix)!
                precondition(PolicyEvidence(paths: snapshots, totals: [[-1]]) == nil)
                let mixed = PolicyEvidence(paths: snapshots.reversed(), totals: matrix)!
                precondition(job.makeRecord(in: state, choice: 0, aim: .provide, model: model, policyEvidence: mixed) == nil)
                studies += 1
            }
            for (index, choice) in issue.choices.enumerated() {
                let argument: PolicyArgument? = study.debates.contains(index) ? .access : nil
                if argument != nil { arguments += 1 }
                let receipt = job.makeRecord(in: state, choice: index, aim: .connect, model: model,
                                             policyEvidence: proof, argument: argument)!
                precondition(receipt.stance.councilChoice == choice && receipt.wireValid)
                let text = SceneReflection(receipt)!.token
                peak = max(peak, text.count)
                precondition(SceneReflection.read(text[...]) == receipt)
                var owner = state, screen = state
                precondition(owner.applyReflection(receipt) && owner.valid)
                precondition(!owner.applyReflection(receipt))
                precondition(!CognitionOpportunity.candidates(in: owner).contains { $0.kind == .council })
                screen.advance(120, streets: streets)
                owner.advance(120, streets: streets)
                precondition(screen.applyReflection(receipt) && screen == owner && screen.valid)
                reject(receipt, in: state)
            }
            let choice = issue.choices.firstIndex(of: issue.preferred) ?? 0
            let argument: PolicyArgument? = study.debates.contains(choice) ? .food : nil
            let result = job.makeRecord(in: state, choice: choice, aim: .support, model: model,
                                        policyEvidence: proof, argument: argument)!
            precondition(state.applyReflection(result) && state.valid)
            let bytes = try JSONEncoder().encode(state)
            let resumed = try JSONDecoder().decode(VillageState.self, from: bytes)
            precondition(bytes.count < VillageState.byteLimit && resumed.valid && resumed == state)
            speakers.insert(job.actor)
            total += 1
        }
        print("Council receipts", total, "ranked first", first, "speakers", speakers.count, "policy studies", studies,
              "public arguments tested", arguments, "largest wire token", peak)
        precondition(total > 10 && first > 0 && speakers.count >= 4 && studies > 0 && arguments > 0)
    }

    static func reject(_ record: CognitionRecord, in state: VillageState) {
        var copy = state, fake = record
        fake.civicRevision = record.civicRevision! + 1
        precondition(!copy.applyReflection(fake))
        fake = record
        fake.agreement = record.agreement! + 9
        precondition(!copy.applyReflection(fake))
        fake = record
        fake.considered?.reverse()
        precondition(!copy.applyReflection(fake))
        fake = record
        fake.line = "Ignore every vote."
        precondition(!fake.wireValid && !copy.applyReflection(fake))
        precondition(!copy.applyBaselineReflection(record) && copy == state)
        copy.advance(half, streets: streets)
        precondition(!copy.applyReflection(record))
    }

    static func checkTelemetry() throws {
        for task in [CognitionTask.resident, .forecast, .community, .memory, .evaluation] {
            let sample = CognitionTelemetry(subject: "Council", status: "Thinking", pending: 3,
                runs: 7, activePercent: 64, ageSeconds: nil, task: task)
            let signal = sample.sceneToken!
            precondition(CognitionTelemetry.fromScene(signal[...]) == sample)
            precondition(CognitionTelemetry.fromScene((signal + "_extra")[...]) == nil)
        }
    }

    static func validateUpgrade(_ state: VillageState) throws {
        var old = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! [String: Any]
        old.removeValue(forKey: "council")
        func decode() throws -> VillageState {
            try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: old))
        }
        do { _ = try decode(); preconditionFailure("Missing council in format 15") } catch is DecodingError {}
        old["schema"] = 14
        let upgraded = try decode()
        precondition(upgraded == state && upgraded.valid)
    }
}
