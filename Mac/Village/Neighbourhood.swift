/// Two deadlines per village hour. Every booking, reservation, encounter
/// and payment lives in the same atomic snapshot as the bread receipts.
struct Neighbourhood: Codable, Equatable {
    private(set) var revision: Int
    private(set) var district: District
    private let openingBatches: Int
    private(set) var closed: [Neighbour]?
    private(set) var leave: [Neighbour]?

    mutating func changeHolders(_ roles: [LifeTrade], closures: [Neighbour]?) {
        closed = closures
        guard !roles.isEmpty else { return }
        friends.vacate(Set(roles.compactMap { Neighbour(rawValue: $0.rawValue) }))
        history?.vacate(Set(roles.compactMap { LifeTrade.allCases.firstIndex(of: $0).flatMap(Person.init(rawValue:)) }))
    }
    mutating func replaceTackle() { market.fitRod() }

    private(set) var market = Market()
    // Stage 09 may already have taken the buyer's coins. Give that order
    // its original terms, then open the new books at the next full hour.
    private(set) var trade: TradeBook?
    var cartRun: CartRun? { trade?.cart }
    var production: ProductionShift? { trade?.shift }
    // An older snapshot can open in the middle of a reservation. Honour it
    // under its original terms. Begin recording at the next complete hour.
    private var seasons: SeasonBook? = SeasonBook(day: 0)
    var seasonalRecords: [SeasonRecord] { seasons?.records ?? [] }
    private var bookedSeason: VillageSeason? { seasonalRecords.last?.season }
    private(set) var friends = Friendships()
    // Absent only when reading a version 2 settlement. Keep the existing
    // bookings intact until the next hour, even in the middle of a gift.
    private var history: SocialLife? = SocialLife()
    var society: SocialLife { history ?? SocialLife() }
    mutating func migrateHistory() -> Bool {
        // A genuine Stage 06 snapshot cannot contain a committed invitation.
        guard history == nil else { return false }
        history = SocialLife(firstHour: revision / 2 + 1)
        return true
    }
    mutating func accept(_ choice: Invitation) { history?.invite(choice) }
    mutating func accept(_ choice: HelpChoice) { history?.help = choice }
    private(set) var bookings = [Booking]()
    private var start: Int { revision / 2 * NeighbourShift.duration }
    private var pending: Bool { revision.isMultiple(of: 2) }

    // Goods stay on display until the actual handover.
    private func held(_ item: MarketCall.Item) -> Int {
        pending && bookings.contains(where: { !$0.waiting && $0.call.reserved == item }) ? 1 : 0
    }
    var flour: Int { market.flour + held(.flour) }
    var loaves: Int { market.loaves + held(.loaf) }
    var fruit: Int { market.fruit + held(.fruit) }
    var fish: Int { market.fish + held(.fish) }
    var letterDelivered: Bool { market.letterDelivered }

    init(seed: UInt64, streets: District, ticks: Int = 0, inventory: Inventory = Inventory(), legacy: Bool = false) {
        revision = max(0, ticks) / NeighbourShift.midpoint
        district = streets
        openingBatches = inventory.baked / Inventory.batch
        trade = legacy ? nil : TradeBook()
        // A Stage 05 save can open midway through an hour. Never invent a
        // transaction whose completion time is already in the past.
        if pending { book(seed) }
    }

    mutating func initialDistrict(_ streets: District) { district = streets }

    mutating func planTrade(_ life: VillageLife) {
        guard trade != nil else { return }
        let opening = start
        trade?.plan(at: opening, streets: district.visible, bookings: bookings, market: market, life: life)
    }

    func shift(_ person: Neighbour) -> NeighbourShift? {
        for booking in bookings {
            if let shift = booking.shift(person, start: start) { return shift }
        }
        return nil
    }

    private mutating func book(_ seed: UInt64) {
        let date = VillageDate(ticks: start)
        if date.hour == 5 {
            market.dawn()
            friends.fade(day: date.day)
            history?.dawn(date.day)
        }
        if date.hour == 12, society.help?.day != date.day,
           let choice = HelpPlan(self, day: date.day).fallback { history?.help = choice }
        reserve(date, seed: seed)
        if date.hour == 19, society.invitation?.day != date.day,
           case let .visit(guest, .tea)? = bookings.first?.call {
            let support = society.memories.known(to: .tea).filter { $0.other == Person(guest) }
            history?.invite(Invitation(day: date.day, guest: guest, provider: Invitation.rules,
                                       evidence: support.map(\.mark)))
        }
    }

    private mutating func reserve(_ date: VillageDate, seed: UInt64) {
        bookings.removeAll(keepingCapacity: true)
        let active = revision / 2 >= society.firstHour
        var calls = DailyRounds.calls(date, seed: seed, market: market, friends: friends,
                                      society: active ? history : nil, season: bookedSeason)
        if let trade { calls = trade.errands(calls) }
        if date.hour == 12, let choice = society.help, choice.day == date.day {
            let displaced: MarketCall = choice.recipient == nil ? .work(.tea) : .visit(.child, .elder)
            calls.removeAll { $0 == displaced }
            calls.append(choice.call)
        }
        for call in calls {
            if date.hour < 12, let closed,
               closed.contains(call.traveller) || call.host.map(closed.contains) == true { continue }
            if let leave, leave.contains(call.traveller) || call.host.map(leave.contains) == true { continue }
            let available = market.possible(call, day: date.day) && trade?.permits(call) != false
            if available { market.reserve(call) }
            let friendly = call.host.map { host in
                guard friends.friendly(call.traveller, host) else { return false }
                guard active else { return true }
                let bond = relationship(host, toward: call.traveller)
                return bond.rivalry <= bond.trust
            } ?? false
            bookings.append(Booking(call: call, waiting: !available, friendly: friendly))
        }
    }

