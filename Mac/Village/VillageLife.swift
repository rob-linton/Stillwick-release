enum VillagePace: String, CaseIterable, Codable {
    case villageLife = "Village Life"
    case generations = "Generations"
}

/// The economic day still runs every twelve watched minutes. Only the
/// biographical date can skip, and only to the next appointment or season.
struct VillageLife: Codable, Equatable {
    let starting: Int
    var pace = VillagePace.villageLife
    private(set) var lineage: Lineage
    private(set) var recent = [LifeEvent]()
    var appointment: FamilyCall?
    var shown = [Int]()

    init(seed: UInt64, starting: Int) {
        self.starting = starting
        lineage = Lineage(seed: seed)
    }

    var closures: [Neighbour]? {
        let trades = lineage.events.filter { $0.kind == .death || $0.kind == .retirement }.compactMap(\.trade)
        let absent = Neighbour.allCases.filter { trades.contains($0.role) }
        return absent.isEmpty ? nil : absent
    }

    mutating func midnight(in street: inout Neighbourhood) {
        let old = lineage
        lineage.advance(to: pace == .generations ? old.nextMilestone : old.day + 1)
        let changed = LifeTrade.allCases.filter { old.holder($0)?.id != lineage.holder($0)?.id }
        street.changeHolders(changed, closures: closures)
        recent = (recent + lineage.events).suffix(32)
        shown.removeAll(keepingCapacity: true)
    }

    mutating func meet(_ one: LifeTrade, _ two: LifeTrade, help: Bool) {
        guard let a = lineage.holder(one), let b = lineage.holder(two) else { return }
        lineage.meet(a.id, b.id, helped: help ? b.id : nil)
        if one == .child && two == .baker { lineage.lesson(a.id, from: b.id) }
    }

    mutating func meet(_ bookings: [Booking], smithPresent: Bool, story: StoryKind? = nil) {
        for booking in bookings where !booking.waiting {
            let call = booking.call
            if let host = call.host {
                meet(call.traveller.role, host.role, help: call.task == .deliver)
            } else if call == .watchOven {
                meet(.child, .baker, help: false)
            } else if call == .repair && smithPresent {
                meet(.smith, .fisher, help: true)
            }
        }
        guard let appointment, let first = appointment.cast.first else { return }
        // A missed greeting is no new friendly encounter. At a harvest
        // table only the first guest actually received the host's food.
        if story == .rivalry { return }
        for other in appointment.cast.dropFirst() {
            let care = appointment.occasion == .help || story == .comfort ||
                (story == .feast && other == appointment.cast[1])
            lineage.meet(first, other, helped: care ? other : nil)
            if appointment.occasion == .lesson { lineage.lesson(first, from: other) }
        }
    }

    mutating func followThrough(_ goal: Ambition) {
        switch goal.kind {
        case .learn: lineage.lesson(goal.owner, from: goal.partner)
        case .teach: lineage.meet(goal.owner, goal.partner, helped: goal.partner)
        case .care: lineage.meet(goal.owner, goal.partner, helped: goal.partner)
        default: lineage.meet(goal.owner, goal.partner, helped: goal.owner)
        }
    }

    func valid(_ town: Neighbourhood, at date: VillageDate, priorShift: Bool = false) -> Bool {
        guard (1...date.day).contains(starting), lineage.valid,
              (date.day - starting...(date.day - starting) * 90).contains(lineage.day),
              town.closed == closures, town.leave == (priorShift && date.hour == 18 ? nil : leave(at: date.hour, continuing: true)),
              recent.count == min(lineage.lastEvent, 32),
              shown.count <= 16, Set(shown).count == shown.count,
              shown.allSatisfy({ id in lineage.events.contains { $0.id == id } }) else { return false }
        for (i, event) in recent.reversed().enumerated() {
            guard event.id == lineage.lastEvent - i, (0...lineage.day).contains(event.day),
                  (0..<lineage.nextID).contains(event.subject),
                  event.other.map({ (0..<lineage.nextID).contains($0) }) ?? true,
                  event.witnesses.allSatisfy({ (0..<lineage.nextID).contains($0) }) else { return false }
        }
        guard recent.suffix(min(32, lineage.events.count)).elementsEqual(lineage.events.suffix(32)) else { return false }
        guard let call = appointment else { return true }
        if let id = call.milestone {
            guard shown.last == id, let event = lineage.events.first(where: { $0.id == id }),
                  event.kind.rawValue == call.occasion.rawValue else { return false }
            let invited = Set([event.subject] + [event.other].compactMap { $0 } + event.witnesses)
            guard call.cast.allSatisfy(invited.contains) else { return false }
        }
        switch call.occasion {
        case .work: guard call.cast.count == 1 else { return false }
        case .visit: guard (2...4).contains(call.cast.count) else { return false }
        case .lesson, .help, .stroll: guard call.cast.count == 2 else { return false }
        case .wedding:
            guard call.milestone != nil, call.cast.count == 4,
                  lineage.person(call.cast[0])?.partner == call.cast[1] else { return false }
        default: guard call.milestone != nil else { return false }
        }
        return (6...21).contains(date.hour) && town.district.visible.contains(call.street)
            && (1...5).contains(call.cast.count) && Set(call.cast).count == call.cast.count
            && call.cast.allSatisfy { id in lineage.person(id).map { available($0, in: town) } == true }
    }
}

extension Neighbour {
    var role: LifeTrade { LifeTrade(rawValue: rawValue)! }
}
