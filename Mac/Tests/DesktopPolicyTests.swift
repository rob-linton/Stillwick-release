@main
struct DesktopPolicyTests {
    static func main() {
        func decide(awake: Bool = true, visible: Bool = true, finder: Bool = true,
                    preview: Bool = false, limit: PowerPolicy.Limit? = nil,
                    observesPower: Bool = true, idle: Double = 60,
                    recovery: Double = 0, continuous: Bool = false) -> DesktopPolicy.Decision {
            DesktopPolicy.decide(awake: awake, visible: visible, finderActive: finder,
                                 preview: preview, limit: limit, observesPower: observesPower, idleSeconds: idle,
                                 recoveryRemaining: recovery, animateWhileWorking: continuous)
        }

        precondition(decide(idle: 0) == .waiting(60))
        precondition(decide(idle: 59.75).nextCheck == 0.5)
        precondition(decide(idle: .nan) == .waiting(60))
        precondition(decide(idle: .infinity) == .waiting(60))
        precondition(decide() == .playing)
        precondition(decide().nextCheck == 0.5)
        precondition(decide(finder: false, idle: 3600) == .working)
        precondition(decide(finder: false).nextCheck == nil)
        precondition(decide(finder: false, preview: true, idle: 0) == .previewing)
        precondition(decide(finder: false, idle: 0, continuous: true) == .playing)
        precondition(decide(idle: 0, continuous: true) == .playing)
        precondition(decide(awake: false, continuous: true) == .suspended)
        precondition(decide(visible: false, continuous: true) == .covered)
        precondition(decide(finder: false, idle: 0, recovery: 2, continuous: true) == .waiting(2))
        for limit in PowerPolicy.Limit.allCases {
            precondition(!decide(finder: false, limit: limit, idle: 0, continuous: true).runsMovie)
        }
        var unplugged = DesktopPolicy.Recovery()
        _ = unplugged.observe(.battery, at: 5)
        precondition(decide(finder: false, idle: 0, recovery: unplugged.observe(nil, at: 8),
                            continuous: true) == .waiting(30))
        precondition(decide(finder: false, idle: 0, recovery: unplugged.observe(nil, at: 38),
                            continuous: true) == .playing)

        var opening = DesktopPolicy.Preview()
        opening.request(at: 2, opening: true)
        precondition(!opening.active(at: 2, allowed: true, visible: false))
        precondition(opening.active(at: 2.25, allowed: true, visible: true))
        precondition(opening.active(at: 32, allowed: true, visible: true))
        precondition(!opening.active(at: 32.25, allowed: true, visible: true))
        opening.request(at: 34, opening: true)
        precondition(!opening.active(at: 36, allowed: true, visible: true))
        opening.request(at: 37, opening: true)
        precondition(!opening.active(at: 37, allowed: false, visible: false))
        precondition(!opening.active(at: 37.1, allowed: true, visible: true))
        for trial in [true, false] {
            precondition(decide(awake: false, preview: trial).nextCheck == nil)
            precondition(decide(awake: false, preview: trial) == .suspended)
            precondition(decide(visible: false, preview: trial) == .covered)
            precondition(decide(visible: false, preview: trial).nextCheck == nil)
            for limit in PowerPolicy.Limit.allCases {
                let blocked = decide(preview: trial, limit: limit)
                precondition(!blocked.runsMovie)
                precondition(blocked.nextCheck == (limit == .unknown ? 10 : nil))
            }
            precondition(decide(preview: trial, limit: .battery, observesPower: false).nextCheck == 10)
            precondition(decide(awake: false, preview: trial, limit: .unknown).nextCheck == nil)
            precondition(decide(visible: false, preview: trial, limit: .unknown).nextCheck == nil)
        }
        // The first healthy observation incurs no penalty on a fresh launch.
        var window = DesktopPolicy.Recovery()
        let fresh = window.observe(nil, at: 0)
        precondition(decide(finder: false, preview: true, idle: 0, recovery: fresh) == .previewing)

        // PLANS/03, long read then pressure. Last input was at 900. The
        // warning at 955 clears at 970, so motion can resume only at 1030.
        _ = window.observe(.memory, at: 955)
        precondition(decide(idle: 70, recovery: window.observe(nil, at: 970)) == .waiting(60))
        precondition(decide(idle: 125, recovery: window.observe(nil, at: 1025)) == .waiting(5))
        let left = window.observe(nil, at: 1029)
        precondition(decide(preview: true, idle: 0, recovery: left) == .waiting(60))
        precondition(decide(preview: true, recovery: left) == .waiting(1))
        precondition(decide(finder: false, preview: true, recovery: left).nextCheck == nil)
        precondition(decide(visible: false, recovery: left).nextCheck == nil)
        precondition(decide(awake: false, recovery: left).nextCheck == nil)
        precondition(decide(recovery: window.observe(nil, at: 1030)) == .playing)

        for limit in PowerPolicy.Limit.allCases {
            var recovery = DesktopPolicy.Recovery()
            _ = recovery.observe(limit, at: 5)
            let delay = limit == .memory || limit == .thermal ? 60.0 : 30.0
            precondition(recovery.observe(nil, at: 100) == delay)
            precondition(recovery.observe(nil, at: 101) == delay - 1)
            precondition(recovery.observe(nil, at: 100 + delay) == 0)
        }
        // A second veto interrupts the healthy interval. Recovery starts
        // only after every limit clears and retains the stricter wait.
        _ = window.observe(.thermal, at: 1100)
        precondition(window.observe(nil, at: 1110) == 60)
        _ = window.observe(.battery, at: 1150)
        _ = window.observe(.lowPower, at: 1151)
        precondition(window.observe(nil, at: 1155) == 60)
        precondition(window.observe(nil, at: 1215) == 0)
        print("Desktop idle, continuous playback, first preview, visibility and healthy recovery checks passed")
    }
}
