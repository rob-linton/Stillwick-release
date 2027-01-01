import Foundation

extension NegotiationTests {
    /// Synthesize the old format from a real, unanswered offer. No legacy
    /// file or local model installation is required.
    static func migration() throws {
        var old = VillageState(seed: 71, streets: streets)
        old.useStage18Policy()
        for _ in 0..<48 {
            if let option = CognitionOpportunity.candidates(in: old).first(where: { $0.kind == .initiative }) {
                let record = option.makeRecord(in: old, choice: 0, aim: .connect, model: "Qwen3 14B")!
                precondition(old.applyReflection(record))
                break
            }
            old.advance(half, streets: streets)
        }
        precondition(old.valid && old.social.commitments.count == 1)
        var data = try JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as! [String: Any]
        var social = data["social"] as! [String: Any]
        for key in ["adaptive", "turns", "learning"] { social[key] = nil }
        data["social"] = social
        var rows = data["reflections"] as! [[String: Any]]
        rows[0]["c"] = nil
        data["reflections"] = rows
        func read() throws -> VillageState {
            try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: data))
        }
        do {
            _ = try read()
            preconditionFailure("Current format must include the negotiation ledger")
        } catch is DecodingError {}
        data["collective"] = nil
        data["schema"] = 12
        var migrated = try read()
        precondition(migrated.valid && migrated.schema == VillageState.currentSchema && migrated.social.adaptive)
        precondition(migrated.social.learning == LearningLedger() && migrated.social.turns.isEmpty)
        precondition(migrated.social.commitments == old.social.commitments && migrated.homes == old.homes)
        migrated.advance(half, streets: streets)
        let response = CognitionOpportunity.candidates(in: migrated).first { $0.kind == .response }!
        let record = response.makeRecord(in: migrated, choice: 0, aim: .connect, model: "Qwen3 14B")!
        precondition(migrated.applyReflection(record) && migrated.valid)
        precondition(migrated.social.commitments.first?.status == .accepted)
    }

    static func payment(_ event: CommitmentEvent, in state: VillageState) {
        guard let helper = event.helper, let due = event.due else { return }
        var homes = state.homes, stories = state.stories
        let sponsor = homes.index(event.actor)!, supplier = homes.index(helper)!, recipient = homes.index(event.partner)!
        homes.advance(lineage: state.lineage, street: state.neighbourhood, tick: due)
        let before = homes
        stories.complete(at: due, homes: &homes)
        precondition(homes.accounts[sponsor].coins == before.accounts[sponsor].coins - event.fee)
        precondition(homes.accounts[supplier].coins == before.accounts[supplier].coins + event.fee)
        precondition(homes.accounts[supplier].portions == before.accounts[supplier].portions - 1)
        precondition(homes.accounts[recipient].portions == before.accounts[recipient].portions + 1)
        precondition(homes.accounts[sponsor].portions == before.accounts[sponsor].portions)
        let after = homes
        stories.complete(at: due, homes: &homes)
        precondition(!homes.give(from: helper, to: event.partner, tick: due, sponsor: event.actor, fee: event.fee))
        precondition(after == homes && homes.valid(lineage: state.lineage, tick: due, marketMeals: homes.marketMeals))
        var short = before
        short.accounts[sponsor].coins = 0
        let original = short
        precondition(!short.give(from: helper, to: event.partner, tick: due, sponsor: event.actor, fee: 1))
        precondition(original == short)
    }

    static func refusal(_ option: CognitionOpportunity, in original: VillageState) {
        if let index = option.options.firstIndex(of: CognitionStance.distance.phrase) {
            var copy = original
            let decline = option.makeRecord(in: original, choice: index, aim: .provide, model: "Qwen3 14B")!
            precondition(copy.applyReflection(decline) && copy.valid)
            precondition(copy.social.turns.last?.stance == .distance)
            precondition(copy.social.commitments == original.social.commitments)
            precondition(copy.homes == original.homes)
            return
        }
        guard let index = option.options.firstIndex(of: CognitionStance.withdraw.phrase) else { return }
        let refusal = option.makeRecord(in: original, choice: index, aim: .provide, model: "Qwen3 14B")!
        var copy = original
        precondition(copy.applyReflection(refusal) && copy.valid)
        guard copy.social.turns.last!.helper != nil else { return }
        precondition(copy.homes == original.homes && copy.social.commitments == original.social.commitments)
        precondition(copy.social.events == original.social.events)
    }

    /// Keep the same calendar and roster. Pause further requests after
    /// the neighbour accepts so a busy shift can still defer the greeting.
    static func greeting(_ option: CognitionOpportunity, in original: VillageState) -> Bool {
        guard let index = option.options.firstIndex(of: CognitionStance.shorten.phrase),
              let id = option.agreement else { return false }
        let request = option.makeRecord(in: original, choice: index, aim: .connect, model: "Qwen3 14B")!
        var copy = original
        precondition(copy.applyReflection(request) && copy.valid)
        precondition(copy.social.commitments == original.social.commitments)
        for _ in 0..<4 {
            copy.advance(CognitionRecord.spacing, streets: streets)
            guard let answer = CognitionOpportunity.candidates(in: copy).first(where: { $0.agreement == id }),
                  let yes = answer.options.firstIndex(of: CognitionStance.agree.phrase) else { continue }
            let accepted = answer.makeRecord(in: copy, choice: yes, aim: .connect, model: "Qwen3 14B")!
            precondition(copy.applyReflection(accepted) && copy.valid)
            for _ in 0..<32 {
                guard let item = copy.social.commitments.first(where: { $0.id == id }), item.shortened,
                      let due = item.due, due > copy.elapsed else { return false }
                copy.advance(due - copy.elapsed, streets: streets)
                check(copy)
                if let kept = copy.social.appointment(at: due), kept.id == id {
                    precondition(kept.kind != .share && kept.activity == .wave && kept.status == .kept)
                    precondition(copy.familyScene.first?.story == .wave && copy.familyScene.first?.commitment == true)
                    precondition(!copy.homes.transfers.contains { $0.kind == .gift && $0.tick == due })
                    return true
                }
            }
            return false
        }
        return false
    }

    /// Removing an agreed street before departure must not move the
    /// people elsewhere or start a handover off screen.
    static func hideStreet(_ turn: NegotiationTurn, in original: VillageState) -> Bool {
        guard turn.stance == .agree, let street = turn.street, let due = turn.due else { return false }
        let remaining = District(streets.visible.filter { $0 != street }.map(\.panel))
        var copy = original
        copy.advance(due - half - copy.elapsed, streets: remaining)
        check(copy)
        precondition(copy.social.appointment(at: due)?.id != turn.id)
        guard let item = copy.social.commitments.first(where: { $0.id == turn.id }),
              item.status != .departed else { return false }
        precondition(item.status == .deferred || item.status == .broken)
        precondition(item.obstacle(copy.life, town: copy.neighbourhood, homes: copy.homes,
                                  hour: copy.date.hour) == .absentStreet)
        return true
    }
}
