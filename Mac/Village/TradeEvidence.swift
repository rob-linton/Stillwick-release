/// A restored projection can begin in the second half of the hour, after
/// stock has moved. Cross-check the retained pose against the actual event
/// instead of recreating an earlier plan from the changed stock.
extension TradeBook {
    func settled(_ town: Neighbourhood, at tick: Int) -> Bool {
        var moved: TradeFact?
        var made: TradeFact?
        var lunch: Neighbour?
        for fact in facts.reversed() {
            guard fact.tick == tick else { break }
            switch fact.kind {
            case .breakdown, .forged, .fitted, .resumed, .delivered:
                guard moved == nil else { return false }
                moved = fact
            case .sown, .harvest, .milled, .mended, .wedding, .clothes, .stall:
                guard made == nil else { return false }
                made = fact
            case .shared:
                guard lunch == nil else { return false }
                lunch = fact.recipient
            default: break
            }
        }
        let served = town.bookings.compactMap { booking -> Neighbour? in
            if case let .provision(person) = booking.call, !booking.waiting { return person }
            return nil
        }
        guard served.count <= 1, served.first == lunch else { return false }
        if let shift {
            let expected: TradeFact.Kind
            switch shift.kind {
            case .sow: expected = .sown
            case .harvest: expected = .harvest
            case .mill: expected = .milled
            case .mend: expected = .mended
            case .wedding: expected = .wedding
            case .clothes: expected = .clothes
            case .stall: expected = .stall
            }
            guard made?.kind == expected, made?.street == shift.street,
                  made?.quantity == shift.quantity else { return false }
        } else if made != nil { return false }

        guard let cart else { return moved == nil }
        if cart.action == .wait {
            return moved == nil && broken && failure?.load == cart.load && failure?.quantity == cart.quantity
        }
        guard let moved, moved.street == cart.street else { return false }
        switch cart.action {
        case .wait: return false
        case .breakdown:
            return condition == .broken && failure == cart && moved.kind == .breakdown
                && moved.repair == repairID && moved.load == cart.load && moved.quantity == cart.quantity
        case .forge:
            return condition == .forged && moved.kind == .forged && moved.repair == repairID
                && failure?.load == cart.load && failure?.quantity == cart.quantity
        case .fit:
            return condition == .fitted && moved.kind == .fitted && moved.repair == repairID
                && failure?.load == cart.load && failure?.quantity == cart.quantity
        case .haul, .resume:
            guard condition == .ready, wear > 0, moved.load == cart.load, moved.quantity == cart.quantity,
                  moved.kind == (cart.action == .resume ? .resumed : .delivered) else { return false }
            if cart.action == .resume && moved.repair != repairs { return false }
            return cart.load == .grain || town.bookings.contains { !$0.waiting && $0.call.freight == cart.load }
        }
    }
}

extension TradeFact {
    var coherent: Bool {
        guard (recipient != nil) == (kind == .shared) else { return false }
        switch kind {
        case .shared: return quantity == 1 && recipient.map(HelpChoice.neighbours.contains) == true
        case .baked: return load == .flour && (0...3).contains(quantity)
        case .shortFlour: return load == .flour && quantity == 0
        case .delayed: return quantity == 0 && load != nil
        case .supper: return load == .grain && (1...10).contains(quantity)
        case .grainImport: return load == .grain && (1...3).contains(quantity)
        case .milled: return street != nil && (quantity == 2 || quantity == 4)
        case .mended: return street != nil && quantity == 2
        case .harvest: return street != nil && (1...3).contains(quantity)
        case .sown, .wedding, .clothes, .stall, .timber: return street != nil && quantity == 1
        case .cloth: return quantity == 1
        case .tackle: return quantity == 1 && load == .iron
        case .missingIron, .ironArrived, .forged:
            return street != nil && repair != nil && load == .iron && quantity == 1
        case .fitted:
            return street != nil && repair != nil && load != nil && quantity == 1
        case .resumed, .breakdown, .delivered:
            return street != nil && load != nil && (1...2).contains(quantity)
                && (repair == nil) == (kind == .delivered)
        }
    }
}
