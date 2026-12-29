import Foundation

/// Presentation progress for one host. Only the position within this walk
/// survives a pause. The host supplies monotonic time while the walk is visible.
@MainActor
final class WalkClock {
    private struct Checkpoint: Codable {
        let duration: TimeInterval
        let offset: TimeInterval
    }

    static let checkpointKey = "com.rob-linton.stillwick.presentation.apprentice.walk.v1"
    private let duration: TimeInterval
    private let defaults: UserDefaults?
    private var offset: TimeInterval = 0
    private var startedAt: TimeInterval?

    init(duration: TimeInterval, defaults: UserDefaults? = nil) {
        self.duration = duration.isFinite && duration > 0 ? duration : 0
        self.defaults = defaults
        guard let data = defaults?.data(forKey: Self.checkpointKey), data.count <= 128,
              let saved = try? JSONDecoder().decode(Checkpoint.self, from: data),
              saved.duration == self.duration, saved.offset >= 0, saved.offset < self.duration
        else { return }
        offset = saved.offset
    }

    @discardableResult
    func start(at now: TimeInterval) -> TimeInterval {
        if startedAt == nil, duration > 0, now.isFinite, now >= 0 {
            startedAt = now
        }
        return position(at: now)
    }

    func position(at now: TimeInterval) -> TimeInterval {
        guard let startedAt, now.isFinite, now >= startedAt else { return offset }
        let elapsed = (now - startedAt).truncatingRemainder(dividingBy: duration)
        let remaining = duration - offset
        if elapsed >= remaining { return elapsed - remaining }
        let next = offset + elapsed
        return next < duration ? next : 0
    }

    @discardableResult
    func pause(at now: TimeInterval) -> TimeInterval {
        guard startedAt != nil else { return offset }
        offset = position(at: now)
        startedAt = nil
        if let defaults,
           let data = try? JSONEncoder().encode(Checkpoint(duration: duration, offset: offset)) {
            defaults.set(data, forKey: Self.checkpointKey)
        }
        return offset
    }
}
