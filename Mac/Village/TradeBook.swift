/// A booking lasts the whole market hour. The transfer occurs halfway
/// through, so the second half must still show the same traveller and load.
struct CartRun: Codable, Equatable {
    enum Action: String, Codable { case haul, breakdown, forge, fit, resume, wait }
    enum Load: String, Codable { case flour, fruit, iron, grain }

    let action: Action
    let load: Load
    let street: Visit
    let start: Int
    let quantity: Int
}

struct ProductionShift: Codable, Equatable {
    enum Kind: String, Codable { case sow, harvest, mill, mend, wedding, clothes, stall }
    let kind: Kind
    let worker: Int
    let street: Visit
    let quantity: Int
    let start: Int
}

/// Facts carry both clocks. Several watched dates can fall in a season,
/// and an accelerated calendar can cross many dates between two trips.
struct TradeFact: Codable, Equatable {
    enum Kind: String, Codable {
        case sown, harvest, grainImport, milled, cloth, mended, wedding, supper
        case breakdown, missingIron, ironArrived, forged, fitted, resumed
        case delayed, delivered, baked, shortFlour, tackle, shared
        case timber, clothes, stall
    }

    let day, tick: Int
    let kind: Kind
    let load: CartRun.Load?
    let quantity: Int
    let repair: Int?
    let street: Visit?
    var recipient: Neighbour? = nil

    private enum CodingKeys: String, CodingKey {
        case day = "d", tick = "t", kind = "k", load = "l", quantity = "q", repair = "r", street = "s"
        case recipient = "p"
    }
}

struct TradeBook: Codable, Equatable {
    enum Condition: String, Codable { case ready, broken, forged, fitted }

    // Counters and stocks use whole units. The first field is already sown.
    var plots = 1, field = 2, grain = 1, sacks = 2
    var cloth = 2, linings = 2
    var timber = 0, apronWear = 0, stallWear = 0
    var dryPortions = 0
    var condition = Condition.ready
    var wear = 0, limit = 1, repairs = 0
    var failure: CartRun?
    var cart: CartRun?
    var shift: ProductionShift?
    var totals = TradeTotals()
    private(set) var facts = [TradeFact]()

    var pins: Int { condition == .forged ? 1 : 0 }
    var broken: Bool { condition == .broken || condition == .forged }
    var strained: Bool { broken || wear >= limit }
    var repairID: Int? { condition == .ready ? nil : repairs + (broken ? 1 : 0) }

    // Keep the last few days of exact evidence in the same small scene
    // envelope. Totals and ongoing work survive its oldest entry expiring.
    static let history = 36
    mutating func record(_ kind: TradeFact.Kind, at tick: Int, day: Int, amount: Int = 1,
                         load: CartRun.Load? = nil, street: Visit? = nil, repair: Int? = nil,
                         recipient: Neighbour? = nil) {
        if facts.count == Self.history { facts.removeFirst() }
        facts.append(TradeFact(day: day, tick: tick, kind: kind, load: load, quantity: amount,
                               repair: repair, street: street, recipient: recipient))
    }
}

/// A compact independent check of the physical flows, including the grain
/// held at the field while the axle is being repaired.
struct TradeTotals: Codable, Equatable {
    var sown = 0, reaped = 0, grown = 0, imported = 0, moved = 0
    var ground = 0, flour = 0, bolts = 0, patched = 0, tailored = 0
    var blanks = 0
    var opened = 0, served = 0
    var planks = 0, braced = 0, aprons = 0, counterUses = 0, batches = 0
}

extension TradeBook {
    mutating func plan(at start: Int, streets: [Visit], bookings: [Booking], market: Market, life: VillageLife) {
        cart = dispatch(at: start, streets: streets, bookings: bookings, market: market, life: life)
        shift = roster(at: start, streets: streets, life: life)
    }

    mutating func note(_ order: Booking, at tick: Int, day: Int, before: SeasonRecord.Stock, after: Market) {
        if !order.waiting { wearFrom(order.call) }
        if let load = order.call.freight, order.waiting, cart?.action != .breakdown {
            // A regular fifth-day closure or an empty mill would have
            // prevented the sale even if the cart had been available.
            let blocked = broken && supplied(load) && after.possible(order.call, day: VillageDate(ticks: tick).day)
            record(.delayed, at: tick, day: day, amount: 0, load: load,
                   street: cart?.street, repair: blocked ? repairID : nil)
        }
        if order.call == .bake {
            // There is one flour run per morning, for two batches.
            // Attribute only today's actual unmet orders to that delay.
            let shortage = order.waiting ? facts.last {
                $0.kind == .delayed && $0.load == .flour && $0.day == day
            }?.repair : nil
            record(order.waiting ? .shortFlour : .baked, at: tick, day: day,
                   amount: after.loaves - before.loaves, load: .flour, repair: shortage)
        }
        if case let .provision(recipient) = order.call, !order.waiting {
            record(.shared, at: tick, day: day,
                   repair: cart?.action == .breakdown ? repairs + 1 : repairID, recipient: recipient)
        }
        if order.call == .repair && !order.waiting {
            record(.tackle, at: tick, day: day, load: .iron)
        }
    }
}
