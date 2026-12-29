import Foundation

enum BreadEvent: String, Codable {
    case offered, received, packed
}

/// A paper tray holds four rolls. A reservation stays with the basket
/// across pauses. Baking a fresh batch is the boundary of this first trade.
struct Inventory: Codable, Equatable {
    private(set) var baked = 24
    private(set) var bakery = 20
    private(set) var basket = 4
    private(set) var stool = 0
    private(set) var forge = 0
    var balanced: Bool {
        [baked,bakery,basket,stool,forge].allSatisfy { (0...1_000_000_000).contains($0) && $0 % 4 == 0 }
            && baked == bakery + basket + stool + forge
    }

    mutating func transfer(_ event: BreadEvent) {
        switch event {
        case .offered:
            precondition(basket == 4 && stool == 0)
            basket = 0
            stool = 4
        case .received:
            precondition(stool == 4)
            stool = 0
            forge += 4
        case .packed:
            precondition(basket == 0 && stool == 0)
            if bakery == 0 { baked += 24; bakery += 24 }
            bakery -= 4
            basket = 4
        }
    }
}

struct Receipt: Codable, Equatable {
    let round: Int
    let event: BreadEvent
    let tick: Int
}
