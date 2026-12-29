/// One decision per desktop. Deliberate previews waive only the two work checks.
enum DesktopPolicy {
    static let idleDelay = 60.0
    static let previewLength = 30.0

    enum Decision: Equatable {
        case suspended, covered, working, powerLimited
        case waiting(Double)
        case previewing, playing

        var runsMovie: Bool {
            self == .previewing || self == .playing
        }

        // During playback check for input. Otherwise wait for notifications or
        // a single deadline. AC reconnection may occur without a mode change.
        var nextCheck: Double? {
            switch self {
            case .playing, .previewing: return 0.5
            case .waiting(let remaining): return max(0.5, remaining)
            case .powerLimited: return 10
            case .working, .covered, .suspended: return nil
            }
        }
    }

    static func decide(awake: Bool, visible: Bool, finderActive: Bool, preview: Bool,
                       powerOK: Bool, idleSeconds: Double) -> Decision {
        guard awake else { return .suspended }
        guard visible else { return .covered }
        guard finderActive || preview else { return .working }
        guard powerOK else { return .powerLimited }
        if preview { return .previewing }
        let idle = idleSeconds.isFinite ? max(0, idleSeconds) : 0
        if idle < idleDelay { return .waiting(idleDelay - idle) }
        return .playing
    }
}
