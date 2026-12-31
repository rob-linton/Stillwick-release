import Foundation

/// A saver can ask for a read-only projection. A request without a
/// successful read and a live, independently verified host earns zero time.
@MainActor
final class ScenePublisher {
    private let file: SceneFile
    // A late write from a superseded display set must never replace the
    // scene for a newly joined screen. Submit directly in admission order.
    private let writes: DispatchQueue
    private let channel: String
    private let eligible: (District) -> Bool
    private let take: (UUID, District, Double) -> SceneEnvelope?
    private let advance: (SceneEnvelope, Double, Bool) -> Void
    private var lease: SceneEnvelope?
    private var retired = [UUID]()
    static let reservationChanged = Notification.Name("StillwickSceneReservationChanged")
    private var closed = false
    private var published = false
    private var confirmed: UInt64 = 0
    var invitation: (() -> Int?)?
    var reflection: (() -> CognitionRecord?)?
    var reading: (() -> AIReading?)?
    private var lastReading: AIReading?
    private var label: Int?
    private var reflectedThrough = -1
    private var confirmation: SceneReflection?
    private var repeated = false
    private lazy var deadline = SceneDeadline { [weak self] in self?.revoke() }
    private lazy var signals = SceneSignals(channel: channel, listen: [.request, .pulse, .repeatAck, .finish, .abandon]) {
        [weak self] signal in self?.handle(signal)
    }

    init(file: SceneFile, channel: String, writeTarget: DispatchQueue? = nil,
         eligible: @escaping (District) -> Bool,
         take: @escaping (UUID, District, Double) -> SceneEnvelope?,
         advance: @escaping (SceneEnvelope, Double, Bool) -> Void) {
        self.file = file
        writes = DispatchQueue(label: "Stillwick.SceneFile", qos: .utility, target: writeTarget)
        self.channel = channel
        self.eligible = eligible
        self.take = take
        self.advance = advance
        _ = signals
    }

    var busy: Bool { lease != nil }

    // A new display set always requests a fresh UUID. Remember only recent
    // completions, including a cancellation that beat its request here.
    private func retire(_ ticket: UUID) {
        guard !retired.contains(ticket) else { return }
        if retired.count == 32 { retired.removeFirst() }
        retired.append(ticket)
    }

    private func handle(_ signal: SceneSignal) {
        guard !closed else { return }
        let kind = signal.kind, ticket = signal.ticket, streets = signal.streets
        let now = ProcessInfo.processInfo.systemUptime
        if kind == .request {
            guard ticket != lease?.ticket, !retired.contains(ticket) else { return }
            guard eligible(streets) else { retire(ticket); return }
            revoke()
            // Both revocation and desktop suspension can notify observers.
            guard !closed else { return }
            guard let scene = take(ticket, streets, now), !closed else { retire(ticket); return }
            lease = scene
            reflectedThrough = scene.state.reflections.last?.tick ?? -1
            deadline.arm(now)
            writes.async { [weak self, file] in
                let ok = (try? file.publish(scene)) != nil
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.lease?.ticket == ticket else { return }
                    guard ok, self.deadline.accepts(ProcessInfo.processInfo.systemUptime) else {
                        self.revoke()
                        return
                    }
                    self.published = true
                    self.signals.send(.ready, ticket)
                }
            }
            // A synchronous observer can close the owner. Enqueue first.
            NotificationCenter.default.post(name: Self.reservationChanged, object: self)
            return
        }
        if kind == .finish || kind == .abandon {
            if ticket == lease?.ticket { revoke(at: kind == .finish ? now : nil) }
            else { retire(ticket) }
            return
        }
        guard published, let scene = lease, ticket == scene.ticket else { return }
        // Repeat only a reply we already sent for this exact renewal.
        // Neither the deadline nor the village clock moves on a repeat.
        if kind == .repeatAck {
            guard signal.number == confirmed, !repeated else { return }
            guard deadline.accepts(now), eligible(scene.streets) else { revoke(); return }
            repeated = true
            signals.send(.ack, ticket, number: confirmed, invitation: label, reflection: confirmation)
            return
        }
        guard kind == .pulse, signal.number - 1 == confirmed else { return }
        guard deadline.accepts(now), eligible(scene.streets) else { revoke(); return }
        confirmed = signal.number
        repeated = false
        deadline.arm(now)
        advance(scene, now, false)
        if lease?.ticket == ticket {
            label = invitation?()
            // The reader must get this confirmation before it can send
            // another pulse. Cache the accepted record for that repeat only.
            confirmation = nil
            if let record = reflection?(), record.tick > reflectedThrough, record.tick >= scene.state.elapsed {
                guard record.village == scene.state.village, let packet = SceneReflection(record) else {
                    revoke()
                    return
                }
                confirmation = packet
                reflectedThrough = record.tick
            }
            signals.send(.ack, ticket, number: confirmed, invitation: label, reflection: confirmation)
            // An optional hint, independent of the acknowledgement. Older
            // savers ignore it. Never wake the host just to obtain a value.
            if let current = reading?(), current != lastReading {
                lastReading = current
                signals.send(.performance, ticket, number: confirmed, reading: current)
            }
        }
    }

    /// Only at shutdown, while the companion still holds the writer lock.
    /// File work never waits for main. A replacement must not be overtaken
    /// by our last atomic rename after it acquires the lock.
    func close() {
        guard !closed else { return }
        closed = true
        revoke()
        writes.sync {}
    }

    func revoke(at stop: Double? = nil) {
        guard let scene = lease else { return }
        // An absent or overdue finish pays only to the last confirmed pulse.
        let end = stop.flatMap { deadline.accepts($0) ? $0 : nil } ?? deadline.last
        deadline.cancel()
        retire(scene.ticket)
        lease = nil
        published = false
        signals.send(.revoke, scene.ticket)
        let active = confirmed > 0
        confirmed = 0
        label = nil
        confirmation = nil
        lastReading = nil
        if active { advance(scene, end, true) }
        NotificationCenter.default.post(name: Self.reservationChanged, object: self)
    }
}
