import Foundation

extension InquiryTests {
    /// Model-shaped selections on a fresh simulation. No weights are used.
    /// Route them through the ordinary opportunity and receipt checks.
    static func cognition() throws {
        var state = VillageState(seed: 71, streets: all)
        state.setPace(.generations)
        var covered = Set<CouncilChoice>()
        let model = LanguageReading.models[1]
        for _ in 0..<(48 * 48) {
            state.advance(half, streets: all)
            guard state.lineage.people.contains(where: { state.council.issue(for: $0.id, in: state)?.inquiry != nil }),
                  let job = CognitionOpportunity.candidates(in: state).first(where: { $0.policyStudy?.investigating == true }),
                  let issue = state.council.issue(for: job.actor, in: state) else { continue }
            precondition(job.policyStudy?.research == true && job.policyStudy?.options.count == 8)
            precondition(issue.choices.last == .wait && job.options.count == issue.choices.count)
            for (index, action) in issue.choices.enumerated() {
                guard let record = job.makeRecord(in: state, choice: index, aim: .learn, model: model) else {
                    fatalError("Missing choice \(action)")
                }
                precondition(record.stance.councilChoice == action && record.wireValid)
                var copy = state
                precondition(copy.applyReflection(record) && copy.valid)
                let once = copy
                precondition(!copy.applyReflection(record) && copy == once)
                let save = try JSONEncoder().encode(copy)
                let restored = try JSONDecoder().decode(VillageState.self, from: save)
                precondition(restored == copy && restored.valid)
                if action == .wait {
                    precondition(copy.council.inquiries == state.council.inquiries)
                } else {
                    covered.insert(action)
                    precondition(copy.council.inquiries?.events.last?.source == model)
                }
            }
            if covered.count == 6 { break }
        }
        precondition(covered == Set(CouncilChoice.allCases.filter(\.isInquiry)))
        print("All six inquiry decisions, wait and duplicate receipts passed through resident cognition")
    }
}
