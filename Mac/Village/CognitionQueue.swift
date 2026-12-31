/// Only the owner builds these private prompts. The village itself holds the
/// evidence, so a handoff can discard the queue and rebuild it next revision.
struct CognitionQueue {
    private var revision: Int?
    private var jobs = [CognitionOpportunity]()
    var count: Int { jobs.count }

    mutating func refresh(_ state: VillageState) {
        guard revision != state.neighbourhood.revision else { return }
        revision = state.neighbourhood.revision
        jobs = CognitionOpportunity.candidates(in: state)
    }

    mutating func take() -> CognitionOpportunity? {
        jobs.isEmpty ? nil : jobs.removeFirst()
    }
}
