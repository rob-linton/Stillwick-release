/// A retained suffix may begin at any stage. Once a seal has been
/// recorded it cannot be posted again or delivered twice.
extension PostStep {
    var phase: MailPhase? {
        switch self {
        case .wrote, .replied: return .written
        case .posted: return .posted
        case .sorted: return .sorted
        case .departed: return .flying
        case .delivered: return .delivered
        case .read: return .read
        default: return nil
        }
    }
}

extension MailPhase {
    var preceding: Self? {
        switch self {
        case .posted: return .written
        case .sorted: return .posted
        case .flying: return .sorted
        case .delivered: return .flying
        case .read: return .delivered
        case .written, .returned: return nil
        }
    }
}
