/// Compare the same underlying register across all arms. The Stage 18
/// opinion graph is absent in the controls, so it cannot define a tie here.
struct ResidentPair: Hashable {
    let a, b: Int
    init(_ a: Int, _ b: Int) { self.a = min(a, b); self.b = max(a, b) }
}

struct NetworkMeasures: Codable, Equatable {
    var adultDays = 0, isolatedAdultDays = 0
    var survivingPairDays = 0, retainedPairDays = 0
    var triples = 0, closedTriples = 0

    /// Count a triple once per middle resident. A triangle closes three triples.
    mutating func sample(adults: Set<Int>, edges: Set<ResidentPair>, previous: Set<ResidentPair>) {
        var contacts = [Int: Set<Int>]()
        for edge in edges {
            contacts[edge.a, default: []].insert(edge.b)
            contacts[edge.b, default: []].insert(edge.a)
        }
        adultDays += adults.count
        isolatedAdultDays += adults.count - contacts.count
        for edge in previous where adults.contains(edge.a) && adults.contains(edge.b) {
            survivingPairDays += 1
            if edges.contains(edge) { retainedPairDays += 1 }
        }
        for circle in contacts.values {
            for a in circle {
                for b in circle where b > a {
                    triples += 1
                    if edges.contains(ResidentPair(a, b)) { closedTriples += 1 }
                }
            }
        }
    }

    mutating func record(_ lineage: Lineage, after previous: Set<ResidentPair>) -> Set<ResidentPair> {
        let ids = Set(lineage.people.filter { $0.stage(on: lineage.day).grown }.map(\.id))
        let edges = Self.edges(lineage, adults: ids)
        sample(adults: ids, edges: edges, previous: previous)
        return edges
    }

    static func edges(_ lineage: Lineage, adults ids: Set<Int>) -> Set<ResidentPair> {
        Set(lineage.bonds.compactMap { bond -> ResidentPair? in
            guard ids.contains(bond.a), ids.contains(bond.b), bond.dates >= 2,
                  min(bond.likedByA, bond.likedByB) >= 15 else { return nil }
            return ResidentPair(bond.a, bond.b)
        })
    }
}

struct EconomicMeasures: Codable, Equatable {
    let population, households, reliefPortions: Int
    let cashGini: Double?

    init(_ homes: HouseholdEconomy) {
        let balances = homes.accounts.flatMap {
            Array(repeating: Double($0.coins) / Double($0.members.count), count: $0.members.count)
        }
        population = balances.count
        households = homes.accounts.count
        reliefPortions = homes.relief
        cashGini = Self.gini(balances)
    }

    /// Treat shared savings as equal claims by all members. Exclude the fund.
    static func gini(_ values: [Double]) -> Double? {
        let total = values.reduce(0, +)
        guard total > 0 else { return nil }
        var difference = 0.0
        for a in values { for b in values { difference += abs(a - b) } }
        return difference / (2 * Double(values.count) * total)
    }
}
