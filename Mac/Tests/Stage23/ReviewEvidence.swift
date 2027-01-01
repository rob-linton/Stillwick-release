import Foundation

extension ReviewTests {
    static func meter() {
        for stage in ResearchProgress.stages {
            for count: Int? in [nil, 33_554_432] {
                var item = CognitionTelemetry(subject: "Council", status: "Thinking", pending: 4,
                    runs: 17, activePercent: 90, ageSeconds: 1, task: .community, comparisons: count,
                    research: .init(phase: stage, days: 30, records: 12))
                precondition(CognitionTelemetry.fromScene(item.sceneToken![...]) == item)
                precondition(CognitionTelemetry.fromScene((item.sceneToken! + "_0")[...]) == nil)
                item.research = .init(phase: "Not a phase", days: 30, records: 12)
                precondition(item.sceneToken == nil)
                item.research = .init(phase: stage, days: 14, records: 13)
                precondition(item.sceneToken == nil)
            }
        }
        var meter = InferenceTelemetry()
        meter.begin(at: 30, subject: "Council")
        meter.research = .init(phase: "Historian", days: 30, records: 2)
        meter.end(at: 42)
        let summary = meter.snapshot(at: 43, day: 1, status: "Stopped", pending: 0)
        precondition(summary.research == nil && summary.activePercent == 20 && summary.runs == 0)
    }

    static func evidence(_ study: PolicyStudy, in state: VillageState) throws -> PolicyEvidence {
        let source = state
        var steps = 0
        precondition(study.paths(in: state, permitted: { steps += 1; return steps < 101 }) == nil)
        let paths = study.paths(in: state, permitted: { true })!
        let size = try JSONEncoder().encode(paths).count
        precondition(size < 88_000 && state == source && paths.count == study.choices.count)
        precondition(paths.allSatisfy { $0.days.count == 30 && $0.days.compactMap(\.community).count == 4 })
        let row = [4_194_304, 1, 123456, 15000, 2, 134560, 24000, 3, 144561, 42000, 5, 200000, 99000]
        let grid = paths.map { _ in row }
        let proof = PolicyEvidence(paths: paths, totals: grid)!
        precondition(proof.valid && study.accepts(proof) && proof.comparisons == row[0] * paths.count)
        precondition(!study.accepts(PolicyEvidence(rows: proof.rows.reversed())))
        for (index, wrong) in [(0, 8_388_608), (1, -1), (2, 4_194_305), (11, 0), (12, 480 * 30 * row[0] + 1)] {
            var invalid = grid
            invalid[0][index] = wrong
            precondition(PolicyEvidence(paths: paths, totals: invalid) == nil)
        }
        var missing = paths
        missing[0].days[29].community = nil
        precondition(PolicyEvidence(paths: missing, totals: grid) == nil)
        return proof
    }

    static func relay(_ record: CognitionRecord, state: VillageState) -> Int {
        let packet = SceneReflection(record)!.token
        let message = "\(UUID().uuidString).\(UInt64.max).r" + packet
        precondition(SceneSignal(.ack, object: message)?.reflection == record)
        precondition(SceneSignal(.pulse, object: message) == nil && SceneSignal(.ack, object: message + "!") == nil)
        var owner = state, saver = state
        precondition(owner.applyReflection(record) && owner.valid && !owner.applyReflection(record))
        owner.advance(120, streets: streets)
        saver.advance(120, streets: streets)
        precondition(saver.applyReflection(record) && saver == owner && saver.valid)
        return packet.count
    }
}
