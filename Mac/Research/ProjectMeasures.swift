/// Outcomes comparable across the old funding policy and resident proposals.
/// Count a site once and a closure for every half-hour it stays closed.
/// Read the event delta before the bounded ledger can discard it.
struct ProjectMeasures: Codable, Equatable {
    var sites = 0, repairs = 0, closedHalfHours = 0
    var proposals = 0, orders = 0, completions = 0, failures = 0, inspections = 0
    var objections = 0, withdrawals = 0, laterRequests = 0, laterAgreements = 0
    var authorisationsWithoutInspection = 0

    mutating func observe(_ state: VillageState) {
        let tick = state.elapsed
        let since = tick - NeighbourShift.midpoint
        let sitesNow = state.places.sites
        sites = sitesNow.filter(\.built).count
        repairs = sitesNow.reduce(0) { $0 + $1.repairs }
        closedHalfHours += sitesNow.filter { $0.built && $0.wear == 3 }.count
        for site in state.collective.projects {
            if site.opened > since { proposals += 1 }
            if let authorised = site.authorised, authorised > since {
                orders += 1
                if (site.inspected ?? authorised) >= authorised { authorisationsWithoutInspection += 1 }
            }
            if let inspected = site.inspected, inspected > since { inspections += 1 }
            if site.updated > since {
                if site.status == .completed { completions += 1 }
                if site.status == .failed { failures += 1 }
            }
        }
        for event in state.collective.events.reversed() {
            if event.tick <= since { break }
            switch event.choice {
            case .object: objections += 1
            case .withdraw: withdrawals += 1
            case .postpone: laterRequests += 1
            case .agree: laterAgreements += 1
            default: break
            }
        }
    }
}
