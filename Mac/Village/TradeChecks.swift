/// Check integer conservation independently of the short journal. A pending
/// appointment must still be feasible from the non-reserved inventories.
extension TradeBook {
    func valid(in state: VillageState) -> Bool {
        let slot = NeighbourShift.duration
        let start = state.elapsed / slot * slot
        let pending = state.elapsed - start < NeighbourShift.midpoint
        guard (0...2).contains(plots), (0...24).contains(field), (0...4).contains(grain),
              (0...6).contains(sacks), sacks.isMultiple(of: 2), (0...2).contains(cloth),
              (0...3).contains(linings), (0...100_000_000).contains(repairs),
              repairs == 0 ? limit == 1 : (9...13).contains(limit),
              (0...limit).contains(wear), totals.balance(self, hours: start / slot + 1)
        else { return false }
        if let failure {
            guard condition != .ready, failure.action == .breakdown, failure.start <= start,
                  failure.validLoad, condition == .fitted ? repairs > 0 && wear == 0 : wear == limit else {
                return false
            }
        } else if condition != .ready { return false }
        let town = state.neighbourhood
        let streets = town.district.visible
        if pending {
            guard cart == dispatch(at: start, streets: streets, bookings: town.bookings,
                                   market: town.market, life: state.life),
                  shift == roster(at: start, streets: streets, life: state.life) else { return false }
        }
        if let cart {
            guard cart.start == start, cart.validLoad, streets.contains(cart.street),
                  (6...17).contains(state.date.hour) else { return false }
        }
        if let shift {
            guard shift.start == start, streets.contains(shift.street), (1...4).contains(shift.quantity),
                  let resident = state.lineage.person(shift.worker), resident.stage(on: state.lineage.day).grown,
                  state.life.appointment?.cast.contains(shift.worker) != true else { return false }
        }
        guard facts.count <= Self.history else { return false }
        var previous = 0, day = 0
        for fact in facts {
            guard (previous...state.elapsed).contains(fact.tick),
                  fact.tick % slot == NeighbourShift.midpoint,
                  (day...state.lineage.day).contains(fact.day),
                  fact.coherent,
                  fact.repair.map({ (1...repairs+1).contains($0) }) != false else { return false }
            previous = fact.tick
            day = fact.day
        }
        return pending || settled(town, at: start + NeighbourShift.midpoint)
    }
}

private extension CartRun {
    var validLoad: Bool {
        guard start >= 0, start.isMultiple(of: NeighbourShift.duration) else { return false }
        switch load {
        case .iron: return quantity == 1
        case .fruit, .flour: return quantity == 2
        case .grain: return (1...2).contains(quantity)
        }
    }
}

private extension TradeTotals {
    func balance(_ book: TradeBook, hours: Int) -> Bool {
        guard [sown, reaped, grown, imported, moved, ground, flour, bolts, patched, tailored, blanks,
               opened, served, planks, braced, aprons, counterUses, batches]
            .allSatisfy({ (0...hours * 3).contains($0) }) else { return false }
        return book.plots == 1 + sown - reaped
            && book.field == 2 + grown + imported - moved - opened
            && (0...3).contains(book.dryPortions) && book.dryPortions == 4 * opened - served
            && book.grain == 1 + moved - ground
            && book.sacks == 2 + 2 * ground - flour
            && book.cloth == 2 + bolts - patched - tailored - aprons
            && (0...1).contains(book.timber) && book.timber == planks - braced
            && book.stallWear >= 0 && book.stallWear == counterUses - TradeBook.boardLife * braced
            && book.apronWear >= 0 && book.apronWear == batches - TradeBook.apronLife * aprons
            && book.linings == 2 + 2 * patched - flour / 2
            && book.repairs + book.pins == blanks
    }
}
