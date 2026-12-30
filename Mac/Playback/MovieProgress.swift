/// Only called from the village's existing presentation deadline. Timeouts
/// count admitted ticks, so a pause or a night away cannot trigger a repair.
struct MovieProgress {
    enum Action: Equatable { case continuePlaying, rebuild, stop }
    private static let second = VillageClock.rate
    private var checked = 0
    private var advanced = 0
    private var position: Double?
    private var retried = false

    mutating func begin(at tick: Int) {
        checked = tick
        advanced = tick
        position = nil
    }

    func due(at tick: Int) -> Bool { tick - checked >= Self.second }

    mutating func observe(at tick: Int, seconds: Double?, failed: Bool) -> Action {
        checked = tick
        if !failed {
            if let seconds, seconds.isFinite, seconds >= 0 {
                // Wrapping to the start of a movie is also progress.
                if abs((position ?? 0) - seconds) > 0.001 { advanced = tick }
                position = seconds
            }
            guard tick - advanced >= 3 * Self.second else { return .continuePlaying }
        }
        guard !retried else { return .stop }
        retried = true
        begin(at: tick)
        return .rebuild
    }
}
