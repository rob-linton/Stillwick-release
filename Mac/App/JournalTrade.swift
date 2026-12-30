import Foundation

/// The display may see a newer transaction than the storage queue. Join
/// the two histories by recorded occurrence, never by guessing a cause.
enum JournalTrade {
    static func repairs(_ state: VillageState, archive: VillageStore.Archive?) -> [TradeFact] {
        guard let trade = state.neighbourhood.trade else { return [] }
        let tail = trade.facts.filter { $0.repair != nil }
        guard let archive else { return tail }
        do {
            let rows = try archive.repairs(village: state.village, through: state.elapsed)
            let decoder = JSONDecoder()
            var log = [TradeFact]()
            for row in rows {
                let fact = try decoder.decode(TradeFact.self, from: row)
                guard fact.coherent, let id = fact.repair, (1...trade.repairs+1).contains(id),
                      ((log.last?.day ?? 0)...state.lineage.day).contains(fact.day),
                      ((log.last?.tick ?? 0)...state.elapsed).contains(fact.tick),
                      (0...10).contains(fact.quantity) else { return tail }
                log.append(fact)
            }
            let saved = log.last?.tick ?? -1
            // The first retained tick may contain just the last of several
            // simultaneous entries. Every later tick is complete. A damaged
            // archive must not override those authoritative events.
            let boundary = trade.facts.count == TradeBook.history ? trade.facts[0].tick : -1
            guard log.filter({ $0.tick > boundary }) == tail.filter({ $0.tick > boundary && $0.tick <= saved })
            else { return tail }
            log.append(contentsOf: tail.filter { $0.tick > saved })
            return Array(log.suffix(64))
        } catch { return tail }
    }
}

extension TradeFact {
    var timestamp: String {
        let time = VillageDate(ticks: tick)
        return String(format: "%02d:%02d", time.hour, time.minute)
    }

    var account: String {
        let cargo = load?.rawValue ?? "goods"
        func units(_ one: String, _ many: String) -> String {
            quantity == 1 ? "one " + one : "\(quantity) " + many
        }
        switch kind {
        case .sown: return "The grower sowed a plot of grain."
        case .harvest: return "The grower brought in \(units("basket", "baskets")) of grain."
        case .grainImport: return "The supply boat brought \(units("basket", "baskets")) of grain."
        case .milled: return "The miller ground enough flour to fill \(units("sack", "sacks"))."
        case .cloth: return "A bolt of cloth arrived at the quay."
        case .mended: return "The tailor stitched \(units("sack lining", "sack linings")) for the merchant."
        case .wedding: return "The tailor finished the wedding embroidery."
        case .supper: return "The village shared \(units("bowl", "bowls")) of porridge at supper."
        case .breakdown: return "The cart broke down while carrying \(cargo)."
        case .missingIron: return "The forge had no iron for a replacement pin."
        case .ironArrived: return "A carrier brought an iron blank from the quay on foot."
        case .forged: return "The smith forged a new axle pin."
        case .fitted: return "The carpenter fitted the pin and secured the wheel."
        case .resumed: return "The cart returned to service with a delivery of \(cargo)."
        case .delayed: return "The \(cargo) delivery had to wait."
        case .delivered:
            let amount: String
            switch load {
            case .flour: amount = units("sack", "sacks") + " of flour"
            case .iron: amount = units("iron blank", "iron blanks")
            case .fruit: amount = units("piece", "pieces") + " of fruit"
            case .grain: amount = units("basket", "baskets") + " of grain"
            case nil: amount = "the goods"
            }
            return "The merchant delivered \(amount)."
        case .baked:
            if quantity == 0 { return "The baker baked a batch. The counter was already full." }
            return "The baker set out \(units("fresh loaf", "fresh loaves"))."
        case .shortFlour: return "The baker ran out of flour and missed a batch."
        case .shared: return "The baker took a spare loaf to the \(recipient?.role.journalName ?? "neighbour")."
        case .timber: return "The merchant brought a replacement plank for the stall."
        case .clothes: return "The tailor mended the baker’s work apron."
        case .stall: return "The carpenter replaced a worn plank at the fruit stall."
        case .tackle: return "The smith repaired the fishing tackle."
        }
    }
}
