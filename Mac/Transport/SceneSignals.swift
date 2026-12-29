import Foundation

/// Only a generation and a three-bit display set cross the notification
/// center. Notifications are hints. They never convey stock, time or poses.
@MainActor
final class SceneSignals: NSObject {
    enum Kind: String { case request, ready, pulse, ack, finish, abandon, revoke }
    private let prefix: String
    private let receive: (Kind, UUID, District) -> Void

    init(channel: String, listen: [Kind], receive: @escaping (Kind, UUID, District) -> Void) {
        prefix = channel + "."
        self.receive = receive
        super.init()
        for kind in listen {
            DistributedNotificationCenter.default().addObserver(self, selector: #selector(message(_:)),
                name: Notification.Name(prefix + kind.rawValue), object: nil, suspensionBehavior: .deliverImmediately)
        }
    }

    deinit { DistributedNotificationCenter.default().removeObserver(self) }

    func send(_ kind: Kind, _ ticket: UUID, _ streets: District = []) {
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name(prefix + kind.rawValue), object: "\(ticket.uuidString).\(streets.rawValue)",
            userInfo: nil, deliverImmediately: true)
    }

    @objc private nonisolated func message(_ note: Notification) {
        guard let id = note.object as? String, id.utf8.count == 38 else { return }
        let name = note.name.rawValue
        DispatchQueue.main.async { [weak self] in
            guard let self, let kind = Kind(rawValue: String(name.dropFirst(self.prefix.count))),
                  let token = UUID(uuidString: String(id.prefix(36))), id.dropFirst(36).first == ".",
                  let raw = Int(id.suffix(1)), (0...7).contains(raw), raw != 4 else { return }
            self.receive(kind, token, District(rawValue: raw))
        }
    }
}
