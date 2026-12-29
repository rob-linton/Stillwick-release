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
    private var requested = District()
    private var confirmed = 0.0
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
        confirmed = ProcessInfo.processInfo.systemUptime
        signals.send(.request, token, streets)
    }

    private func handle(_ kind: SceneSignals.Kind, _ token: UUID) {
        guard ticket == token else { return }
        // A queued reply can arrive after expiry but before the next
        // eligible host callback. It cannot revive an expired generation.
        let now = ProcessInfo.processInfo.systemUptime
        guard kind != .revoke, now - confirmed < SceneEnvelope.lifetime else { fail(); return }
        if kind == .ack && lastPulse > 0 {
            confirmed = now
        } else if kind == .ready && pending {
            pending = false
            Task { [weak self, file] in
                let scene = await Task.detached(priority: .utility) {
                    try? file.read(ticket: token, now: ProcessInfo.processInfo.systemUptime)
                }.value
                guard let self, self.ticket == token else { return }
                let received = ProcessInfo.processInfo.systemUptime
                guard let scene, scene.streets == self.requested,
                      received - self.confirmed < SceneEnvelope.lifetime,
                      received - scene.issued < SceneEnvelope.lifetime else {
                    self.fail()
                    return
                }
                self.lastPulse = received
                self.signals.send(.pulse, token)
                self.receive(scene)
            }
        }
    }

    /// Called only from eligible host callbacks. Both displays share one pulse.
    func renew() {
        guard let ticket else { return }
        let now = ProcessInfo.processInfo.systemUptime
        if now - confirmed >= SceneEnvelope.lifetime { fail(); return }
        if lastPulse > 0 && now - lastPulse >= 0.4 {
            lastPulse = now
            signals.send(.pulse, ticket)
        }
    }

    private func fail() { finish(); receive(nil) }

    func finish() {
        if let ticket { signals.send(.finish, ticket) }
        ticket = nil
        pending = false
        lastPulse = 0
    }
}
