import Foundation

/// This object lives in the saver. All file access is off the host thread.
/// Stop invalidates the ticket before any late callback can install a scene.
@MainActor
final class SceneReader {
    private let file: SceneFile
    private let channel: String
    private let receive: (SceneEnvelope?) -> Void
    private var ticket: UUID?
    private var pending = false
    private var prepared: SceneEnvelope?
    var invitation: ((Int) -> Void)?
    var reflection: ((CognitionRecord) -> Void)?
    private var village: UUID?
    private var reflectedThrough = -1
    private(set) var reading: AIReading?
    private var readingPulse: UInt64 = 0
    private lazy var deadline = SceneDeadline { [weak self] in self?.fail() }
    private var requested = District()
    private var lastPulse = 0.0
    private var number: UInt64 = 0
    private var askedAgain = false
    private lazy var signals = SceneSignals(channel: channel, listen: [.ready,.ack,.revoke,.performance]) {
        [weak self] signal in self?.handle(signal)
    }

    init(file: SceneFile, channel: String, receive: @escaping (SceneEnvelope?) -> Void) {
        self.file = file
        self.channel = channel
        self.receive = receive
    }

    func request(_ streets: District) {
        finish()
        let token = UUID()
        ticket = token
        requested = streets
        pending = true
        deadline.arm(ProcessInfo.processInfo.systemUptime)
        signals.send(.request, token, streets)
    }

    private func handle(_ signal: SceneSignal) {
        let kind = signal.kind, token = signal.ticket
        guard ticket == token else { return }
        // A queued reply can arrive after expiry but before the next
        // eligible host callback. It cannot revive an expired generation.
        let now = ProcessInfo.processInfo.systemUptime
        if kind == .performance {
            // Timing cannot grant playback, change a decision or extend a
            // lease. Ignore superseded values from the same presentation.
            guard deadline.accepts(now), signal.number <= number, signal.number > readingPulse else { return }
            readingPulse = signal.number
            reading = signal.reading
            return
        }
        guard kind != .revoke, deadline.accepts(now) else { fail(); return }
        if kind == .ack && signal.number == number && lastPulse > deadline.last {
            // A slow reply must not extend the lease by its transit time.
            deadline.arm(lastPulse)
            if let prepared {
                self.prepared = nil
                village = prepared.state.village
                reflectedThrough = max(prepared.state.elapsed - 1, prepared.state.reflections.last?.tick ?? -1)
                receive(prepared)
            }
            // A projection callback may dismiss the view or replace the ticket.
            if ticket == token, let code = signal.invitation { invitation?(code) }
            if ticket == token, let record = signal.reflection,
               record.village == village, record.tick > reflectedThrough {
                reflectedThrough = record.tick
                reflection?(record)
            }
        } else if kind == .ready && pending {
            pending = false
            Task { [weak self, file] in
                let scene = await Task.detached(priority: .utility) {
                    try? file.read(ticket: token, now: ProcessInfo.processInfo.systemUptime)
                }.value
                guard let self, self.ticket == token else { return }
                let received = ProcessInfo.processInfo.systemUptime
                guard let scene, scene.streets == self.requested,
                      self.deadline.accepts(received),
                      received - scene.issued < SceneEnvelope.lifetime else {
                    self.fail()
                    return
                }
                // The owner rechecks eligibility on the first pulse. A
                // published file alone cannot start a film or its sound.
                self.prepared = scene
                self.pulse(token, at: received)
            }
        }
    }

    /// Called only from eligible host callbacks. Both displays share one pulse.
    func renew() {
        guard let ticket else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if !deadline.accepts(now) { fail(); return }
        guard lastPulse > 0, now - lastPulse >= 0.4 else { return }
        if lastPulse <= deadline.last {
            pulse(ticket, at: now)
        } else if number > 1 && !askedAgain {
            // A single lost reply need not interrupt both films. Ask on
            // an existing host callback, keeping the original send time.
            askedAgain = true
            signals.send(.repeatAck, ticket, number: number)
        }
    }

    private func pulse(_ token: UUID, at now: Double) {
        guard number < UInt64.max else { fail(); return }
        lastPulse = now
        askedAgain = false
        number += 1
        signals.send(.pulse, token, number: number)
    }

    private func fail() {
        release(dismissed: false)
        receive(nil)
    }

    func finish() { release(dismissed: true) }

    /// A lost reply can expire here while the owner's newer deadline
    /// is still live. Only dismissal of an admitted, current presentation
    /// credits the gap between the last pulse and the host stopping.
    private func release(dismissed: Bool) {
        if let ticket {
            let live = dismissed && lastPulse > 0 && prepared == nil &&
                deadline.accepts(ProcessInfo.processInfo.systemUptime)
            signals.send(live ? .finish : .abandon, ticket)
        }
        deadline.cancel()
        ticket = nil
        pending = false
        prepared = nil
        village = nil
        lastPulse = 0
        number = 0
        readingPulse = 0
        reading = nil
    }
}
