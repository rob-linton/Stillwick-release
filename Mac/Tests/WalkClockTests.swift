import Foundation

private final class CountingDefaults: UserDefaults {
    private(set) var writes = 0

    override func set(_ value: Any?, forKey key: String) {
        writes += 1
        super.set(value, forKey: key)
    }
}

@main
@MainActor
struct WalkClockTests {
    static func main() {
        let walk = WalkClock(duration: 12)
        precondition(walk.pause(at: 5) == 0)
        precondition(walk.start(at: 10) == 0)
        precondition(walk.start(at: 13.25) == 3.25)
        precondition(walk.position(at: 22) == 0)
        precondition(walk.pause(at: 39.5) == 5.5)
        precondition(walk.position(at: 500_000) == 5.5)
        precondition(walk.start(at: 500_000) == 5.5)
        precondition(walk.position(at: 500_006.5) == 0)
        precondition(walk.pause(at: 500_031) == 0.5)
        precondition(WalkClock(duration: 12).start(at: 500_031) == 0)

        let suite = "com.rob-linton.stillwick.WalkClockTests.\(UUID().uuidString)"
        guard let defaults = CountingDefaults(suiteName: suite) else { fatalError("No test defaults") }
        defer { defaults.removePersistentDomain(forName: suite) }
        for duration in [0, -1, Double.nan, .infinity] {
            let invalid = WalkClock(duration: duration, defaults: defaults)
            invalid.start(at: 1)
            precondition(invalid.pause(at: 3) == 0)
        }
        let saved = WalkClock(duration: 12, defaults: defaults)
        saved.start(at: .nan)
        saved.pause(at: 0)
        saved.start(at: 20)
        precondition(saved.position(at: .infinity) == 0)
        precondition(saved.position(at: 19) == 0)
        precondition(saved.position(at: 30) == 10 && defaults.writes == 0)
        precondition(saved.pause(at: 31.5) == 11.5)
        precondition(saved.pause(at: 100) == 11.5 && defaults.writes == 1)

        // A fresh host can have a different time origin. Never catch up offline.
        let resumed = WalkClock(duration: 12, defaults: defaults)
        precondition(resumed.start(at: 0) == 11.5)
        precondition(resumed.pause(at: 1) == 0.5 && defaults.writes == 2)
        precondition(WalkClock(duration: 13, defaults: defaults).start(at: 10) == 0)

        for bad in ["garbage", #"{"duration":12,"offset":-1}"#, #"{"duration":12,"offset":12}"#,
                    #"{"duration":12,"offset":true}"#, String(repeating: " ", count: 128) + #"{"duration":12,"offset":3}"#] {
            defaults.set(Data(bad.utf8), forKey: WalkClock.checkpointKey)
            precondition(WalkClock(duration: 12, defaults: defaults).start(at: 1) == 0)
        }
        print("Walk clock, duplicate callbacks, pause-only checkpoints and recovery passed")
    }
}
