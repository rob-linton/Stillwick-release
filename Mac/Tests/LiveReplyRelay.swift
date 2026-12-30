import Foundation

/// Pass real notifications between two private channels. Withhold one
/// reply after the writer has accepted the corresponding numbered pulse.
@MainActor
final class ReplyRelay {
    let app = "Stillwick.Test." + UUID().uuidString
    private var forward: SceneSignals?
    private var back: SceneSignals?
    private(set) var endings = [SceneSignal.Kind]()
    private(set) var acknowledgements = 0
    private(set) var confirmedAt = 0.0
    private(set) var withheld: SceneSignal?
    private(set) var repeatRequests = [SceneSignal]()
    private(set) var repeats = 0

    init(saver: String, omit: UInt64?, omitRepeat: Bool = false) {
        let toOwner = SceneSignals(channel: app, listen: []) { _ in }
        let toSaver = SceneSignals(channel: saver, listen: []) { _ in }
        let kinds: [SceneSignal.Kind] = [.request, .pulse, .repeatAck, .finish, .abandon]
        forward = SceneSignals(channel: saver, listen: kinds) { [weak self] signal in
            if signal.kind == .repeatAck { self?.repeatRequests.append(signal) }
            if signal.kind == .finish || signal.kind == .abandon { self?.endings.append(signal.kind) }
            toOwner.send(signal.kind, signal.ticket, signal.streets, number: signal.number)
        }
        back = SceneSignals(channel: app, listen: [.ready, .ack, .revoke]) { [weak self] signal in
            guard let self else { return }
            if signal.kind == .ack {
                if signal == self.withheld {
                    self.repeats += 1
                    if omitRepeat { return }
                } else {
                    self.acknowledgements += 1
                    self.confirmedAt = ProcessInfo.processInfo.systemUptime
                    if signal.number == omit && self.withheld == nil {
                        self.withheld = signal
                        return
                    }
                }
            }
            toSaver.send(signal.kind, signal.ticket, signal.streets, number: signal.number)
        }
    }
}
