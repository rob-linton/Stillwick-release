import Foundation

/// An offline executable outside the app and saver targets. Each trial is a
/// fresh in-memory village. The runner has no path to a user's saved state.
@main @MainActor
enum CompareVillages {
    static func main() async {
        do {
            let arguments = Array(CommandLine.arguments.dropFirst())
            if arguments == ["--help"] { print(StudyDesign.usage); return }
            let design = try StudyDesign(arguments)
            try StudyChecks.run()
            let responses = try StudyResponses(design)
            defer { responses.stop() }
            try await responses.prepare()
            let replay = Replay(design: design, responses: responses)
            var report = StudyReport(design)
            for seed in design.seeds {
                var initial = VillageState(seed: seed, streets: Replay.streets)
                initial.setPace(.generations)
                var arms = [ArmResult]()
                for policy in Policy.allCases {
                    if design.review {
                        if policy != .governance && policy != .compromise && !policy.mode.usesResearch { continue }
                    } else if policy.mode.usesResearch { continue }
                    if policy.mode.usesBeliefs && !design.compromise { continue }
                    if policy.publicWork && !design.governance && !(design.projects && policy == .projects) { continue }
                    let first = try await replay.run(initial, policy: policy)
                    if design.verify {
                        let repeatRun = try await replay.run(initial, policy: policy, reload: true)
                        guard first == repeatRun else {
                            throw StudyFailure("Repeat diverged for seed \(seed) and policy \(policy.rawValue).")
                        }
                    }
                    arms.append(first.0)
                }
                report.comparisons.append(.init(seed: seed, arms: arms))
            }
            try report.printReport(json: design.json)
        } catch {
            FileHandle.standardError.write(Data(("\(error)\n").utf8))
            exit(1)
        }
    }
}
