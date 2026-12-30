/// The baker and apprentice eat together. The elder looks after the child.
/// Keep the raw indices stable across saves.
enum Household: Int, CaseIterable {
    case bakery = 0, orchard, post, quay, cottage, cart, teahouse, forge

    var places: Int { self == .bakery || self == .cottage ? 2 : 1 }
}

extension Neighbour {
    var home: Household {
        switch self {
        case .baker: return .bakery
        case .fruit: return .orchard
        case .post: return .post
        case .fisher: return .quay
        case .elder, .child: return .cottage
        case .merchant: return .cart
        case .tea: return .teahouse
        }
    }
}

struct Households: Codable, Equatable {
    private static let allowance = 8
    private var purses = Household.allCases.map { _ in allowance }
    private var pantries = Household.allCases.map(\.places)
    private(set) var meals = 0
    private(set) var missed = 0
    private(set) var shared = 0

    func coins(_ house: Household) -> Int { purses[house.rawValue] }
    func portions(_ house: Household) -> Int { pantries[house.rawValue] }
    func needs(_ person: Neighbour) -> Bool { portions(person.home) < 2 * person.home.places }

    mutating func pay(_ house: Household, _ amount: Int) {
        purses[house.rawValue] -= amount
    }

    mutating func credit(_ house: Household, _ amount: Int) {
        purses[house.rawValue] += amount
    }

    mutating func serve(_ house: Household, _ portions: Int) {
        pantries[house.rawValue] = min(house.places * 2, self.portions(house) + portions)
    }

    var shortfall: Int {
        max(0, Household.allCases.reduce(0) { $0 + $1.places } - pantries.reduce(0, +))
    }

    mutating func supper(spare: Int = 0) {
        // Ask the other tables for leftovers before anyone misses supper.
        for home in Household.allCases where portions(home) < home.places {
            for table in Household.allCases where portions(table) > table.places {
                let spare = min(home.places - portions(home), portions(table) - table.places)
                pantries[table.rawValue] -= spare
                serve(home, spare)
                shared += spare
            }
        }
        var remaining = spare
        for house in Household.allCases {
            let topUp = min(remaining, max(0, house.places - portions(house)))
            if topUp > 0 {
                serve(house, topUp)
                remaining -= topUp
            }
            let eaten = min(portions(house), house.places)
            pantries[house.rawValue] -= eaten
            meals += eaten
            missed += house.places - eaten
        }
    }

    /// The village runs a co-operative. Split yesterday's takings above
    /// the allowance with households low on coins, including dependants.
    /// The busiest shops keep some profit. No new money enters circulation.
    mutating func dawn() {
        for home in Household.allCases where coins(home) < 5 {
            for shop in Household.allCases {
                let share = min(5 - coins(home), coins(shop) - Self.allowance)
                if share > 0 {
                    pay(shop, share)
                    credit(home, share)
                }
            }
        }
    }

    func valid(reserved: Int) -> Bool {
        let count = Household.allCases.count
        let total = Self.allowance * count
        guard purses.count == count, pantries.count == count,
              purses.allSatisfy({ (0...total).contains($0) }),
              purses.reduce(0, +) + reserved == total,
              (0...1_000_000_000).contains(meals), (0...1_000_000_000).contains(missed),
              (0...meals).contains(shared)
        else { return false }
        return Household.allCases.allSatisfy { (0...($0.places * 2)).contains(portions($0)) }
    }
}
