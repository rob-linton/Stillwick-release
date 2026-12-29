import Foundation

/// The request carries a three-bit display set. Renewal messages use
/// pulse numbers. No notification conveys stock, time or poses.
struct SceneSignal: Equatable {
    enum Kind: String { case request, ready, pulse, ack, repeatAck, finish, abandon, revoke }

    let kind: Kind
    let ticket: UUID
    let streets: District
    let number: UInt64

    init?(_ kind: Kind, object: String) {
        guard (38...57).contains(object.utf8.count),
              let ticket = UUID(uuidString: String(object.prefix(36))),
              object.dropFirst(36).first == "." else { return nil }
        let suffix = object.dropFirst(37)
        guard let value = UInt64(suffix), String(value) == suffix else { return nil }
        switch kind {
        case .request: guard value <= 7 && value != 4 else { return nil }
        case .pulse, .ack: guard value > 0 else { return nil }
        case .repeatAck: guard value > 1 else { return nil }
        default: guard value == 0 else { return nil }
        }
        self.kind = kind
        self.ticket = ticket
        streets = kind == .request ? District(rawValue: Int(value)) : []
        number = kind == .request ? 0 : value
    }
}
