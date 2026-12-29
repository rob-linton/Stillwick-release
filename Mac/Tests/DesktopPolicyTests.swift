@main
struct DesktopPolicyTests {
    static func main() {
        func decide(awake: Bool = true, visible: Bool = true, finder: Bool = true,
                    preview: Bool = false, limit: PowerPolicy.Limit? = nil,
                    observesPower: Bool = true, idle: Double = 60) -> DesktopPolicy.Decision {
            DesktopPolicy.decide(awake: awake, visible: visible, finderActive: finder,
                                 preview: preview, limit: limit, observesPower: observesPower, idleSeconds: idle)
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
        print("Desktop idle, preview, visibility and power checks passed")
    }
}
