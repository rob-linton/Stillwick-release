import Foundation

/// One asynchronous admission and one validated response whether the owner
/// is choosing a commitment or estimating overnight expectations.
enum LocalDeliberation {
    case appointment(VillageDecision)
    case overnight(OutlookRequest)

    init?(_ state: VillageState, planning: Bool) {
        if planning, let request = OutlookRequest(state) { self = .overnight(request) }
        else if let menu = VillageDecision(state) { self = .appointment(menu) }
        else { return nil }
    }

    func evaluate(snapshot: VillageState?, streets: District, deadline: TimeInterval,
                  judge: @Sendable ([TeaFeatures]) -> Int?,
                  progress: ForecastProgress? = nil) async -> VillageForecast.Result? {
        switch self {
        case .overnight(let request):
            guard let snapshot else { return nil }
            return await request.search(in: snapshot, streets: streets, deadline: deadline, progress: progress)
        case .appointment(let menu):
            let (label, visit) = menu.decide(judge)
            guard let label else { return nil }
            let original = VillageForecast.Result(label: label, visit: visit, futures: 0)
            guard let snapshot else { return original }
            return await VillageForecast.search(menu, in: snapshot, streets: streets, original: original,
                                                deadline: deadline, progress: progress)
        }
    }

    func apply(_ result: VillageForecast.Result, to agent: inout VillageAgent) -> Bool {
        switch self {
        case .appointment(let menu): return menu.apply(to: &agent, label: result.label, visit: result.visit)
        case .overnight(let request): return agent.accept(request, mask: result.label)
        }
    }
}
