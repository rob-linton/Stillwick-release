import Foundation

/// A morning decision belongs to a particular resident. Give working
/// residents and those without a counter a turn at making plans.
struct GoalOption: Equatable {
    let owner, partner: Int
    let kind: AmbitionKind
}

struct GoalMenu {
    var offers = [GoalOption]()

    init(day: Int, line: Lineage, homes: HouseholdEconomy, post: PostOffice, stories: VillageStories) {
        let current = post.goals.filter { $0.status.active }
        guard current.count < 3 else { return }
        let candidates = line.people.filter { p in
            p.age(on: line.day) >= 8 && p.trade != .smith && p.trade != .apprentice &&
                !current.contains(where: { $0.owner == p.id })
        }
        guard candidates.count >= 2 else { return }
        let order: [LifeTrade?] = [.fisher,.florist,.musician,.child,.elder,.carpenter,.teacher,nil,nil,nil]
        let slot = (day-1) % order.count
        let preferred = order[slot].flatMap { trade in candidates.first { $0.trade == trade } }
        let person = preferred ?? candidates[(day / 10 * 3 + slot) % candidates.count]
        let others = line.people.filter { $0.id != person.id && $0.trade != .smith && $0.trade != .apprentice &&
            $0.stage(on: line.day).grown }
        guard !others.isEmpty else { return }
        func add(_ kind: AmbitionKind, _ other: Villager?) {
            guard let other, other.id != person.id else { return }
            let option = GoalOption(owner: person.id, partner: other.id, kind: kind)
            if !offers.contains(option) { offers.append(option) }
        }
        func trade(_ role: LifeTrade) -> Villager? { others.first { $0.trade == role } }
        let neighbour = others[(day + person.id) % others.count]
        let family = others.first { person.related(to: $0) || person.partner == $0.id }
        let friend = others.max { line.affinity(person.id, toward: $0.id) < line.affinity(person.id, toward: $1.id) }
        switch person.trade {
        case .fisher: add(.tackle, trade(.carpenter))
        case .florist: add(.garden, trade(.merchant))
        case .musician: add(.concert, trade(.teacher))
        case .carpenter: add(.bench, trade(.merchant))
        case .teacher: add(.teach, candidates.first { !$0.stage(on: line.day).grown })
        default:
            if !person.stage(on: line.day).grown {
                add(.learn, trade(person.studying ?? .baker) ?? trade(.baker))
            }
        }
        if let last = stories.history.last(where: { $0.kind.transfers && $0.cast[1] == person.id }),
           let giver = others.first(where: { $0.id == last.cast[0] }) { add(.care, giver) }
        let inNeed = others.first { $0.grievingUntil > line.day || (homes.account(for: $0.id)?.need ?? 0) > 0 }
        add(.reunion, family ?? friend ?? neighbour)
        add(.care, inNeed ?? neighbour)
    }
}

/// The serverless worker sees just the feature vectors. A numbered reply
/// cannot choose an arbitrary person or an unaffordable transfer.
struct GoalRequest: Equatable {
    let village: UUID
    let revision: Int
    let options: [GoalFeatures]
    let offers: [GoalOption]

    init?(_ state: VillageState) {
        // The owner must finish before minute 50. Allow time for its label to reach the saver.
        guard state.date.hour == 6, (30..<58).contains(state.date.minute), state.post.pending == nil else { return nil }
        let menu = GoalMenu(day: state.date.day, line: state.lineage, homes: state.homes,
                            post: state.post, stories: state.stories)
        guard menu.offers.count > 1 else { return nil }
        village = state.village
        revision = state.neighbourhood.revision
        offers = menu.offers
        options = menu.offers.map { GoalFeatures($0, state) }
    }
}
