import Foundation

/// The request carries a three-bit display set. Renewal messages use
/// pulse numbers. Only an owner confirmation can carry a decision label.
struct SceneSignal: Equatable {
    enum Kind: String { case request, ready, pulse, ack, repeatAck, finish, abandon, revoke, performance }

    let kind: Kind
    let ticket: UUID
    let streets: District
    let number: UInt64
    let invitation: Int?
    private(set) var reading: AIReading?

    init?(_ kind: Kind, object: String) {
        guard (38...69).contains(object.utf8.count),
              let ticket = UUID(uuidString: String(object.prefix(36))),
              object.dropFirst(36).first == "." else { return nil }
        let parts = object.dropFirst(37).split(separator: ".", omittingEmptySubsequences: false)
        guard let suffix = parts.first else { return nil }
        if kind == .performance {
            guard parts.count == 2, let code = Int(parts[1]), String(code) == parts[1],
                  let reading = AIReading(signal: code) else { return nil }
            self.reading = reading
            invitation = nil
        } else if parts.count == 2 {
            guard kind == .ack, let code = Int(parts[1]), String(code) == parts[1],
                  Invitation.read(code) != nil || HelpChoice.read(code) != nil ||
                    StoryChoice.read(code) != nil || GoalChoice.read(code) != nil || PlaceChoice.read(code) != nil else { return nil }
            invitation = code
        } else {
            guard parts.count == 1 else { return nil }
            invitation = nil
        }
        guard let value = UInt64(suffix), String(value) == suffix else { return nil }
        switch kind {
        case .request: guard value <= 7 && value != 4 else { return nil }
        case .pulse, .ack, .performance: guard value > 0 else { return nil }
        case .repeatAck: guard value > 1 else { return nil }
        default: guard value == 0 else { return nil }
        }
        self.kind = kind
        self.ticket = ticket
        streets = kind == .request ? District(rawValue: Int(value)) : []
        number = kind == .request ? 0 : value
    }
}
