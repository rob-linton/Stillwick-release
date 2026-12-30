/// A small almanac carried in the village snapshot. Count settled units,
/// including the effects of capacity limits, never the size of an order.
struct SeasonRecord: Codable, Equatable {
    fileprivate let quarter: Int
    var year: Int { quarter / 4 + 1 }
    var season: VillageSeason { VillageSeason(day: (quarter % 4) * 90) }
    private(set) var harvest = 0
    private(set) var imports = 0
    private(set) var fish = 0
    private(set) var gifts = 0

    fileprivate func possible(over days: Int) -> Bool {
        let pickings = season.yield(at: 6) + (season == .autumn ? 1 : 0)
        let landings = season == .winter ? 1 : 2
        return (0...days * pickings).contains(harvest) && (0...days * 2).contains(imports)
            && (0...days * landings).contains(fish) && (0...days).contains(gifts)
    }

    /// Capture only the stalls and pantry being counted. Retaining the
    /// market itself would copy household arrays during a sale.
    struct Stock {
        let fruit, fish, portions, loaves: Int
        init(_ market: Market) {
            fruit = market.fruit
            fish = market.fish
            loaves = market.loaves
            portions = market.homes.portions(.cottage)
        }
    }

    fileprivate mutating func count(_ call: MarketCall, before: Stock, after: Market) {
        switch call {
        case .harvest: harvest += after.fruit - before.fruit
        case .fruitCart: imports += after.fruit - before.fruit
        case .landing: fish += after.fish - before.fish
        case .giftLoaf: gifts += after.homes.portions(.cottage) - before.portions
        default: break
        }
    }
}

struct SeasonBook: Codable, Equatable {
    private(set) var records: [SeasonRecord]

    init(day: Int) { records = [SeasonRecord(quarter: day / 90)] }

    mutating func open(day: Int) {
        guard records.last?.quarter != day / 90 else { return }
        if records.count == 4 { records.removeFirst() }
        records.append(SeasonRecord(quarter: day / 90))
    }

    mutating func count(_ order: Booking, before: SeasonRecord.Stock, after: Market) {
        guard !order.waiting else { return }
        records[records.count - 1].count(order.call, before: before, after: after)
    }

    func valid(day: Int) -> Bool {
        guard (1...4).contains(records.count) else { return false }
        for (offset, record) in records.reversed().enumerated() {
            guard record.quarter >= 0, record.quarter == day / 90 - offset,
                  record.possible(over: offset == 0 ? day % 90 + 1 : 90) else { return false }
        }
        return true
    }
}
