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

    init(saver: String, omit: UInt64?) {
        let toOwner = SceneSignals(channel: app, listen: []) { _ in }
        let toSaver = SceneSignals(channel: saver, listen: []) { _ in }
        forward = SceneSignals(channel: saver, listen: [.request, .pulse, .finish, .abandon]) { [weak self] signal in
            if signal.kind != .request && signal.kind != .pulse { self?.endings.append(signal.kind) }
            toOwner.send(signal.kind, signal.ticket, signal.streets, number: signal.number)
        }
        back = SceneSignals(channel: app, listen: [.ready, .ack, .revoke]) { [weak self] signal in
            guard let self else { return }
            if signal.kind == .ack {
                self.acknowledgements += 1
                self.confirmedAt = ProcessInfo.processInfo.systemUptime
                if signal.number == omit && self.withheld == nil {
                    self.withheld = signal
                    return
                }
            }
            toSaver.send(signal.kind, signal.ticket, signal.streets, number: signal.number)
        }
    }
}
