/// One decision per desktop. Deliberate previews waive only the two work checks.
enum DesktopPolicy {
    static let idleDelay = 60.0
    static let previewLength = 30.0

    enum Decision: Equatable {
        case suspended, covered, working
        case powerLimited(retry: Bool)
        case waiting(Double)
        case previewing, playing

        var runsMovie: Bool {
            self == .previewing || self == .playing
        }

        // Known restrictions clear via notifications. Only retry when the
        // power reading or its change notification source is unavailable.
        var nextCheck: Double? {
            switch self {
            case .playing, .previewing: return 0.5
            case .waiting(let remaining): return max(0.5, remaining)
            case .powerLimited(let retry): return retry ? 10 : nil
            case .working, .covered, .suspended: return nil
            }
        }
    }

    static func decide(awake: Bool, visible: Bool, finderActive: Bool, preview: Bool,
                       limit: PowerPolicy.Limit?, observesPower: Bool, idleSeconds: Double) -> Decision {
        guard awake else { return .suspended }
        guard visible else { return .covered }
        guard finderActive || preview else { return .working }
        if let limit {
            return .powerLimited(retry: limit == .unknown || (limit == .battery && !observesPower))
        }
        if preview { return .previewing }
        let idle = idleSeconds.isFinite ? max(0, idleSeconds) : 0
        if idle < idleDelay { return .waiting(idleDelay - idle) }
        return .playing
    }
}
