struct LifeBond: Codable, Equatable {
    let a, b: Int
    var knownByA = 0, knownByB = 0
    var likedByA = 0, likedByB = 0
    var dates = 0, last = -1, cooldown = 0
    var helpedA = false, helpedB = false

    private enum CodingKeys: String, CodingKey {
        case a, b, knownByA = "m", knownByB = "n", likedByA = "x", likedByB = "y"
        case dates = "d", last = "l", cooldown = "c", helpedA = "u", helpedB = "v"
    }
}

extension Lineage {
    func bond(_ a: Int, _ b: Int) -> LifeBond? {
        bonds.first { $0.a == min(a,b) && $0.b == max(a,b) }
    }

    func affinity(_ a: Int, toward b: Int) -> Int {
        guard let tie = bond(a,b) else { return 0 }
        return a == tie.a ? tie.likedByA : tie.likedByB
    }

    func canVisit(_ a: Int, _ b: Int) -> Bool {
        guard let first = person(a), let second = person(b) else { return false }
        return first.home != second.home && first.stage(on: day).grown && second.stage(on: day).grown
            && first.trade != second.trade
    }

    /// A delivery and a favour can happen together. Several views of either
    /// encounter must count as a single meeting on this date.
    mutating func meet(_ a: Int, _ b: Int, helped: Int? = nil) {
        guard a != b, let first = person(min(a,b)), let second = person(max(a,b)) else { return }
        let i = bonds.firstIndex { $0.a == first.id && $0.b == second.id } ?? bonds.count
        if i == bonds.count { bonds.append(LifeBond(a: first.id, b: second.id)) }
        var tie = bonds[i]
        if tie.last != day {
            tie.last = day
            tie.dates += 1
            tie.helpedA = false
            tie.helpedB = false
            tie.knownByA = min(100, tie.knownByA + 5 + first.curiosity)
            tie.knownByB = min(100, tie.knownByB + 5 + second.curiosity)
            tie.likedByA = min(100, tie.likedByA + 3 + second.generosity/2)
            tie.likedByB = min(100, tie.likedByB + 3 + first.generosity/2)
        }
        if helped == first.id && !tie.helpedA {
            tie.likedByA = min(100, tie.likedByA + 7)
            tie.helpedA = true
        }
        if helped == second.id && !tie.helpedB {
            tie.likedByB = min(100, tie.likedByB + 7)
            tie.helpedB = true
        }
        bonds[i] = tie
    }

    mutating func renewTies() {
        for i in bonds.indices where day - bonds[i].last > 90 {
            bonds[i].likedByA = max(0, bonds[i].likedByA - 3)
            bonds[i].likedByB = max(0, bonds[i].likedByB - 3)
        }
        bonds.removeAll { $0.likedByA == 0 && $0.likedByB == 0 && $0.cooldown <= day }
        for resident in people {
            if let guardian = resident.guardian { meet(resident.id, guardian, helped: resident.id) }
            if let partner = resident.partner { meet(resident.id, partner) }
            if resident.grievingUntil > day, let neighbour = friend(of: resident.id) {
                meet(neighbour, resident.id, helped: resident.id)
            }
        }
    }

    func friend(of id: Int, excluding: [Int] = []) -> Int? {
        people.lazy.filter { $0.id != id && !excluding.contains($0.id) && $0.stage(on: day).grown }
            .max { affinity(id, toward: $0.id) < affinity(id, toward: $1.id) }?.id
    }
}
