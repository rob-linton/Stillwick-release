/// A household belongs to people, independent of the counter currently
/// employing them. Members share their savings and provisions.
struct HouseAccount: Codable, Equatable {
    let home: Int
    var members = [Int]()
    var coins = 0, portions = 0
    var income = 0, expenses = 0
    var suppers = 0

    /// Protect the family's next breakfast and all places at supper
    /// without a market meal. Only the surplus may travel as a gift.
    var need: Int { max(0, members.count + suppers - portions) }
    var spare: Int { max(0, portions - members.count - suppers) }
    var room: Int { max(0, 4 * members.count - portions) }

    private enum CodingKeys: String, CodingKey {
        case home = "h", members = "m", coins = "c", portions = "p"
        case income = "i", expenses = "e", suppers = "s"
    }

    /// Divide a joint balance when residents move. Keep every remainder
    /// with an actual person, in stable birth ID order.
    func share(of amount: Int, at index: Int) -> Int {
        amount / members.count + (index < amount % members.count ? 1 : 0)
    }
}

struct HouseTransfer: Codable, Equatable {
    enum Kind: String, Codable { case inheritance, support, gift }

    let kind: Kind
    let day, tick, from, to, coins, portions: Int
    // A sponsored gift moves food from giver to recipient. Its coin, if
    // agreed, travels from the original sponsor to that same giver.
    var sponsor: Int?

    private enum CodingKeys: String, CodingKey {
        case kind = "k", day = "d", tick = "t", from = "f", to = "r", coins = "c", portions = "p", sponsor = "s"
    }
}

extension LifeTrade {
    /// The ten original market seats are still served by Stage 10.
    var eatsAtMarket: Bool {
        switch self {
        case .apprentice, .smith, .baker, .fruit, .post, .fisher, .elder, .child, .merchant, .tea:
            return true
        default: return false
        }
    }
}
