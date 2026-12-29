/// One decision per desktop. Deliberate previews waive only the two work checks.
enum DesktopPolicy {
    static let idleDelay = 60.0
    static let previewLength = 30.0

    /// Start the healthy interval on the first good reading, not the last
    /// warning. A less severe limit cannot shorten a pressure recovery.
    struct Recovery {
        private var duration = 0.0
        private var since: Double?

        mutating func observe(_ limit: PowerPolicy.Limit?, at now: Double) -> Double {
            if let since, now - since >= duration {
                duration = 0
                self.since = nil
            }
            if let limit {
                let pressure = limit == .memory || limit == .thermal
                duration = max(duration, pressure ? 60 : 30)
                since = nil
                return 0
            }
            guard duration > 0 else { return 0 }
            let start = min(since ?? now, now)
            since = start
            return duration - (now - start)
        }
    }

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
                       limit: PowerPolicy.Limit?, observesPower: Bool, idleSeconds: Double,
                       recoveryRemaining: Double = 0) -> Decision {
        guard awake else { return .suspended }
        guard visible else { return .covered }
        let trial = preview && recoveryRemaining <= 0
        guard finderActive || trial else { return .working }
        if let limit {
            return .powerLimited(retry: limit == .unknown || (limit == .battery && !observesPower))
        }
        if trial { return .previewing }
        let idle = idleSeconds.isFinite ? max(0, idleSeconds) : 0
        let wait = max(idleDelay - idle, recoveryRemaining)
        if wait > 0 { return .waiting(wait) }
        return .playing
    }
}
