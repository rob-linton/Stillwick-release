/// Half-open slot boundaries count new evidence once, even if a bounded
/// ring has rolled over. Snapshot fields explicitly describe the last day.
struct ResearchMeasures: Codable, Equatable {
    var judged = 0, correct = 0, dissentingEstimates = 0
    var trials = 0, differentQueues = 0, histories = 0, retained = 0
    var petitions = 0, hearings = 0, assessments = 0, recommendations = 0
    var remediesTested = 0, remediesMet = 0, lessons = 0, dismissed = 0
    var extended = 0, expertsAtEnd = 0, endedEarly = 0, proposed = 0
    var observed = 0, absoluteClosures = 0, absoluteJobs = 0

    mutating func observe(_ state: VillageState) {
        let c = state.council, since = state.elapsed - NeighbourShift.midpoint
        for row in c.reviews.reversed().prefix(while: { $0.tick > since }) {
            if VillageDate(ticks: row.tick).day < row.term.reviewDay { endedEarly += 1 }
        }
        if let records = c.research {
            for row in records.judgements.reversed().prefix(while: { $0.tick > since }) {
                judged += 1
                if row.correct { correct += 1 }
                if row.expected != row.supported { dissentingEstimates += 1 }
            }
            for trial in records.comparisons.reversed().prefix(while: { $0.tick > since }) {
                trials += 1
                if AlternativeTrial.rules.contains(where: { trial.first($0)?.id != trial.selected }) {
                    differentQueues += 1
                }
            }
            for row in records.errors.reversed().prefix(while: { $0.tick > since }) {
                observed += 1
                absoluteClosures += abs(row.closed)
                absoluteJobs += abs(row.jobs)
            }
            histories += records.lessons.reversed().prefix(while: { $0.tick > since }).count
            retained = records.lessons.count
        }
        guard let inquiries = c.inquiries else { return }
        expertsAtEnd = inquiries.expertise.filter { $0.total > 0 }.count
        for event in inquiries.events.reversed().prefix(while: { $0.tick > since }) {
            switch event.kind {
            case .request:
                // A request for an additional witness shares the case ID.
                // Count only the first request as a new petition.
                if inquiries.active?.id == event.id && inquiries.active?.opened == event.tick ||
                    inquiries.closed.contains(where: { $0.id == event.id && $0.opened == event.tick }) {
                    petitions += 1
                } else { extended += 1 }
            case .opening: hearings += 1
            case .assessment: assessments += 1
            case .correction: recommendations += 1
            case .lesson: lessons += 1
            case .dismissal: dismissed += 1
            default: break
            }
        }
        proposed += c.events.reversed().prefix(while: { $0.tick > since }).filter { $0.choice == .recommendRemedy }.count
        for file in inquiries.closed where (file.archived ?? 0) > since {
            if let met = file.succeeded {
                remediesTested += 1
                if met { remediesMet += 1 }
            }
        }
    }
}
