import Foundation

/// Model-shaped replies exercise validation, no assets or inference required.
@main enum LearningTests {
    static let streets = District([.market, .east])
    static let half = NeighbourShift.midpoint
    static let model = LanguageReading.models[1]

    static func main() throws {
        try meter()
        var state = VillageState(seed: 71, streets: streets)
        state.useStage22Policy()
        state.setPace(.generations)
        var sources = Set<BeliefSource>(), options = Set<CouncilChoice>()
        var studies = 0, applied = 0, characters = 0, bytes = 0, measured = 0, completed = 0
        let days = CommandLine.arguments.contains("--long") ? 90 : 20
        for slot in 1..<(days * 48) {
            state.advance(slot * half + 30 - state.elapsed, streets: streets)
            guard let outlook = state.council.outlook else { preconditionFailure("Missing civic views") }
            precondition(state.valid && outlook.profiles.count == state.lineage.people.count)
            if let change = outlook.changes.last { sources.insert(change.source) }
            if slot == 2 { try beliefs(in: state) }
            if let review = outlook.forecasts.first(where: { $0.readings.count == 3 }) {
                precondition(review.report != nil && review.samples == 672)
                completed = max(completed, review.tick)
            }
            if let current = state.council.term?.projection,
               let track = outlook.forecasts.last, current.tick == track.tick {
                precondition(track.samples >= current.samples)
                if track.samples <= 144 {
                    precondition(track.closed == current.closed && track.jobs == current.finished)
                    measured += 1
                }
            }
            guard let job = CognitionOpportunity.candidates(in: state).first(where: { $0.kind == .council }),
                  let issue = state.council.issue(for: job.actor, in: state),
                  let study = job.policyStudy else { continue }
            precondition(study.extended && job.context.contains("Your civic priorities"))
            precondition(job.options == issue.choices.map(\.label))
            var proof: PolicyEvidence?
            if !study.choices.isEmpty && (studies < 4 || (studies < 9 && issue.alternative != nil)) {
                proof = try evidence(study, in: state)
                studies += 1
            }
            // Direct the first round towards an amended law. Every
            // option must be on this resident's actual menu.
            let first = outlook.forecasts.isEmpty
            let terms = issue.choices.first { $0.condition != nil }
            let wanted: CouncilChoice = first && issue.choices.contains(.acceptTerms) ? .acceptTerms :
                first && terms != nil ? terms! :
                first && issue.choices.contains(.support) ? .support : issue.preferred
            var selection: CognitionRecord?
            for (i, choice) in issue.choices.enumerated() {
                let reply = job.makeRecord(in: state, choice: i, aim: .support, model: model,
                                           policyEvidence: proof, argument: study.debates.contains(i) ? .food : nil)!
                let packet = SceneReflection(reply)!.token
                let message = "\(UUID().uuidString).\(UInt64.max).r" + packet
                precondition(SceneSignal(.ack, object: message)?.reflection == reply)
                precondition(SceneSignal(.pulse, object: message) == nil && SceneSignal(.ack, object: message + "!") == nil)
                precondition(reply.stance.councilChoice == choice && reply.wireValid)
                var owner = state, saver = state
                precondition(owner.applyReflection(reply) && owner.valid && !owner.applyReflection(reply))
                owner.advance(120, streets: streets)
                saver.advance(120, streets: streets)
                precondition(saver.applyReflection(reply) && saver == owner && saver.valid)
                if choice == wanted { selection = reply }
                characters = max(characters, packet.count)
                options.insert(choice)
            }
            precondition(state.applyReflection(selection!) && state.valid)
            let data = try JSONEncoder().encode(state)
            let reload = try JSONDecoder().decode(VillageState.self, from: data)
            precondition(data.count < VillageState.byteLimit && reload == state && reload.valid)
            bytes = max(bytes, data.count)
            state = reload
            applied += 1
        }
        print(days, "dates", applied, "decisions", options.count, "options", studies, "studies", measured,
              "aligned samples", completed, "last fully observed ballot", characters, "wire characters", bytes, "peak saved bytes")
        print(options.map(\.rawValue).sorted())
        fflush(stdout)
        precondition(sources == [.personal, .social, .institutional] && studies >= 4 && applied > 20)
        precondition(options.contains(.abstain) && options.contains(.acceptTerms) && options.contains(where: { $0.question != nil }))
        precondition(measured > 0 && completed > 0)
    }
}
