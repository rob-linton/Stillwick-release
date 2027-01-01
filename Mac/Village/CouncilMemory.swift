/// One entry per watched date. Family-calendar jumps cannot fill the
/// public record with invented votes, missed suppers or days of closure.
struct CouncilDay: Codable, Equatable {
    let day: Int
    var samples = 0, closedHalfHours = 0, completions = 0, failures = 0, orders = 0
    var shortages = 0, households = 0, wealthGap = 0, trust = 50, approvals = 0
    var shopped = false
    var season: VillageSeason?
    var ordersByStreet = [0, 0, 0]
    var payers = [Int](), participants = [Int]()
    var contributors: Int { payers.count }
    var speakers: Int { participants.count }
    var refunds = 0, repairs = 0, repeatPayers = 0
    var libraryHours = 0, festivalHours = 0
}

extension VillageCouncil {
    /// Sample before this boundary's bookings. A transfer made at 07:00
    /// appears once at 07:30. Project orders and work are all in daylight.
    mutating func sample(_ tick: Int, _ state: VillageState) {
        let date = VillageDate(ticks: tick)
        if date.day != today.day {
            if today.day > 0 {
                if history.count == 12 { history.removeFirst() }
                history.append(today)
            }
            today = CouncilDay(day: date.day)
        }
        if mode.usesAmendments { today.season = state.season }
        today.samples += 1
        let sites = state.places.sites
        for site in sites where site.built {
            if site.wear == 3 { today.closedHalfHours += 1 }
            else if site.kind == .library { today.libraryHours += 1 }
            else if site.kind == .festival { today.festivalHours += 1 }
        }
        let homes = state.homes.accounts
        if date.hour == 6 && date.minute == 30 {
            today.shopped = true
            today.shortages = homes.filter { $0.need > 0 }.count
        }
        if today.samples == 1 || date.minute == 30 {
            today.households = homes.count
            let balances = homes.map(\.coins)
            today.wealthGap = (balances.max() ?? 0) - (balances.min() ?? 0)
            let ties = state.social.relationships
            today.trust = ties.isEmpty ? 50 : ties.reduce(0) { $0 + $1.trust } / ties.count
        }
        let lower = tick - NeighbourShift.midpoint
        for item in state.collective.projects {
            if let paid = item.authorised, paid >= lower && paid < tick {
                today.orders += 1
                today.ordersByStreet[Visit.allCases.firstIndex(of: item.street)!] += 1
                for payer in item.pledgedHomes.values.sorted() {
                    if history.suffix(3).contains(where: { $0.payers.contains(payer) }) { today.repeatPayers += 1 }
                    if !today.payers.contains(payer) { today.payers.append(payer) }
                }
                if item.reimbursed == true { today.refunds += 1 }
            }
            guard item.updated >= lower && item.updated < tick else { continue }
            if item.status == .completed {
                today.completions += 1
                if item.repair { today.repairs += 1 }
            } else if item.status == .failed { today.failures += 1 }
        }
    }

    func recent(_ field: KeyPath<CouncilDay, Int>) -> Int {
        history.suffix(3).reduce(0) { $0 + $1[keyPath: field] }
    }

    /// One shared baseline, known before a vote. A later review uses
    /// two or three complete watched dates. No counterfactual is claimed here.
    func goal(_ rule: CouncilPolicy, days: Int = 3) -> Int {
        let count = max(1, history.suffix(3).count)
        switch rule {
        case .maintenance: return max(1, recent(\.repairs) * days / count)
        case .emergency: return max(0, recent(\.closedHalfHours) * days / count - 1)
        case .rotation: return 2
        case .fairness: return 0
        case .reserve: return 1
        case .thrift, .winter: return max(0, recent(\.shortages) * days / count - 1)
        case .teaching: return min(48 * days, recent(\.libraryHours) * days / count + 24)
        case .festival: return min(48 * days, recent(\.festivalHours) * days / count + 24)
        }
    }
}

extension CouncilPolicy {
    private var limit: Bool {
        self == .emergency || self == .fairness || self == .thrift || self == .winter
    }

    private var unit: String {
        switch self {
        case .maintenance: return "completed repairs"
        case .emergency: return "closed site half-hours"
        case .rotation: return "streets receiving orders"
        case .fairness: return "repeat contributions within three dates"
        case .reserve: return "emergency reimbursements"
        case .thrift, .winter: return "household shortfalls after shopping"
        case .teaching: return "half-hours with the library open"
        case .festival: return "half-hours with the festival site open"
        }
    }

    func forecast(_ target: Int, days: Int = 3) -> String {
        "In \(days == 2 ? "two" : "three") full days, \(limit ? "at most" : "at least") \(target) \(unit)."
    }

    func assess(_ days: [CouncilDay], target: Int) -> (Bool, String) {
        let value: Int
        func total(_ field: KeyPath<CouncilDay, Int>) -> Int { days.reduce(0) { $0 + $1[keyPath: field] } }
        switch self {
        case .maintenance: value = total(\.repairs)
        case .emergency: value = total(\.closedHalfHours)
        case .rotation: value = (0..<3).filter { i in days.contains { $0.ordersByStreet[i] > 0 } }.count
        case .fairness: value = total(\.repeatPayers)
        case .reserve: value = total(\.refunds)
        case .thrift, .winter: value = total(\.shortages)
        case .teaching: value = total(\.libraryHours)
        case .festival: value = total(\.festivalHours)
        }
        let achieved = limit ? value <= target : value >= target
        let passed = achieved && (self != .fairness || total(\.orders) > 0)
        let count = "\(unit.prefix(1).uppercased() + unit.dropFirst()) recorded over \(days.count) days, \(value)."
        return (passed, count + " Orders placed, \(total(\.orders)).")
    }
}
