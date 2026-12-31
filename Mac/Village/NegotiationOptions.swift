extension SocialLedger {
    func round(for item: SocialCommitment) -> NegotiationTurn? {
        turns.last { $0.id == item.id && $0.trigger == item.updated &&
            (item.status != .broken || [.apologise, .distance, .forgive].contains($0.stance)) }
    }

    /// Offer one concrete alternative of each legal kind. All date checks
    /// use the slot, so the owner and a slightly late reader see the same menu.
    func negotiation(for actor: Int, in state: VillageState) -> NegotiationIssue? {
        guard adaptive else { return nil }
        var best: NegotiationIssue?
        for item in commitments where item.blocker != nil {
            guard let issue = issue(for: actor, about: item, in: state) else { continue }
            if issue.priority > best?.priority ?? 0 { best = issue }
        }
        return best
    }

    private func issue(for actor: Int, about item: SocialCommitment, in state: VillageState) -> NegotiationIssue? {
        let now = state.neighbourhood.revision * Self.half
        let line = state.lineage
        let last = round(for: item)
        guard let block = item.blocker, let giver = line.person(item.actor), let guest = line.person(item.partner),
              Self.mobile(giver, day: line.day), Self.mobile(guest, day: line.day) else { return nil }

        func offer(_ other: Int, _ choices: [CognitionStance], _ topic: String, _ context: String = "",
                   priority: Int = 130, due: Int? = nil, street: Visit? = nil, helper: Int? = nil) -> NegotiationIssue {
            NegotiationIssue(id: item.id, partner: other, choices: choices, context: topic + " " + context,
                             topic: topic, priority: priority, due: due, street: street, helper: helper)
        }
        if item.status == .broken {
            guard now - item.updated < Self.day else { return nil }
            if let last {
                guard last.stance == .apologise, actor == last.partner else { return nil }
                return offer(last.actor, [.forgive, .distance], "They have apologised for the missed arrangement.")
            }
            let speaker = block == .withdrawal ? turns.last { $0.id == item.id && $0.tick == item.updated }?.actor : item.actor
            guard actor == speaker else { return nil }
            return offer(actor == item.actor ? item.partner : item.actor, [.apologise, .distance],
                         "Your arrangement fell through.", "An apology could mend the relationship.", priority: 105)
        }
        guard item.status == .deferred, let due = item.due, now < due - Self.half else { return nil }
        if let last {
            switch last.stance {
            case .reschedule, .relocate, .shorten:
                guard actor == last.partner, let date = last.due, now < date - Self.half,
                      last.street.map(state.neighbourhood.district.visible.contains) != false else { return nil }
                let whereTo = last.street.map { " on the \($0.rawValue) street" } ?? ""
                let topic = last.shortened ? "Your neighbour suggests a brief greeting." :
                    "Your neighbour suggests changing the arrangement."
                return offer(last.actor, [.agree, .wait, .withdraw], topic,
                             "Meet at \(Self.time(date))\(whereTo), keep the original plan or cancel?",
                             due: date, street: last.street)
            case .delegate, .requestFee, .acceptTask, .payFee:
                guard let id = last.helper, let helper = line.person(id), Self.mobile(helper, day: line.day),
                      helper.home != giver.home, giver.home != guest.home,
                      state.homes.canGive(from: id, to: item.partner) else { return nil }
                let canPay = (state.homes.account(for: item.actor)?.coins ?? 0) > 0
                if last.stance == .delegate {
                    guard actor == id else { return nil }
                    let choices: [CognitionStance] = canPay ? [.acceptTask, .requestFee, .withdraw] : [.acceptTask, .withdraw]
                    return offer(item.actor, choices, "A neighbour asks you to supply a portion of food.",
                                 "Bring your own spare food to \(guest.name) at \(Self.time(due)). You may decline.",
                                 due: due, helper: id)
                }
                if last.stance == .requestFee {
                    guard actor == item.actor, canPay else { return nil }
                    return offer(id, [.payFee, .withdraw], "A neighbour asks for one coin to supply food in your place.",
                                 "You will pay only on delivery to \(guest.name).", due: due, helper: id)
                }
                guard actor == item.partner, last.fee == 0 || canPay else { return nil }
                return offer(item.actor, [.agree, .withdraw], "A different neighbour has offered to bring you food.",
                             "Accept a portion from \(helper.name) in place of \(giver.name) at \(Self.time(due))?",
                             due: due, helper: id)
            default: return nil
            }
        }
        guard actor == item.actor, item.helper == nil else { return nil }
        let lanes = state.neighbourhood.district.visible
        let date = VillageDate(ticks: due)
        let original = item.street ?? (lanes.isEmpty ? nil : lanes[(date.day + date.hour + actor) % lanes.count])
        let street = lanes.first { $0 != original }
        let later = nextTime(after: now + Self.half, kind: item.kind)
        let helper = supplier(for: item, in: state, at: now)
        var choices = [CognitionStance]()
        var context = "Attempt \(item.attempts) failed because \(block.text). Next attempt at \(Self.time(due))."
        if later < item.id + 3 * Self.day {
            choices.append(.reschedule)
            context += " You could meet at \(Self.time(later)) instead."
        }
        if let street {
            choices.append(.relocate)
            context += " An alternative is the \(street.rawValue) street."
        }
        if item.kind != .share && !item.shortened {
            choices.append(.shorten)
            context += " You could make time just to greet one another."
        }
        if let helper, let person = line.person(helper) {
            choices.append(.delegate)
            context += " You could ask \(person.name) to help if both neighbours agree."
        }
        choices += [.wait, .withdraw]
        return offer(item.partner, choices, "Your plan for \(item.activity.promiseTitle.lowercased()) was delayed.", context,
                     priority: 115, due: later, street: street, helper: helper)
    }

    private static func time(_ tick: Int) -> String {
        let date = VillageDate(ticks: tick)
        return "\(date.hour):30 on day \(date.day)"
    }

    private func supplier(for item: SocialCommitment, in state: VillageState, at now: Int) -> Int? {
        guard item.kind == .share, let giver = state.lineage.person(item.actor),
              let guest = state.lineage.person(item.partner), giver.home != guest.home else { return nil }
        var best: Int?, high = Int.min
        for person in state.lineage.people where person.home != giver.home && person.home != guest.home {
            let id = person.id
            guard Self.mobile(person, day: state.lineage.day), state.homes.canGive(from: id, to: item.partner),
                  obligations(id) < 2, !commitments.contains(where: {
                      guard $0.status.open else { return false }
                      if $0.helper == id { return true }
                      guard $0.blocker != nil, let lead = round(for: $0) else { return false }
                      return lead.helper == id && lead.stance != .withdraw
                  }),
                  !turns.contains(where: { $0.id == item.id && $0.helper == id && $0.stance == .withdraw })
            else { continue }
            let view = inference(item.actor, about: id, at: now)
            let score = view.affinity + view.reliability - view.caution
            if score > high { high = score; best = id }
        }
        return best
    }
}
