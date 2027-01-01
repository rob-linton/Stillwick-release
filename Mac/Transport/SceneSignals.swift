import Foundation

/// Messages are hints. Keep the version in the name so a peer that
/// cannot echo a pulse number never acquires a partial reservation.
@MainActor
final class SceneSignals: NSObject {
    private let prefix: String
    private let receive: (SceneSignal) -> Void

    init(channel: String, listen: [SceneSignal.Kind], receive: @escaping (SceneSignal) -> Void) {
        prefix = channel + ".v3."
        self.receive = receive
        super.init()
        for kind in listen {
            DistributedNotificationCenter.default().addObserver(self, selector: #selector(message(_:)),
                name: Notification.Name(prefix + kind.rawValue), object: nil, suspensionBehavior: .deliverImmediately)
        }
    }

    deinit { DistributedNotificationCenter.default().removeObserver(self) }

    func send(_ kind: SceneSignal.Kind, _ ticket: UUID, _ streets: District = [], number: UInt64 = 0,
              invitation: Int? = nil, reflection: SceneReflection? = nil, reading: AIReading? = nil) {
        let value = kind == .request ? String(streets.rawValue) : String(number)
        var token = ""
        if kind == .performance {
            guard let value = reading?.performanceToken else { return }
            token = ".\(value)"
        } else if kind == .ack {
            if let invitation { token = ".\(invitation)" }
            if let reflection { token += ".r" + reflection.token }
        }
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name(prefix + kind.rawValue), object: "\(ticket.uuidString).\(value)\(token)",
            userInfo: nil, deliverImmediately: true)
    }

    @objc private nonisolated func message(_ note: Notification) {
        guard let object = note.object as? String, SceneSignal.byteCount.contains(object.utf8.count) else { return }
        let name = note.name.rawValue
        DispatchQueue.main.async { [weak self] in
            guard let self, let kind = SceneSignal.Kind(rawValue: String(name.dropFirst(self.prefix.count))),
                  let signal = SceneSignal(kind, object: object) else { return }
            self.receive(signal)
        }
    }
}
