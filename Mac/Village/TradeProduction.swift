/// Extra shifts are posted after the market and families have booked
/// their people. Keep the same local grower, miller and tailor where
/// possible. A ceremony, death or change of shop takes precedence.
extension TradeBook {
    /// Split a bag of whole grain into four dry portions. Cook only for
    /// tables still short after sharing. Never take a stalled shipment.
    mutating func supper(_ need: Int, at tick: Int, day: Int) -> Int {
        guard need > 0 else { return 0 }
        let bags = max(0, need - dryPortions + 3) / 4
        let held = failure?.load == .grain ? failure?.quantity ?? 0 : 0
        let collected = min(max(0, field - held), bags)
        if bags > collected {
            totals.imported += bags - collected
            record(.grainImport, at: tick, day: day, amount: bags - collected, load: .grain)
        }
        field -= collected
        dryPortions += bags * 4 - need
        totals.opened += bags
        totals.served += need
        record(.supper, at: tick, day: day, amount: need, load: .grain)
        return need
    }

    func roster(at start: Int, streets: [Visit], life: VillageLife) -> ProductionShift? {
        let date = VillageDate(ticks: start)
        guard [7, 8, 9, 14, 15, 16, 17].contains(date.hour), !streets.isEmpty else { return nil }
        let season = VillageSeason(day: life.lineage.day)
        let kind: ProductionShift.Kind, amount: Int, role: Int
        switch date.hour {
        case 7 where season != .winter && plots < 2:
            kind = .sow
            amount = 1
            role = 0
        case 8 where season != .winter && plots > 0 && field < 24:
            // A missed sowing cannot be made up with same-day grain.
            if plots == 1, facts.last?.kind == .sown,
               facts.last?.tick == start - NeighbourShift.midpoint { return nil }
            kind = .harvest
            amount = min(season == .autumn ? 3 : season == .summer ? 2 : 1, 24 - field)
            role = 0
        case 9 where cloth > 0 && life.lineage.events.contains(where: { $0.kind == .wedding }):
            kind = .wedding
            amount = 1
            role = 2
        case 14 where sacks <= 4 && grain > 0:
            kind = .mill
            amount = 2 * min(2, grain, (6 - sacks) / 2)
            role = 1
        case 15 where apronWear >= Self.apronLife && cloth > (linings <= 1 ? 1 : 0):
            kind = .clothes
            amount = 1
            role = 2
        case 16 where cloth > 0 && linings <= 1:
            kind = .mend
            amount = 2
            role = 2
        case 17 where needsBoard:
            guard cart?.action != .fit, let carpenter = life.lineage.holder(.carpenter),
                  life.appointment?.cast.contains(carpenter.id) != true else { return nil }
            let street: Visit = streets.contains(.market) ? .market : streets[date.day % streets.count]
            return ProductionShift(kind: .stall, worker: carpenter.id, street: street, quantity: 1, start: start)
        default: return nil
        }
        let adults: [LifeTrade] = [.florist, .clockmaker, .musician, .teacher, .doctor]
        let others = streets.filter { $0 != cart?.street }
        let lanes = others.isEmpty ? streets : others
        let street = lanes[(date.day + role) % lanes.count]
        for offset in adults.indices {
            let trade = adults[(role + offset) % adults.count]
            guard let worker = life.lineage.holder(trade),
                  worker.stage(on: life.lineage.day).grown,
                  life.appointment?.cast.contains(worker.id) != true else { continue }
            if date.hour < 12, life.lineage.events.contains(where: {
                ($0.kind == .retirement || $0.kind == .death) && $0.trade == trade
            }) { continue }
            return ProductionShift(kind: kind, worker: worker.id, street: street, quantity: amount, start: start)
        }
        return nil
    }

    mutating func produce(at tick: Int, day: Int) {
        if let shift {
            let kind: TradeFact.Kind
            switch shift.kind {
            case .sow:
                kind = .sown
                plots += 1
                totals.sown += 1
            case .harvest:
                kind = .harvest
                plots -= 1
                field += shift.quantity
                totals.reaped += 1
                totals.grown += shift.quantity
            case .mill:
                kind = .milled
                grain -= shift.quantity / 2
                sacks += shift.quantity
                totals.ground += shift.quantity / 2
            case .mend:
                kind = .mended
                cloth -= 1
                linings += shift.quantity
                totals.patched += 1
            case .wedding:
                kind = .wedding
                cloth -= 1
                totals.tailored += 1
            case .clothes:
                kind = .clothes
                cloth -= 1
                apronWear -= Self.apronLife
                totals.aprons += 1
            case .stall:
                kind = .stall
                timber -= 1
                stallWear -= Self.boardLife
                totals.braced += 1
            }
            record(kind, at: tick, day: day, amount: shift.quantity, street: shift.street)
        }

        // The supply boat brings raw material to the dock. It cannot
        // deliver a finished sack to the bakery or bypass the mill.
        if VillageDate(ticks: tick).hour == 8 {
            if field == 0 && grain == 0 && sacks < 4 {
                field += 2
                totals.imported += 2
                record(.grainImport, at: tick, day: day, amount: 2, load: .grain)
            }
            if cloth < 2 {
                cloth += 1
                totals.bolts += 1
                record(.cloth, at: tick, day: day)
            }
        }
    }
}
