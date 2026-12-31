/// Only the owner builds these private prompts. The village itself holds the
/// evidence, so a handoff can discard the queue and rebuild it next revision.
struct CognitionQueue {
    private var revision: Int?
    private var last: Int?
    private var jobs = [CognitionOpportunity]()
    var count: Int { jobs.count }

    mutating func refresh(_ state: VillageState) {
        guard revision != state.neighbourhood.revision || last != state.reflections.last?.tick else { return }
        last = state.reflections.last?.tick
        revision = state.neighbourhood.revision
        jobs = CognitionOpportunity.candidates(in: state, preparing: true)
    }

    mutating func take() -> CognitionOpportunity? {
        jobs.isEmpty ? nil : jobs.removeFirst()
    }
}
