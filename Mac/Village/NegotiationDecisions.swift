extension SocialLedger {
    static let turnLimit = 64

    /// Independent prompts can arrive in successive slots. An unavailable
    /// model leaves the original booking alone. A repeated receipt has no
    /// second effect, even before it reaches the household ledger.
    mutating func negotiate(_ row: CognitionRecord, in state: VillageState) {
        guard let issue = negotiation(for: row.actor, in: state),
              issue.id == row.agreement, issue.partner == row.partner,
              issue.choices == row.considered, issue.choices.contains(row.stance),
              let index = commitments.firstIndex(where: { $0.id == issue.id }),
              let blocker = commitments[index].blocker else { return }
        let item = commitments[index]
        let previous = round(for: item)
        let fee = row.stance == .requestFee ? 1 : previous?.fee ?? 0
        let turn = NegotiationTurn(id: item.id, tick: row.tick, trigger: item.updated,
            actor: row.actor, partner: issue.partner, stance: row.stance, choices: issue.choices, blocker: blocker,
            due: row.stance == .reschedule ? issue.due : previous?.due ?? item.due,
            street: row.stance == .relocate ? issue.street : previous?.street ?? item.street,
            helper: row.stance == .delegate ? issue.helper : previous?.helper, fee: fee,
            shortened: row.stance == .shorten || previous?.shortened == true || item.shortened)
        if turns.count == Self.turnLimit { turns.removeFirst() }
        turns.append(turn)
        let line = state.lineage
        contact(row, other: issue.partner, line: line)
        switch row.stance {
        case .agree:
            commitments[index].terms = MeetingTerms(confirmed: row.tick, street: turn.street,
                                                    helper: turn.helper, fee: turn.fee, shortened: turn.shortened)
            note(index, at: row.tick, as: .deferred, due: turn.due)
        case .withdraw where turn.helper == nil:
            note(index, at: row.tick, as: .broken, blocker: .withdrawal)
            // A failed request for help does not break a promise. Only a
            // signatory cancelling a previously accepted plan does.
            withdraw(row.actor, from: issue.partner, at: row.tick, line: line)
        case .forgive:
            reconcile(row.actor, with: issue.partner, at: row.tick, line: line)
        default: break
        }
    }
}
