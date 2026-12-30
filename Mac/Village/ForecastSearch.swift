import Foundation

extension VillageForecast {
    static let budget: TimeInterval = 5.5
    static let minuteAllowance: TimeInterval = 16
    static let maximum = AIReading.maxFutures

    static func search(_ menu: VillageDecision, in state: VillageState, streets: District, original: Result,
                       deadline: TimeInterval, limit: Int = maximum, personal: Bool = true,
                       progress: ForecastProgress? = nil) async -> Result? {
        guard let plan = VillageForecast(menu, in: state, streets: streets, original: original, limit: limit,
                                         personal: personal) else { return original }
        let clock = ProcessInfo.processInfo
        let passes = await ForecastBatch.collect(count: plan.rounds, deadline: deadline,
                                                 progress: progress, pathsPerRound: plan.choices.count) { index in
            plan.round(index) { clock.systemUptime < deadline }
        }
        return plan.resolve(passes)
    }
}
