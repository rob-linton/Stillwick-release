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
    private lazy var deadline = SceneDeadline { [weak self] in self?.fail() }
    private var requested = District()
    private var lastPulse = 0.0
    private lazy var signals = SceneSignals(channel: channel, listen: [.ready,.ack,.revoke]) {
        [weak self] kind, token, _ in self?.handle(kind, token)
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

    private func handle(_ kind: SceneSignals.Kind, _ token: UUID) {
        guard ticket == token else { return }
        // A queued reply can arrive after expiry but before the next
        // eligible host callback. It cannot revive an expired generation.
        let now = ProcessInfo.processInfo.systemUptime
        guard kind != .revoke, deadline.accepts(now) else { fail(); return }
        if kind == .ack && lastPulse > deadline.last {
            deadline.arm(now)
            if let prepared {
                self.prepared = nil
                receive(prepared)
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
                self.lastPulse = received
                self.signals.send(.pulse, token)
            }
        }
    }

    /// Called only from eligible host callbacks. Both displays share one pulse.
    func renew() {
        guard let ticket else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if !deadline.accepts(now) { fail(); return }
        if lastPulse > 0 && lastPulse <= deadline.last && now - lastPulse >= 0.4 {
            lastPulse = now
            signals.send(.pulse, ticket)
        }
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
        lastPulse = 0
    }
}
