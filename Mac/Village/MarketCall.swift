/// A call names the travelling and receiving parties together. A counter
/// can promise its stock to only one visitor in each hour.
enum MarketCall: Codable, Equatable {
    enum Item { case flour, tackle, catchBox, iron, fruit, fish, loaf }
    case flour, harvest, bake, cast, landing, fruitCart, iron, repair
    case letter(Neighbour), fruit(Neighbour), fish(Neighbour), bread(Neighbour)
    case visit(Neighbour, Neighbour), work(Neighbour), home(Neighbour)
    case giftLoaf, watchOven, provision(Neighbour)

    var traveller: Neighbour {
        switch self {
        case .flour, .fruitCart, .iron: return .merchant
        case .cast, .landing, .repair: return .fisher
        case .bake, .giftLoaf, .provision: return .baker
        case .watchOven: return .child
        case .harvest: return .fruit
        case .letter: return .post
        case let .fruit(p), let .fish(p), let .bread(p), let .visit(p, _), let .work(p), let .home(p): return p
        }
    }

    var host: Neighbour? {
        switch self {
        case .fruit, .fish, .fruitCart, .landing: return .fruit
        case .bread, .flour: return .baker
        case .giftLoaf: return .elder
        case let .letter(p), let .visit(_, p), let .provision(p): return p
        default: return nil
        }
    }

    var task: NeighbourTask {
        switch self {
        case .flour, .fruitCart, .landing, .iron, .letter, .giftLoaf, .provision: return .deliver
        case .fruit, .fish, .bread: return .shop
        case .visit: return .visit
        case .home: return .home
        default: return .work
        }
    }

    var reserved: Item? {
        switch self {
        case .bake: return .flour
        case .cast: return .tackle
        case .landing: return .catchBox
        case .repair: return .iron
        case .fruit: return .fruit
        case .fish: return .fish
        case .bread, .giftLoaf, .provision: return .loaf
        default: return nil
        }
    }

    var payment: (buyer: Household, seller: Household, price: Int)? {
        switch self {
        case .flour: return (.bakery, .cart, 2)
        case .fruitCart: return (.orchard, .cart, 1)
        case .landing: return (.orchard, .quay, 1)
        case .iron: return (.forge, .cart, 1)
        case .repair: return (.quay, .forge, 1)
        case let .letter(p): return (p.home, .post, 1)
        case let .fruit(p), let .fish(p): return (p.home, .orchard, 1)
        case let .bread(p): return (p.home, .bakery, 1)
        default: return nil
        }
    }
}

/// Locked at the start of an hour. The two sides finish their gestures
/// even after a transfer or meeting has changed the next decision.
struct Booking: Codable, Equatable {
    let call: MarketCall
    let waiting, friendly: Bool

    func shift(_ person: Neighbour, start: Int) -> NeighbourShift? {
        let host = call.host == person
        guard host || call.traveller == person else { return nil }
        let task: NeighbourTask = host && call.task != .visit ? .work : call.task
        return NeighbourShift(start: start, task: waiting ? .wait : task,
                              partner: host ? call.traveller : call.host, friendly: friendly, host: host)
    }
}
