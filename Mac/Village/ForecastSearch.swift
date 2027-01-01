import Foundation

extension VillageForecast {
    static let budget: TimeInterval = 5.5
    static let minuteAllowance: TimeInterval = 16
    static let maximum = AIReading.maxFutures

    static func search(_ menu: VillageDecision, in state: VillageState, streets: District, original: Result,
                       deadline: TimeInterval, limit: Int = maximum, personal: Bool = true,
                       progress: ForecastProgress? = nil, resources: StrategicPlanning? = nil) async -> Result? {
        guard let plan = VillageForecast(menu, in: state, streets: streets, original: original, limit: limit,
                                         personal: personal) else { return original }
        return await plan.deliberate(resources, until: deadline, progress: progress)
    }
}
