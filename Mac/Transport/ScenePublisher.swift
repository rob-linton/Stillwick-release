import Foundation

/// A saver can ask for a read-only projection. A request without a
/// successful read and a live, independently verified host earns zero time.
@MainActor
final class ScenePublisher {
    private let file: SceneFile
    // A late write from a superseded display set must never replace the
    // scene for a newly joined screen. Submit directly in admission order.
    private let writes = DispatchQueue(label: "Stillwick.SceneFile", qos: .utility)
    private let channel: String
    private let eligible: (District) -> Bool
    private let take: (UUID, District, Double) -> SceneEnvelope?
    private let advance: (SceneEnvelope, Double, Bool) -> Void
    private var lease: SceneEnvelope?
    static let reservationChanged = Notification.Name("StillwickSceneReservationChanged")
    private var published = false
    private var confirmed = false
    private var last = 0.0
    private var expiry: Timer?
    private lazy var signals = SceneSignals(channel: channel, listen: [.request,.pulse,.finish]) {
        [weak self] kind, ticket, streets in self?.handle(kind, ticket, streets)
    }

    init(file: SceneFile, channel: String, eligible: @escaping (District) -> Bool,
         take: @escaping (UUID, District, Double) -> SceneEnvelope?,
         advance: @escaping (SceneEnvelope, Double, Bool) -> Void) {
        self.file = file
        self.channel = channel
        self.eligible = eligible
        self.take = take
        self.advance = advance
        _ = signals
    }

    var busy: Bool { lease != nil }

    private func handle(_ kind: SceneSignals.Kind, _ ticket: UUID, _ streets: District) {
        let now = ProcessInfo.processInfo.systemUptime
        if kind == .request {
            guard ticket != lease?.ticket, eligible(streets) else { return }
            revoke()
            guard let scene = take(ticket, streets, now) else { return }
            lease = scene
            NotificationCenter.default.post(name: Self.reservationChanged, object: self)
            arm(now)
            writes.async { [weak self, file] in
                let ok = (try? file.publish(scene)) != nil
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.lease?.ticket == ticket else { return }
                    guard ok else { self.revoke(); return }
                    self.published = true
                    self.signals.send(.ready, ticket)
                }
            }
            return
        }
        guard let scene = lease, ticket == scene.ticket else { return }
        if kind == .finish { revoke(at: now); return }
        guard published else { return }
        guard kind == .pulse, now-last < SceneEnvelope.lifetime, eligible(scene.streets) else { revoke(); return }
        confirmed = true
        arm(now)
        advance(scene, now, false)
        if lease != nil { signals.send(.ack, ticket) }
    }

    private func arm(_ now: Double) {
        last = now
        if let expiry { expiry.fireDate = Date(timeIntervalSinceNow: SceneEnvelope.lifetime); return }
        let timer = Timer(timeInterval: SceneEnvelope.lifetime, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.revoke() }
        }
        expiry = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    func revoke(at stop: Double? = nil) {
        expiry?.invalidate()
        expiry = nil
        guard let scene = lease else { return }
        lease = nil
        published = false
        signals.send(.revoke, scene.ticket)
        // A missing stop pays only for the last confirmed visible interval.
        if confirmed {
            // A late finish can arrive ahead of an overdue expiry timer.
            let end = stop ?? last
            let current = end >= last && end < last + SceneEnvelope.lifetime
            advance(scene, current ? end : last, true)
        }
        confirmed = false
        NotificationCenter.default.post(name: Self.reservationChanged, object: self)
    }
}