    private mutating func complete(smithPresent: Bool, day: Int, seed: UInt64) {
        let date = VillageDate(ticks: start)
        let settlement = start + NeighbourShift.midpoint
        let picking = bookedSeason?.yield(at: date.hour) ?? 1
        for (i, booking) in bookings.enumerated() {
            let before = SeasonRecord.Stock(market)
            market.settle(booking, picking: picking)
            trade?.note(booking, at: settlement, day: day, before: before, after: market)
            seasons?.count(booking, before: before, after: market)
            if smithPresent || booking.call != .repair {
                history?.settle(booking, at: settlement, slot: i)
            }
            let call = booking.call
            if call == .watchOven && !booking.waiting {
                friends.meet(.child, .baker, day: date.day, helped: .child)
            }
            if let host = call.host, !booking.waiting {
                let helped = call.task == .deliver ? host : nil
                friends.meet(call.traveller, host, day: date.day, helped: helped)
            }
        }
        trade?.transport(at: settlement, day: day, seed: seed, market: &market)
        trade?.produce(at: settlement, day: day)
        if date.hour == 19 {
            let spare = trade?.supper(market.homes.shortfall, at: settlement, day: day) ?? 0
            market.supper(spare: spare)
        }
    }

    mutating func advance(through tick: Int, seed: UInt64, streets: District,
                          leave: [Neighbour]? = nil, smithPresent: Bool = true, familyDay: Int) {
        let target = tick / NeighbourShift.midpoint
        while revision < target {
            revision += 1
            if pending {
                district = streets
                self.leave = leave
                if seasons == nil { seasons = SeasonBook(day: familyDay) }
                else { seasons?.open(day: familyDay) }
                if trade == nil { trade = TradeBook() }
                book(seed)
            } else {
                complete(smithPresent: smithPresent, day: familyDay, seed: seed)
            }
        }
    }

    mutating func workshop(_ event: BreadEvent, at tick: Int, inventory: inout Inventory, witnessed: Bool) {
        if event == .received {
            market.feedForge()
            if witnessed { history?.delivery(at: tick) }
        }
        if event == .packed && inventory.bakery == 0 {
            market.openTray()
            inventory.openBatch()
        }
        inventory.transfer(event)
    }

    func valid(seed: UInt64, inventory: Inventory, tick: Int, familyDay: Int) -> Bool {
        guard seasons?.valid(day: familyDay) != false else { return false }
        let date = VillageDate(ticks: start)
        guard let history, (0...revision / 2 + 1).contains(history.firstHour),
              history.memories.valid(at: tick) else { return false }
        guard validHelp(at: tick) else { return false }
        if let invitation = history.invitation {
            guard invitation.valid, invitation.day <= date.day,
                  invitation.evidence.allSatisfy({ $0 / 16 <= tick }) else { return false }
            if invitation.day == date.day {
                guard date.hour >= 19 || (date.hour == 18 && !pending && invitation.provider == TeaRanker.version) else { return false }
                if date.hour == 18 || (date.hour == 19 && pending) {
                    let witnesses = history.memories.known(to: .tea).filter {
                        invitation.provider == TeaRanker.version || $0.other == Person(invitation.guest)
                    }
                    guard witnesses.map(\.mark) == invitation.evidence else { return false }
                }
                if date.hour == 19 && !bookings.contains(where: { $0.call == .visit(invitation.guest, .tea) }) { return false }
            }
        }
        guard (0...7).contains(district.rawValue), district != .marketHidden,
              (1...100_000_000).contains(openingBatches), bookings.count <= 4,
              friends.valid(day: date.day) else { return false }
        var seen = Set<Neighbour>()
        var reserved = 0
        for booking in bookings {
            guard seen.insert(booking.call.traveller).inserted else { return false }
            if let host = booking.call.host, !seen.insert(host).inserted { return false }
            if pending && !booking.waiting { reserved += booking.call.payment?.price ?? 0 }
        }
        guard market.valid(reserved: reserved) else { return false }
        let opened = openingBatches + market.bakedTrays + market.importedTrays - market.trays
        guard inventory.baked == opened * Inventory.batch else { return false }
        // A pending order can still change the books. Reconstruct the
        // available stock and check the same people would reserve it.
        if pending {
            var copy = self
            for booking in bookings where !booking.waiting {
                copy.market.reserve(booking.call, releasing: true)
            }
            guard copy.market.valid() else { return false }
            copy.reserve(date, seed: seed)
            return copy.bookings == bookings && copy.market == market
        }
        return true
    }
}

extension VillageState {
    func shift(_ person: Neighbour, ahead ticks: Int = 0) -> NeighbourShift? {
        if ticks <= 0 || ticks < NeighbourShift.duration - elapsed % NeighbourShift.duration {
            return neighbourhood.shift(person)
        }
        // A future supper can depend on the smith's intervening pickup.
        // Preview the same events as playback without mutating the owner.
        var next = self
        next.advance(ticks, streets: neighbourhood.district)
        return next.neighbourhood.shift(person)
    }
}
