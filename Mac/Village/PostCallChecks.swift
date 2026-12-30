extension PostOffice {
    func validCall(_ state: VillageState) -> Bool {
        guard let call else { return true }
        let now = state.elapsed, before = now < call.tick
        guard (6...18).contains(state.date.hour), call.tick == now / 1800 * 1800 + 900, state.stories.current == nil,
              let booking = state.life.appointment, booking.milestone == nil,
              booking.occasion == ([.visit,.together].contains(call.action) ? .stroll : .work),
              let first = booking.cast.first, let person = state.lineage.person(first) else { return false }
        if call.goal == nil {
            guard call.letter == nil else { return false }
            switch call.action {
            case .play: return !person.stage(on: state.lineage.day).grown
            case .together: return person.partner == booking.cast.last
            case .look: return flight?.route.first == booking.street
            case .book,.feed,.garden,.sweep,.shop: return person.stage(on: state.lineage.day).grown
            default: return false
            }
        }
        guard let g = goals.first(where: { $0.id == call.goal }), g.status.active || (!before && call.action == .visit)
        else { return false }
        if call.action == .write {
            return first == g.owner && call.letter == nil && (before ? g.status == .planned : g.status == .waiting)
        }
        guard let item = letters.first(where: { $0.id == call.letter && $0.goal == g.id }) else { return false }
        switch call.action {
        case .post: return first == item.sender && item.phase == (before ? .written : .posted)
        case .sort: return person.trade == .post && item.phase == (before ? .posted : .sorted)
        case .read: return first == item.recipient && item.phase == (before ? .delivered : .read)
        case .reply:
            return first == g.partner && item.phase == .read && item.replyTo == nil &&
                g.status == (before ? .answered : .waiting)
        case .visit:
            return Set(booking.cast) == [g.owner,g.partner] && g.status == (before ? .answered : .fulfilled)
                && item.phase == .read
        default: return false
        }
    }
}
