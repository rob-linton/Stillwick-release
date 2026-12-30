extension Lineage {
    /// Invite a willing independent adult to travel. A pupil without a
    /// counter may take a placement away on coming of age in a full town.
    /// Care, engagements and funerals outrank an invitation to travel.
    mutating func offerTravel() {
        let reserved = arrival == nil ? 0 : 1
        guard people.count + reserved >= 23 else { return }
        let candidates = people.filter { adult in
            guard adult.trade == nil && adult.stage(on: day).grown, adult.partner == nil,
                  adult.grievingUntil <= day, adult.id != proposal?.a, adult.id != proposal?.b,
                  proposal?.witnesses.contains(adult.id) != true,
                  !people.contains(where: { $0.guardian == adult.id }),
                  !events.contains(where: { $0.day == day && ($0.subject == adult.id || $0.other == adult.id) })
            else { return false }
            if adult.studying == nil && adult.curiosity >= 7 { return true }
            return people.count + reserved >= 24 && day == adult.birth + 18*360
        }
        guard let traveller = candidates.first else { return }
        exported += traveller.keepsakes
        record(.departure, traveller, amount: traveller.keepsakes)
        people.removeAll { $0.id == traveller.id }
        bonds.removeAll { $0.a == traveller.id || $0.b == traveller.id }
    }

    mutating func fillRoles() {
        // An exhausted village can rebuild from itinerant households.
        if people.count < 16 {
            for trade in LifeTrade.allCases where trade.isWork && holder(trade) == nil {
                newcomer(trade, age: 26+draw(9))
            }
        }
        if holder(.elder) == nil {
            if let elder = people.firstIndex(where: { $0.trade == nil && $0.stage(on: day) == .elder }) {
                people[elder].trade = .elder
            } else {
                newcomer(.elder, age: 66+draw(6))
            }
        }
        if holder(.child) == nil {
            if let pupil = people.firstIndex(where: { (3..<18).contains($0.age(on: day)) }) {
                people[pupil].trade = .child
            } else if let guardian = carer(), people.count < 24 {
                let parents = [guardian] + [guardian.partner.flatMap(person)].compactMap { $0 }
                welcome(age: 3+draw(4), parents: parents)
                people[people.count-1].trade = .child
            }
        }
        if people.count < 16 { newcomer(nil, age: 26+draw(9)) }
    }
}
