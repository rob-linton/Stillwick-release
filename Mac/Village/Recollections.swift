/// Each memory is an eyewitness account. A mark combines an absolute
/// village tick with a stable event slot. Residents never query a global
/// log of private events to pick a guest.
struct Recollection: Codable, Equatable {
    enum Kind: Int, Codable {
        case met, helped, received, disappointed, gave, gift, taught, learned, tea, stroll
        var importance: Int {
            switch self {
            case .gift, .gave, .taught, .learned: return 4
            case .received, .helped, .tea: return 3
            case .stroll, .disappointed: return 2
            case .met: return 1
            }
        }
    }
    let mark: Int
    let owner, other: Person
    let kind: Kind
    var day: Int { VillageDate(ticks: mark / 16).day }
    private enum CodingKeys: String, CodingKey {
        case mark = "i", owner = "p", other = "q", kind = "k"
    }
}

struct Recollections: Codable, Equatable {
    private(set) var events: [Recollection] = []
    static let capacity = 6

    func known(to person: Person) -> [Recollection] { events.filter { $0.owner == person } }

    mutating func vacate(_ former: Set<Person>) {
        events.removeAll { former.contains($0.owner) || former.contains($0.other) }
    }

    mutating func forget(on day: Int) {
        events.removeAll { day - $0.day > $0.kind.importance * 3 }
    }

    mutating func share(_ a: Person, _ b: Person, _ x: Recollection.Kind, _ y: Recollection.Kind,
                        at tick: Int, slot: Int) {
        let mark = tick * 16 + slot
        for (owner, other, kind) in [(a,b,x), (b,a,y)] {
            guard !events.contains(where: { $0.owner == owner && $0.mark == mark }) else { continue }
            // Retain the latest example of a repeated experience. The
            // apprentice's frequent visits cannot crowd out a rare favour.
            events.removeAll { $0.owner == owner && $0.other == other && $0.kind == kind }
            events.append(Recollection(mark: mark, owner: owner, other: other, kind: kind))
            let own = events.indices.filter { events[$0].owner == owner }
            if own.count > Self.capacity {
                let day = VillageDate(ticks: tick).day
                func weight(_ i: Int) -> Int { events[i].kind.importance * 2 - (day - events[i].day) }
                if let i = own.min(by: { weight($0) < weight($1) }) { events.remove(at: i) }
            }
        }
    }

    func valid(at tick: Int) -> Bool {
        guard events.count <= Person.allCases.count * Self.capacity else { return false }
        var keys = Set<Int>(), pairs = Set<Int>()
        var counts = [Int](repeating: 0, count: Person.allCases.count)
        for fact in events {
            let id = fact.owner.rawValue
            counts[id] += 1
            let pair = (id*16 + fact.other.rawValue)*16 + fact.kind.rawValue
            guard fact.owner != fact.other, (0...tick*16+15).contains(fact.mark), pairs.insert(pair).inserted,
                  counts[id] <= Self.capacity, keys.insert(fact.mark*16 + id).inserted else { return false }
        }
        return true
    }
}
