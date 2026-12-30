/// Two deadlines per village hour. Every booking, reservation, encounter
/// and payment lives in the same atomic snapshot as the bread receipts.
struct Neighbourhood: Codable, Equatable {
    private(set) var revision: Int
    private(set) var district: District
    private let openingBatches: Int
    private(set) var market = Market()
    private(set) var friends = Friendships()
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

    init(seed: UInt64, streets: District, ticks: Int = 0, inventory: Inventory = Inventory()) {
        revision = max(0, ticks) / NeighbourShift.midpoint
        district = streets
        openingBatches = inventory.baked / Inventory.batch
        // A Stage 05 save can open midway through an hour. Never invent a
        // transaction whose completion time is already in the past.
        if pending { book(seed) }
    }

    mutating func initialDistrict(_ streets: District) { district = streets }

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
        }
        reserve(date, seed: seed)
    }

    private mutating func reserve(_ date: VillageDate, seed: UInt64) {
        bookings.removeAll(keepingCapacity: true)
        for call in DailyRounds.calls(date, seed: seed, market: market, friends: friends) {
            let available = market.possible(call, day: date.day)
            if available { market.reserve(call) }
            let friendly = call.host.map { friends.friendly(call.traveller, $0) } ?? false
            bookings.append(Booking(call: call, waiting: !available, friendly: friendly))
        }
    }

    private mutating func complete() {
        let date = VillageDate(ticks: start)
        for booking in bookings {
            market.settle(booking)
            let call = booking.call
            if let host = call.host, !booking.waiting {
                let helped = call.task == .deliver ? host : nil
                friends.meet(call.traveller, host, day: date.day, helped: helped)
            }
        }
        if date.hour == 19 { market.supper() }
    }

    mutating func advance(through tick: Int, seed: UInt64, streets: District) {
        let target = tick / NeighbourShift.midpoint
        while revision < target {
            revision += 1
            if pending {
                district = streets
                book(seed)
            } else {
                complete()
            }
        }
    }

    mutating func workshop(_ event: BreadEvent, inventory: inout Inventory) {
        if event == .received { market.feedForge() }
        if event == .packed && inventory.bakery == 0 {
            market.openTray()
            inventory.openBatch()
        }
        inventory.transfer(event)
    }

    func valid(seed: UInt64, inventory: Inventory) -> Bool {
        let date = VillageDate(ticks: start)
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
