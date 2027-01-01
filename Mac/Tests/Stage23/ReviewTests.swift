import Foundation

/// Fixed-choice fixtures give each policy path the same artificial stress
/// counts. The independent Metal oracle and live worker are separate checks.
@main enum ReviewTests {
    static let streets = District([.market, .east])
    static let half = NeighbourShift.midpoint
    static let model = LanguageReading.models[1]

    static func main() throws {
        meter()
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        incompleteTrial(state)
        var studies = 0, full = 0, width = 0, wire = 0, peak = 0
        var observed = Set<Int>(), history = false, counterfactual = false
        let long = CommandLine.arguments.contains("--long")
        let days = long ? 1100 : 48
        for slot in 1...(days * 48) {
            state.advance(slot * half + 30 - state.elapsed, streets: streets)
            guard state.valid, let book = state.council.research, let outlook = state.council.outlook else {
                fatalError("State invalid on slot \(slot)")
            }
            for measurement in book.errors { observed.insert(measurement.days) }
            for track in outlook.forecasts where track.samples == 1440 {
                precondition(track.findings.count == 4 && track.readings.last?.community != nil)
                precondition(track.readings.last?.closed == track.closed && track.readings.last?.jobs == track.jobs)
                full = max(full, track.tick)
            }
            history = history || book.events.contains { $0.title == "From the archives" }
            counterfactual = counterfactual || book.comparisons.contains { $0.changed }
            if slot.isMultiple(of: 48) {
                let data = try JSONEncoder().encode(state)
                let reload = try JSONDecoder().decode(VillageState.self, from: data)
                precondition(data.count <= VillageState.byteLimit && reload == state && reload.valid)
                peak = max(peak, data.count)
                state = reload
            }
            if slot > 48 * (long ? 42 : 9) { continue }
            guard let job = CognitionOpportunity.candidates(in: state).first(where: { $0.kind == .council }),
                  let issue = state.council.issue(for: job.actor, in: state), let study = job.policyStudy else { continue }
            precondition(study.research && study.extended && job.options == issue.choices.map(\.label))
            let needsForecast = outlook.forecasts.isEmpty || (long && studies < 32)
            var proof: PolicyEvidence?
            if !study.choices.isEmpty && (needsForecast || (study.investigating && width < 8)) {
                proof = try evidence(study, in: state)
                studies += 1
                width = max(width, study.choices.count)
            }
            var wanted = issue.preferred
            if issue.choices.contains(.support) { wanted = .support }
            if issue.choices.contains(.acceptTerms) { wanted = .acceptTerms }
            var selected: CognitionRecord?
            for (i, choice) in issue.choices.enumerated() {
                let reply = job.makeRecord(in: state, choice: i, aim: .learn, model: model,
                                           policyEvidence: proof, argument: study.debates.contains(i) ? .food : nil)!
                precondition(reply.stance.councilChoice == choice)
                if proof != nil { wire = max(wire, relay(reply, state: state)) }
                if choice == wanted { selected = reply }
            }
            precondition(state.applyReflection(selected!) && state.valid)
        }
        let book = state.council.research!
        print(days, "days,", studies, "studies, widest", width, "wire", wire, "peak bytes", peak,
              "observed", observed.sorted(), "last full", full, "judged", book.judgements.count,
              "archived", book.lessons.count, "rediscovered", history, "changed order", counterfactual)
        fflush(stdout)
        precondition(observed == [3, 7, 14, 30] && full > 0 && width == 8)
        precondition(!book.judgements.isEmpty && book.judgements.contains { $0.before != $0.after })
        precondition(!book.lessons.isEmpty && book.people.count == state.lineage.people.count)
        var bad = book
        bad.people[0].correct = bad.people[0].attempts + 1
        precondition(!bad.valid(in: state))
        bad = book
        bad.lessons = [book.lessons[0], book.lessons[0]]
        precondition(!bad.valid(in: state))
        if let trial = book.comparisons.first {
            bad = book
            bad.comparisons = [trial, trial]
            precondition(!bad.valid(in: state))
        }
        if long { precondition(counterfactual && history && book.lessons.count == 256) }
    }
}
