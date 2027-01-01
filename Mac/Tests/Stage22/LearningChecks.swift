import Foundation

extension LearningTests {
    static func meter() throws {
        for task: CognitionTask? in [nil, .community, .evaluation] {
            var item = CognitionTelemetry(subject: "Evidence", status: "Ready", pending: 3, runs: 4, activePercent: 84,
                                          ageSeconds: 1, task: task, comparisons: 5_242_880)
            precondition(CognitionTelemetry.fromScene(item.sceneToken![...]) == item)
            item.comparisons = 33_554_433
            precondition(item.sceneToken == nil)
        }
    }

    static func beliefs(in state: VillageState) throws {
        var ledger = state.council
        let id = ledger.outlook!.profiles[0].resident.id
        let (a, b) = CouncilPolicy.thrift.values
        ledger.outlook!.profiles[0].values[a.rawValue] = 100
        ledger.outlook!.profiles[0].values[b.rawValue] = 0
        precondition(ledger.opinion(of: id, policy: .thrift) == 16)
        precondition(ledger.opinion(of: id, policy: .reserve) == -16)
        ledger.outlook!.profiles[0].values = []
        precondition(!ledger.outlook!.valid(in: state))
        var older = state
        older.useStage21Policy()
        precondition(older.council.opinion(of: id, policy: .reserve) == 0)
    }

    static func evidence(_ study: PolicyStudy, in state: VillageState) throws -> PolicyEvidence {
        let source = state
        precondition(study.paths(in: source, permitted: { false }) == nil)
        let paths = study.paths(in: source, permitted: { true })!
        precondition(paths.allSatisfy { $0.days.count == 14 } && state == source)
        let matrix = paths.map { _ in [1048576, 1000000, 123456, 15000, 925000, 134560, 24000, 925000, 144561, 42000] }
        let proof = PolicyEvidence(paths: paths, totals: matrix)!
        precondition(study.accepts(proof))
        precondition(!study.accepts(PolicyEvidence(paths: paths.reversed(), totals: matrix)!))
        var invalid = matrix
        invalid[0][8] = 1
        precondition(PolicyEvidence(paths: paths, totals: invalid) == nil)
        let coded = String(decoding: try JSONEncoder().encode(proof), as: UTF8.self)
        let malformed = coded.replacingOccurrences(of: "\"n\":1048576", with: "\"n\":-1")
        let bad = try JSONDecoder().decode(PolicyEvidence.self, from: Data(malformed.utf8))
        precondition(!bad.valid)
        return proof
    }
}
