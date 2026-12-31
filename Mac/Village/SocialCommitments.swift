extension SocialLedger {
    /// The voice cue and the resulting proposal must describe the same
    /// action. Household contents never enter the public prompt.
    static func activity(stance: CognitionStance, aim: MindAim, canGive: Bool) -> StoryKind {
        if stance == .offer { return canGive ? .share : .walk }
        return aim == .connect ? .tea : .walk
    }

    mutating func speak(_ row: CognitionRecord, other: Int, in state: VillageState) {
        guard let person = state.lineage.person(row.actor), let neighbour = state.lineage.person(other),
              Self.mobile(person, day: state.lineage.day), Self.mobile(neighbour, day: state.lineage.day)
        else { return }
        switch row.kind {
        case .initiative, .exchange:
            guard row.stance != .distance, !commitments.contains(where: {
                $0.involves(other) && $0.involves(row.actor) &&
                    ($0.status.open || ($0.status == .declined && row.tick - $0.updated < Self.day))
            }) else { return }
            if commitments.count == Self.limit {
                guard let oldest = commitments.firstIndex(where: { !$0.status.open }) else { return }
                commitments.remove(at: oldest)
            }
            // Offering a hand is possible even without spare food. Offer
            // companionship on the road in that case, never a phantom gift.
            let kind = Self.activity(stance: row.stance, aim: row.aim,
                                     canGive: state.homes.canGive(from: row.actor, to: other))
            commitments.append(SocialCommitment(id: row.tick, actor: row.actor, partner: other,
                kind: kind, stance: row.stance, evidence: row.evidence?.tick, updated: row.tick))
            note(commitments.count - 1, at: row.tick, as: .proposed)
        case .response, .reply:
            guard let i = commitments.firstIndex(where: {
                $0.status == .proposed && $0.actor == other && $0.partner == row.actor &&
                    $0.evidence == row.evidence?.tick && row.tick - $0.id < Self.day
            }) else { return }
            if row.stance == .decline {
                note(i, at: row.tick, as: .declined)
            } else {
                let later = row.stance == .postpone
                commitments[i].agreement = row.tick
                note(i, at: row.tick, as: later ? .deferred : .accepted,
                     due: nextTime(after: row.tick + Self.half, kind: commitments[i].kind, later: later))
            }
        default: break
        }
    }

    func nextTime(after tick: Int, kind: StoryKind, later: Bool = false) -> Int {
        let hour = NeighbourShift.duration
        let day = VillageDate(ticks: tick).day
        var time = tick / hour * hour + hour
        // Keep distinct invitations from competing for a single slot.
        // At most one future date per outstanding agreement is occupied.
        let busy = Set(commitments.compactMap { $0.status.open ? $0.due : nil })
        while true {
            let date = VillageDate(ticks: time)
            let due = time + Self.half
            if Self.hours.contains(date.hour), !busy.contains(due),
               kind != .share || date.hour != 7, !later || date.day != day { return due }
            time += hour
        }
    }

    mutating func note(_ index: Int, at tick: Int, as status: CommitmentStatus, due: Int? = nil) {
        commitments[index].status = status
        commitments[index].updated = tick
        commitments[index].due = due
        let item = commitments[index]
        if events.count == 64 { events.removeFirst() }
        events.append(CommitmentEvent(id: item.id, tick: tick, actor: item.actor, partner: item.partner,
                                      kind: item.kind, status: status, due: due))
    }
}
