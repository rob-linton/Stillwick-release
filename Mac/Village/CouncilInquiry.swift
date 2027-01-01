/// Follow-ups use facts available at the next reading, never the outcome
/// of a project still running. Nobody has to accept a missing answer.
extension VillageCouncil {
    mutating func updateTalks(_ item: inout CouncilMotion, at tick: Int, in state: VillageState, closing: String? = nil) {
        guard var talks = item.talks, let policy = item.policy else { return }
        talks.abstainers.removeAll { state.lineage.person($0.id) == nil }
        if var offer = talks.amendment, offer.pending {
            offer.projection?.observe(tick, in: state)
            if closing != nil || tick >= offer.deadline || state.lineage.person(offer.mover.id) == nil {
                offer.decided = tick
                offer.projection = nil
                append(CouncilEvent(id: item.id, tick: tick, actor: item.sponsor, kind: .amendment,
                                    action: "saw “\(offer.condition.title)” lapse without consent",
                                    note: closing ?? "The original ballot remains open.", policy: policy,
                                    partner: offer.mover.id, hasModel: item.hasModel, condition: offer.condition))
            }
            talks.amendment = offer
        }
        for index in talks.questions.indices where talks.questions[index].answered == nil {
            var query = talks.questions[index]
            let absent = closing != nil || state.lineage.person(query.asker.id) == nil
            let answer = absent ? nil : response(to: query, on: item, policy: policy, at: tick, in: state)
            if !absent && answer == nil && tick < query.deadline { continue }
            query.answered = tick
            query.witness = answer?.speaker
            query.reply = answer?.reply ?? closing ?? (absent ? "The questioner left." : "No new view arrived before the deadline.")
            query.change = answer?.change ?? 0
            talks.questions[index] = query
            let action = answer == nil ? "closed \(query.asker.name)’s unanswered request" :
                "answered \(query.asker.name) on “\(item.title)”"
            append(CouncilEvent(id: item.id, tick: tick, actor: answer?.speaker ?? item.sponsor, kind: .answer,
                                action: action, note: query.reply ?? "", policy: policy, partner: query.asker.id,
                                hasModel: item.hasModel, condition: item.condition))
        }
        item.talks = talks == CouncilTalks() ? nil : talks
    }

    private func response(to query: CouncilQuestion, on item: CouncilMotion, policy: CouncilPolicy,
                          at tick: Int, in state: VillageState) -> (speaker: PlacePerson, reply: String, change: Int)? {
        guard tick - query.tick >= NeighbourShift.duration else { return nil }
        switch query.kind {
        case .evidence:
            let open = state.places.sites.filter(\.built)
            let closed = open.filter { $0.wear == 3 }.count
            let priority = policy == .emergency || policy == .maintenance || item.condition == .emergency
            let change = closed == 0 ? (priority ? -4 : 0) : (priority ? 8 : -6)
            return (item.sponsor, "Of \(open.count) completed sites, \(closed) are closed for repairs.", change)
        case .cost:
            var trial = self
            trial.simulate(policy, condition: item.condition)
            let prior = state.collective.recentOrders
            let sources = state.homes.accounts.filter {
                guard let head = $0.members.first else { return false }
                return CollectiveLedger.purse(head, homes: state.homes, post: state.post) != nil
            }
            let qualified = sources.filter { trial.allows($0, recent: prior, season: state.season) }.count
            let detail = "Of \(sources.count) homes eligible now, \(qualified) could still pledge a coin. This count creates no pledge."
            return (item.sponsor, detail, qualified < 2 ? -8 : (qualified < sources.count ? -3 : 4))
        case .dissent:
            // Seek an opposing voice first. At the deadline, pass on any
            // actual view heard since the request, including agreement.
            let speaker = events.last {
                $0.id == item.id && $0.tick > query.tick && $0.kind == .argument &&
                    $0.actor != query.asker && ($0.choice == .oppose || tick >= query.deadline)
            }
            guard let speaker else { return nil }
            let side = speaker.choice == .oppose ? -1 : 1
            return (speaker.actor, speaker.note, 4 * side)
        }
    }
}
