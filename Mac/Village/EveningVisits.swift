/// The same small network ranks five additional social calls. These are
/// analogies to the tea task, not a second set of trained weights. Eligibility,
/// guardianship, work, romance and inheritance never depend on the score.
struct EveningVisit: Equatable {
    let host, guest: Int
    let activity: FamilyOccasion
    let input: TeaFeatures
}

extension Lineage {
    func eveningVisits(on watchedDay: Int) -> [EveningVisit] {
        let shifts: [LifeTrade] = [.doctor, .teacher, .musician, .carpenter, .florist, .clockmaker]
        guard let host = holder(shifts[(watchedDay - 1) % shifts.count]) else { return [] }
        // Exclude everyone who could be summoned to the market at 20:00.
        // The stable order also makes a delayed confirmation replayable.
        let busy: Set<LifeTrade> = [.apprentice, .smith, .baker, .fruit, .tea, .elder]
        let candidates = people.filter {
            $0.id != host.id && $0.trade.map(busy.contains) != true &&
                (canVisit(host.id, $0.id) || ($0.studying == host.trade && $0.stage(on: day) == .adolescent))
        }
        guard !candidates.isEmpty else { return [] }
        let order = candidates.indices.map { candidates[($0 + watchedDay) % candidates.count] }
        let priority = order.filter { $0.grievingUntil > day || $0.studying == host.trade }
        let remaining = order.filter { $0.grievingUntil <= day && $0.studying != host.trade }
        return (priority + remaining).prefix(5).map { guest in
            let tie = bond(host.id, guest.id)
            let first = tie?.a == host.id
            let known = (first ? tie?.knownByA : tie?.knownByB) ?? 0
            let helped = (first ? tie?.helpedA : tie?.helpedB) == true
            let affinity = Double(affinity(host.id, toward: guest.id))/100
            let gap = tie.map { day - $0.last }
            let grief = guest.grievingUntil > day
            let teaching = guest.studying == host.trade
            let activity: FamilyOccasion
            if grief || (host.trade == .doctor && guest.age(on: day) >= 65) { activity = .help }
            else if teaching { activity = .lesson }
            else if host.trade == .musician || affinity >= 0.35 { activity = .stroll }
            else { activity = .visit }
            let input = TeaFeatures(affection: affinity, trust: affinity, familiarity: Double(known)/100,
                gratitude: helped ? 1 : 0, hardship: grief ? 1 : 0, mentorship: teaching ? 1 : 0,
                rivalry: 0, attraction: 0, metToday: gap == 0 ? 1 : 0,
                recentTea: gap.map { 1 / Double(max(1, $0)) } ?? 0,
                longAbsence: gap.map { min(1, Double($0)/10) } ?? 0,
                outgoing: Double(host.sociability)/10, generous: Double(host.generosity)/10,
                curious: Double(host.curiosity)/10)
            return EveningVisit(host: host.id, guest: guest.id, activity: activity, input: input)
        }
    }
}
