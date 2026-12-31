/// Consume each interval before bounded memories roll over. Counts of
/// ballot changes describe sequences only, not causal proof of persuasion.
struct GovernanceMeasures: Codable, Equatable {
    var councilTurns = 0, challenged = 0, nominated = 0, switches = 0
    var elections = 0, terms = 0, reviews = 0, metTargets = 0
    var byPolicy = [String: Int]()
    var assemblies = 0, speakers = 0, chargedHomes = 0, repeatedCharges = 0
    var peakSave = 0
    private var lastSeatIDs = [Int]()
    private var participants = [Int]()

    mutating func observe(_ state: VillageState) {
        let council = state.council
        let since = state.elapsed - NeighbourShift.midpoint
        for event in council.events.reversed() {
            if event.tick <= since { break }
            if let choice = event.choice {
                councilTurns += 1
                if choice == .challenge { challenged += 1 }
                if choice == .nominate { nominated += 1 }
                if event.changed { switches += 1 }
                if !participants.contains(event.actor.id) { participants.append(event.actor.id) }
            }
        }
        speakers = participants.count
        let current = council.seats.map { $0.person.id }
        elections += current.filter { !lastSeatIDs.contains($0) }.count
        lastSeatIDs = current
        if let term = council.term, term.started > since {
            terms += 1
            byPolicy[term.policy.rawValue, default: 0] += 1
        }
        if let review = council.reviews.last, review.tick > since {
            reviews += 1
            if review.success { metTargets += 1 }
        }
        if let start = council.lastAssembly, start > since { assemblies += 1 }
        if council.today.samples == 1, let prior = council.history.last {
            chargedHomes += prior.contributors
            repeatedCharges += prior.repeatPayers
        }
    }

    private enum CodingKeys: String, CodingKey {
        case councilTurns, challenged, nominated, switches, elections, terms, reviews, metTargets
        case byPolicy, assemblies, speakers, chargedHomes, repeatedCharges, peakSave
    }
}
