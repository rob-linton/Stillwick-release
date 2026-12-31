import Foundation

/// Fixed decisions. Never reads a saved village or starts an inference engine.
@main
enum SocialTests {
    static let half = NeighbourShift.midpoint
    static let streets = District([.market, .east])
    static let local = "Qwen3 14B"

    static func main() throws {
        try migration()
        consent()
        try exercise(days: CommandLine.arguments.contains("--long") ? 160 : 10)
    }

    static func check(_ state: VillageState, file: StaticString = #file, line: UInt = #line) {
        guard !state.valid else { return }
        print("Failure at", state.elapsed, state.date, "social", state.social.valid(in: state),
            "stories", state.stories.valid(in: state), "post", state.post.valid(state),
            "places", state.places.valid(state), "life", state.life.valid(state.neighbourhood, at: state.date,
                priorShift: state.post.priorShift == state.elapsed / NeighbourShift.duration))
        print("event", state.social.events.last as Any, "story", state.stories.current as Any,
              "reflection", state.reflections.last as Any)
        fatalError("inconsistent village", file: file, line: line)
    }

    static func migration() throws {
        var original = VillageState(seed: 71, streets: streets)
        let choice = CognitionOpportunity.candidates(in: original, initiative: false).first!
        let row = choice.makeRecord(in: original, choice: 0, aim: .support, model: local)!
        precondition(original.applyBaselineReflection(row) && original.valid)
        let data = try JSONEncoder().encode(original)
        var old = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        old["social"] = nil
        func decode() throws -> VillageState {
            try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: old))
        }
        do {
            _ = try decode()
            preconditionFailure("Missing social ledger")
        } catch is DecodingError {}
        old["schema"] = 11
        let migrated = try decode()
        precondition(migrated.valid && migrated == original && migrated.social == SocialLedger())
        precondition(migrated.reflections == [row])
    }

    static func consent() {
        var state = VillageState(seed: 71, streets: streets)
        for _ in 0..<48 {
            guard let choice = CognitionOpportunity.candidates(in: state).first(where: { $0.kind == .initiative }) else {
                state.advance(half, streets: streets)
                continue
            }
            let ask = choice.makeRecord(in: state, choice: 0, aim: .connect, model: local)!
            var quiet = state
            let space = choice.makeRecord(in: state, choice: choice.options.count - 1, aim: .learn, model: local)!
            precondition(quiet.applyReflection(space) && quiet.valid && quiet.social.commitments.isEmpty)
            precondition(state.applyReflection(ask) && state.valid)
            let promise = state.social.commitments.first!
            precondition(promise.due == nil && promise.status == .proposed && promise.kind == .tea)
            precondition(Set(state.social.plans.map(\.horizon)).count == 3)
            var unanswered = state
            unanswered.advance(2 * SocialLedger.day, streets: streets)
            precondition(unanswered.valid && unanswered.social.commitments.first?.status == .expired)
            state.advance(half, streets: streets)
            let answer = CognitionOpportunity.candidates(in: state).first {
                $0.kind == .response && $0.actor == promise.partner && $0.partner == promise.actor
            }!
            func reply(_ stance: CognitionStance) -> VillageState {
                var copy = state
                let index = answer.options.firstIndex(of: stance.phrase)!
                let row = answer.makeRecord(in: copy, choice: index, aim: .support, model: local)!
                precondition(copy.applyReflection(row) && copy.valid)
                return copy
            }
            let refusal = reply(.decline)
            precondition(refusal.social.commitments.first?.status == .declined)
            precondition(refusal.social.commitments.first?.due == nil)
            precondition(refusal.social.relationships.allSatisfy { $0.trust == 50 && $0.resentment == 0 })
            let postponed = reply(.postpone)
            precondition(postponed.social.commitments.first?.status == .deferred)
            precondition(VillageDate(ticks: postponed.social.commitments[0].due!).day > state.date.day)
            let accepted = reply(.welcome)
            var edited = accepted.social
            edited.commitments[0].agreement = nil
            precondition(!edited.valid(in: accepted))
            edited = accepted.social
            edited.commitments[0].due = Int.max
            precondition(!edited.valid(in: accepted))
            edited = accepted.social
            edited.events.reverse()
            precondition(!edited.valid(in: accepted))
            edited = accepted.social
            edited.relationships[0].trust = -1
            precondition(!edited.valid(in: accepted))
            return
        }
        preconditionFailure("No independent proposal")
    }

    static func exercise(days: Int) throws {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var peak = 0, agreed = 0, kept = 0, reports = 0, proposed = 0
        var outcomes = [CommitmentStatus: Int]()
        var types = [CognitionKind: Int]()
        for step in 0..<(days * 48) {
            check(state)
            for event in state.social.events where event.tick == state.elapsed {
                outcomes[event.status, default: 0] += 1
                if event.status == .kept {
                    kept += 1
                    let story = state.stories.history.last!
                    precondition(story.tick == event.due && story.cast == [event.actor, event.partner])
                    precondition(state.social.appointment(at: story.tick)?.status == .kept)
                    let scene = state.familyScene.first!
                    precondition(scene.people.map(\.id) == story.cast && scene.story == story.kind)
                    let ties = state.social.relationships.suffix(2)
                    precondition(ties.count == 2 && ties.allSatisfy { $0.tick == story.tick && $0.familiarity >= 8 })
                    if story.kind == .share {
                        precondition(ties.last!.gratitude >= 12)
                        precondition(state.homes.transfers.filter { $0.kind == .gift && $0.tick == story.tick }.count == 1)
                    }
                }
            }
            if let candidate = CognitionOpportunity.candidates(in: state).first {
                types[candidate.kind, default: 0] += 1
                var choice = 0
                if candidate.kind == .reply || candidate.kind == .response {
                    choice = [0, 2, 1, 3, 0][agreed % 5] % candidate.options.count
                    agreed += 1
                } else if candidate.kind == .exchange || candidate.kind == .initiative {
                    choice = proposed % 3 == 2 ? 1 : 0
                    proposed += 1
                }
                let goal: MindAim = proposed.isMultiple(of: 2) ? .connect : .support
                let row = candidate.makeRecord(in: state, choice: choice, aim: goal, model: local)!
                var projection = state
                precondition(state.applyReflection(row))
                precondition(!state.applyReflection(row))
                if let fact = state.social.knowledge.last, fact.tick == row.tick {
                    reports += 1
                    precondition(row.actor == fact.source && row.partner == fact.actor)
                    if fact.source == fact.witness {
                        precondition(state.minds.mind(fact.witness)!.memories.contains {
                            $0.other == fact.subject && $0.tick == fact.origin
                        })
                    } else {
                        precondition(projection.social.knowledge.contains {
                            $0.actor == fact.source && $0.witness == fact.witness && $0.subject == fact.subject &&
                                $0.origin == fact.origin && $0.kind == fact.kind && $0.confidence > fact.confidence
                        })
                    }
                    var edited = state.social
                    edited.knowledge.append(fact)
                    precondition(!edited.valid(in: state))
                }
                for event in state.social.events where event.tick == row.tick &&
                    (event.status == .proposed || event.status == .declined || event.status == .accepted ||
                     event.status == .deferred && row.stance == .postpone && row.actor == event.partner) {
                    outcomes[event.status, default: 0] += 1
                }
                check(state)
                projection.advance(120, streets: streets)
                state.advance(120, streets: streets)
                precondition(projection.applyReflection(row) && projection == state, "Delayed receipt at step \(step)")
            } else {
                state.advance(120, streets: streets)
            }
            if step % 48 == 47 {
                let data = try JSONEncoder().encode(state)
                peak = max(peak, data.count)
                precondition(peak < VillageState.byteLimit)
                let restored = try JSONDecoder().decode(VillageState.self, from: data)
                precondition(restored == state)
            }
            state.advance(half - 120, streets: streets)
        }
        print("Social simulation", days, "days", reports, "reports", peak, "bytes")
        print("Proposed", outcomes[.proposed, default: 0], "declined", outcomes[.declined, default: 0],
              "kept", kept, "broken", outcomes[.broken, default: 0], "departed", outcomes[.departed, default: 0])
        precondition(kept > 0 && reports > 0 && outcomes[.scheduled] == kept)
        precondition(types[.initiative] != nil && types[.response] != nil && outcomes[.deferred] != nil)
        precondition(state.social.plans.contains { $0.progress > 0 })
    }
}
