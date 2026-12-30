/// Both manual previews and continuous desktop motion keep the power and
/// visibility checks. Only the normal idle mode needs Finder and quiet input.
enum DesktopPolicy {
    static let idleDelay = 60.0
    static let previewLength = 30.0

    /// AppKit can deliver the first occlusion notification after orderFront.
    /// Allow that notification to admit a new preview, without a polling timer
    /// or a queued request which might start much later on another Space.
    struct Preview {
        private var openingUntil: Double?
        private var end = 0.0

        mutating func request(at now: Double, opening: Bool) {
            openingUntil = opening ? now + 1 : nil
            end = now + previewLength
        }

        mutating func active(at now: Double, allowed: Bool, visible: Bool) -> Bool {
            guard allowed, now < end else { self = Preview(); return false }
            if let deadline = openingUntil {
                guard now < deadline else { self = Preview(); return false }
                guard visible else { return false }
                openingUntil = nil
                end = now + previewLength
            }
            guard visible else { self = Preview(); return false }
            return true
        }
    }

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
                       recoveryRemaining: Double = 0, animateWhileWorking: Bool = false) -> Decision {
        guard awake else { return .suspended }
        guard visible else { return .covered }
        let trial = preview && recoveryRemaining <= 0
        guard animateWhileWorking || finderActive || trial else { return .working }
        if let limit {
            return .powerLimited(retry: limit == .unknown || (limit == .battery && !observesPower))
        }
        if trial { return .previewing }
        if animateWhileWorking {
            return recoveryRemaining > 0 ? .waiting(recoveryRemaining) : .playing
        }
        let idle = idleSeconds.isFinite ? max(0, idleSeconds) : 0
        let wait = max(idleDelay - idle, recoveryRemaining)
        if wait > 0 { return .waiting(wait) }
        return .playing
    }
}
