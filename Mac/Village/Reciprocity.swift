/// A remembered gift can prompt one return or a new act of kindness.
struct Reciprocity {
    let history: [StoryEvent]
    let today: Int

    func offers(_ adults: [Villager], homes: HouseholdEconomy) -> [StoryProposal] {
        let prior = history.reversed().filter { event in
            event.kind.transfers && VillageDate(ticks: event.tick).day < today &&
                !history.contains(where: { $0.cause == event.id })
        }
        var offers = [StoryProposal]()
        func canShare(_ a: Int, _ b: Int) -> Bool {
            homes.canGive(from: a, to: b) &&
                !history.suffix(6).contains { $0.kind.transfers && $0.cast[0] == a && $0.cast[1] == b }
        }
        for event in prior {
            let a = event.cast[1], b = event.cast[0]
            guard adults.contains(where: { $0.id == a }) else { continue }
            if !offers.contains(where: { $0.kind == .repay }), adults.contains(where: { $0.id == b }),
               canShare(a,b) {
                offers.append(StoryProposal(kind: .repay, cast: [a,b], cause: event.id))
            }
            if !offers.contains(where: { $0.kind == .share }),
               let next = adults.first(where: { $0.id != b && canShare(a,$0.id) }) {
                offers.append(StoryProposal(kind: .share, cast: [a,next.id], cause: event.id))
            }
            if offers.count == 2 { break }
        }
        // Break ties by the day's rotated order. An empty table comes first.
        let recipients = adults.filter { (homes.account(for: $0.id)?.need ?? 0) > 0 } + adults
        for guest in recipients {
            if let donor = adults.first(where: { canShare($0.id, guest.id) }) {
                let cast = [donor.id, guest.id]
                if !offers.contains(where: { $0.cast == cast }) {
                    offers.append(StoryProposal(kind: .share, cast: cast))
                }
                break
            }
        }
        return offers
    }
}
