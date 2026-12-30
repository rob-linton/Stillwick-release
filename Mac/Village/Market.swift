/// Whole units available for the next order. A booking holds the promised
/// coins and goods until its midpoint. The smith's order for rolls and the
/// counter's single loaves are separate inventories.
struct Market: Codable, Equatable {
    private(set) var homes = Households()
    private(set) var fruit = 3, fish = 0, flour = 1, loaves = 2
    private(set) var catchBox = 0, tackle = 2, iron = 1
    private(set) var trays = 0, bakedTrays = 0, importedTrays = 0
    private(set) var repairs = 0, imports = 0, sales = 0, shortages = 0
    private(set) var letters = 0, letterDelivered = false

    /// The paid rod is fitted only after existing reservations settle.
    mutating func fitRod() { tackle = 2 }

    mutating func dawn() {
        homes.dawn()
        letterDelivered = false
    }

    mutating func supper(spare: Int = 0) {
        homes.supper(spare: spare)
        fish = 0
        catchBox = 0
    }

    mutating func feedForge() {
        homes.serve(.forge, 1)
    }

    mutating func spareBlank() {
        precondition(iron == 0)
        iron = 1
        imports += 1
    }

    mutating func forgePin() {
        precondition(iron == 1)
        iron -= 1
    }

    /// The apprentice's standing order has priority. An outside order is
    /// recorded explicitly when an unusually busy shop outruns its ovens.
    mutating func openTray() {
        if trays == 0 {
            importedTrays += 1
        } else {
            trays -= 1
        }
    }

    func possible(_ call: MarketCall, day: Int) -> Bool {
        if let payment = call.payment, homes.coins(payment.buyer) < payment.price { return false }
        switch call {
        case .flour: return flour <= 3 && !day.isMultiple(of: 5)
        case .bake: return flour > 0
        case .cast: return tackle > 0 && catchBox < 2
        case .landing: return catchBox > 0 && fish < 6
        case .iron: return iron == 0 && !day.isMultiple(of: 5)
        case .repair: return iron > 0 && tackle < 2
        case .fruit: return fruit > 0
        case .fish: return fish > 0
        case .bread: return loaves > 0
        case .giftLoaf: return loaves >= 5 && homes.portions(.cottage) <= Household.cottage.places
        case let .provision(recipient): return loaves >= 3 && homes.needs(recipient)
        default: return true
        }
    }

    mutating func reserve(_ call: MarketCall, releasing: Bool = false) {
        let quantity = releasing ? -1 : 1
        if let payment = call.payment { homes.pay(payment.buyer, quantity * payment.price) }
        switch call.reserved {
        case .flour: flour -= quantity
        case .tackle: tackle -= quantity
        case .catchBox: catchBox -= quantity
        case .iron: iron -= quantity
        case .fruit: fruit -= quantity
        case .fish: fish -= quantity
        case .loaf: loaves -= quantity
        case nil: break
        }
    }

    mutating func settle(_ booking: Booking, picking: Int = 1) {
        guard !booking.waiting else {
            shortages += 1
            return
        }
        let call = booking.call
        if let payment = call.payment { homes.credit(payment.seller, payment.price) }
        switch call {
        case .flour:
            flour += 2
            imports += 1
        case .bake:
            if trays < 3 {
                trays += 1
                bakedTrays += 1
            }
            loaves = min(12, loaves + 3)
            homes.serve(.bakery, 1)
        case .harvest: fruit = min(8, fruit + picking)
        case .fruitCart:
            fruit = min(8, fruit + 2)
            imports += 1
        case .cast: catchBox += 1
        case .landing: fish += 1
        case .iron:
            iron += 1
            imports += 1
        case .repair:
            tackle = 2
            repairs += 1
        case .letter:
            letterDelivered = true
            letters += 1
        case .fruit, .fish, .bread:
            homes.serve(call.traveller.home, 1)
            sales += 1
        case .giftLoaf: homes.serve(.cottage, 1)
        case let .provision(recipient): homes.serve(recipient.home, 1)
        default: break
        }
    }

    func valid(reserved: Int = 0) -> Bool {
        homes.valid(reserved: reserved) && (0...8).contains(fruit) && (0...6).contains(fish)
            && (0...5).contains(flour) && (0...12).contains(loaves) && (0...2).contains(catchBox)
            && (0...2).contains(tackle) && (0...1).contains(iron) && (0...3).contains(trays)
            && trays <= bakedTrays
            && [bakedTrays, importedTrays, repairs, imports, sales, shortages, letters].allSatisfy {
                (0...1_000_000_000).contains($0)
            }
    }
}
