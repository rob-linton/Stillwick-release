extension HouseholdEconomy {
    /// Base pay reflects the workshop. The orchard, oven and river also
    /// depend on completed work below. Children draw on the joint purse.
    private func wage(_ person: Villager) -> Int {
        guard person.stage(on: day).grown else { return 0 }
        switch person.trade {
        case .fisher: return 0
        case .doctor, .teacher, .carpenter: return 3
        case .baker, .fruit, .apprentice, .post, .elder, nil: return 1
        default: return 2
        }
    }

    mutating func pay(_ amount: Int, to i: Int) {
        let paid = min(fund, amount)
        accounts[i].income += paid
        accounts[i].coins += paid
        fund -= paid
    }

    mutating func spend(_ amount: Int, at i: Int) {
        accounts[i].coins -= amount
        accounts[i].expenses += amount
        fund += amount
    }

    mutating func payDay(_ lineage: Lineage, tick: Int) {
        for i in accounts.indices {
            // Savings stay in the family up to nine credits a person.
            // Yesterday's excess funds today's work and pensions.
            let excess = accounts[i].coins - 9 * accounts[i].members.count
            if excess > 0 { spend(excess, at: i) }
        }
        for person in lineage.people {
            if let i = index(person.id) { pay(wage(person), to: i) }
        }
        for elder in lineage.people where elder.stage(on: day) == .elder {
            guard let i = index(elder.id), accounts[i].coins < 3 * accounts[i].members.count else { continue }
            // Help a parent or former guardian from an independent home.
            for child in lineage.people where child.stage(on: day).grown &&
                (child.parents.contains(elder.id) || child.carers.contains(elder.id)) {
                guard let j = index(child.id), i != j,
                      accounts[j].coins > 4 * accounts[j].members.count else { continue }
                accounts[j].coins -= 1
                accounts[j].expenses += 1
                accounts[i].coins += 1
                accounts[i].income += 1
                record(.support, tick: tick, from: child.id, to: elder.id, coins: 1)
                break
            }
        }
    }

    /// Piecework comes out of the co-operative wage fund. A failed
    /// order earns nothing. A new holder gets the next shift's pay.
    mutating func payWork(_ lineage: Lineage, street: Neighbourhood, smithPresent: Bool) {
        for booking in street.bookings where !booking.waiting {
            if booking.call == .repair && !smithPresent { continue }
            switch booking.call {
            case .bake, .harvest, .landing, .letter, .repair:
                let role: LifeTrade = booking.call == .repair ? .smith : booking.call.traveller.role
                if let worker = lineage.holder(role), let i = index(worker.id) {
                    pay(booking.call == .landing ? 2 : 1, to: i)
                }
            default: break
            }
        }
        if let shift = street.production, let i = index(shift.worker) { pay(1, to: i) }
        if let action = street.cartRun?.action, action == .fit || action == .forge,
           let worker = lineage.holder(action == .fit ? .carpenter : .smith), let i = index(worker.id) {
            pay(1, to: i)
        }
    }
}
