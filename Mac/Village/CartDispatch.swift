/// Reservations must be decided before money or pantry stock changes hands.
/// A stalled cart cannot also carry an ordinary order down another street.
extension MarketCall {
    var freight: CartRun.Load? {
        switch self {
        case .flour: return .flour
        case .fruitCart: return .fruit
        case .iron: return .iron
        default: return nil
        }
    }
}

extension TradeBook {
    func supplied(_ load: CartRun.Load) -> Bool {
        load != .flour || (sacks >= 2 && linings > 0)
    }

    func permits(_ order: MarketCall) -> Bool {
        guard let load = order.freight else { return true }
        return !strained && supplied(load)
    }

    /// While the merchant inspects a worn axle, the carrier stays behind
    /// to sort the delayed parcels. Neither can visit the bread counter.
    func errands(_ calls: [MarketCall]) -> [MarketCall] {
        guard strained else { return calls }
        return calls.map {
            if $0 == .bread(.post) { return .work(.post) }
            if $0 == .bread(.merchant), repairs > 0 || broken { return .work(.merchant) }
            return $0
        }
    }

    func dispatch(at start: Int, streets: [Visit], bookings: [Booking], market: Market,
                  life: VillageLife) -> CartRun? {
        let date = VillageDate(ticks: start)
        guard (6...17).contains(date.hour), !streets.isEmpty else { return nil }
        let stop = failure.flatMap { streets.contains($0.street) ? $0.street : nil }
        let route = stop ?? streets[(wear + repairs) % streets.count]
        func run(_ action: CartRun.Action, _ load: CartRun.Load, _ quantity: Int) -> CartRun {
            CartRun(action: action, load: load, street: route, start: start, quantity: quantity)
        }
        func free(_ trade: LifeTrade) -> Bool {
            guard let holder = life.lineage.holder(trade),
                  life.appointment?.cast.contains(holder.id) != true else { return false }
            return date.hour >= 12 || !life.lineage.events.contains {
                ($0.kind == .retirement || $0.kind == .death) && $0.trade == trade
            }
        }
        if broken, let failure {
            let action: CartRun.Action
            if condition == .forged {
                action = free(.carpenter) ? .fit : .wait
            } else {
                // The smith works on the cart only while the forge is open.
                // A previously booked tackle repair already owns its blank.
                action = date.hour < 15 && market.iron > 0 && free(.smith) ? .forge : .wait
            }
            return run(action, failure.load, failure.quantity)
        }
        if let order = bookings.first(where: { $0.call.freight != nil }),
           let load = order.call.freight {
            // Empty stock, closed hours and standing fifth-day interruptions
            // do not add wear. Only a cart that set out can break down.
            guard !order.waiting || (wear >= limit && supplied(load)
                   && market.possible(order.call, day: date.day)) else { return nil }
            let action: CartRun.Action = order.waiting ? .breakdown : condition == .fitted ? .resume : .haul
            return run(action, load, load == .iron ? 1 : 2)
        }

        // The mill collects grain at ten. A stranded load has first claim
        // on a free slot once the wheel is back on, even on another day.
        let carry = condition == .fitted && failure?.load == .grain
        guard date.hour == 10 || carry, field > 0, grain < 4, free(.merchant),
              !bookings.contains(where: { $0.call.traveller == .merchant || $0.call.host == .merchant }) else {
            return nil
        }
        let count = min(2, field, 4 - grain)
        let action: CartRun.Action = wear >= limit ? .breakdown : condition == .fitted ? .resume : .haul
        return run(action, .grain, count)
    }

    /// Commit only at the midpoint of the booked hour. Orders already
    /// settled by Market are counted here without paying the seller twice.
    mutating func transport(at tick: Int, day: Int, seed: UInt64, market: inout Market) {
        guard let cart else { return }
        let street = cart.street, cargo = cart.load, id = repairID
        switch cart.action {
        case .breakdown:
            failure = cart
            condition = .broken
            record(.breakdown, at: tick, day: day, amount: cart.quantity, load: cargo,
                   street: street, repair: repairs + 1)
            if cargo != .grain {
                record(.delayed, at: tick, day: day, amount: 0, load: cargo, street: street, repair: repairs + 1)
            }
            if market.iron == 0 {
                record(.missingIron, at: tick, day: day, load: .iron, street: street, repair: repairs + 1)
            }
        case .wait:
            if condition == .broken && market.iron == 0 {
                // One emergency blank comes by hand from the quay. The
                // stalled cart is never a prerequisite for its own repair.
                market.spareBlank()
                record(.ironArrived, at: tick, day: day, load: .iron, street: street, repair: id)
            }
        case .forge:
            market.forgePin()
            totals.blanks += 1
            condition = .forged
            record(.forged, at: tick, day: day, load: .iron, street: street, repair: id)
        case .fit:
            repairs += 1
            condition = .fitted
            wear = 0
            var draw = VillageRandom(seed: seed &+ 0xc47 &* UInt64(repairs))
            limit = 9 + draw.choose(5)
            record(.fitted, at: tick, day: day, load: cargo, street: street, repair: id)
        case .haul, .resume:
            if cargo == .grain {
                field -= cart.quantity
                grain += cart.quantity
                totals.moved += cart.quantity
            } else if cargo == .flour {
                sacks -= cart.quantity
                linings -= 1
                totals.flour += cart.quantity
            }
            wear += 1
            condition = .ready
            failure = nil
            record(cart.action == .resume ? .resumed : .delivered, at: tick, day: day,
                   amount: cart.quantity, load: cargo, street: street, repair: id)
            if timber == 0 && cargo != .grain {
                // Carry a replacement board under the ordinary cargo.
                timber += 1
                totals.planks += 1
                record(.timber, at: tick, day: day, street: street)
            }
        }
    }
}
