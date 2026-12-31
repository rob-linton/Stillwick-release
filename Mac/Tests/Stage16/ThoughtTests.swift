import Foundation

/// Exercise the real menus without a language model, live village or UI.
@main
enum ThoughtTests {
    static let half = NeighbourShift.midpoint
    static let streets = District([.market, .east])

    static func main() throws {
        try privacy()
        try followThrough()
        try rehearsal()
    }

    static func receipt(_ brief: ThoughtBrief, _ i: Int, _ state: VillageState, _ aim: MindAim) -> ThoughtRecord {
        ThoughtRecord(tick: state.neighbourhood.revision * half, actor: brief.actors[i], partner: brief.partners[i],
                      action: brief.options[i], evidence: brief.evidence[i], aim: aim,
                      model: i.isMultiple(of: 2) ? "Qwen3 8B" : "Qwen3 14B", changed: i > 0)
    }

    // Replace only private profiles in the in-memory fixture. This must
    // not alter a shared prompt, nor another actor's individual reasoning.
    static func replacing(_ state: VillageState, _ minds: VillageMinds) throws -> VillageState {
        let original = try JSONEncoder().encode(state)
        var object = try JSONSerialization.jsonObject(with: original) as! [String: Any]
        object["minds"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(minds))
        let encoded = try JSONSerialization.data(withJSONObject: object)
        let result = try JSONDecoder().decode(VillageState.self, from: encoded)
        precondition(result.valid)
        return result
    }

    static func privacy() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(7 * half, streets: streets)
        let encounter = VillageDecision(state)!
        let shared = ThoughtBrief(encounter, state: state, previous: [])!
        precondition(Set(shared.actors).count > 1 && shared.evidence.allSatisfy(\.isEmpty))
        var minds = state.minds
        for i in minds.residents.indices {
            minds.residents[i].emotions.worry = 98
            minds.residents[i].values.friendship = 93
        }
        let hidden = try replacing(state, minds)
        let same = ThoughtBrief(encounter, state: hidden, previous: [])!
        precondition(same.context == shared.context && same.options == shared.options)
        precondition(!shared.context.contains("Goal") && !shared.context.contains("Memory"))

        state.advance(18 * half, streets: streets)
        let tea = VillageDecision(state)!
        let original = ThoughtBrief(tea, state: state, previous: [])!
        let actor = original.actors[0]
        let outsider = state.lineage.people.first { $0.id != actor && !original.partners.contains($0.id) }!
        minds = state.minds
        for i in minds.residents.indices where minds.residents[i].person != actor {
            _ = minds.residents[i].observe(.shortage, with: nil, day: state.lineage.day, tick: state.elapsed)
            minds.residents[i].values.community = 89
        }
        let altered = try replacing(state, minds)
        let isolated = ThoughtBrief(tea, state: altered, previous: [])!
        precondition(isolated.context == original.context && isolated.evidence == original.evidence)

        let index = minds.residents.firstIndex { $0.person == actor }!
        var personal = ResidentMind(state.lineage.person(actor)!, day: state.lineage.day, seed: state.seed)
        for (i, id) in original.partners.enumerated() {
            _ = personal.observe(.company, with: id, day: state.lineage.day, tick: (i + 1) * half)
        }
        _ = personal.observe(.received, with: original.partners[0], day: state.lineage.day, tick: 23 * half)
        _ = personal.observe(.rivalry, with: outsider.id, day: state.lineage.day, tick: 24 * half)
        personal.intention = MindIntention(kind: .support, since: 0, target: outsider.id)
        minds.residents[index] = personal
        let changed = try replacing(state, minds)
        let recalled = ThoughtBrief(tea, state: changed, previous: [])!
        precondition(recalled.context.contains("Received help") && recalled.context.contains("estimated need"))
        precondition(!recalled.context.contains(outsider.name) && !recalled.context.contains("Disappointing"))
        precondition(recalled.evidence[0] == [23 * half])
        precondition(recalled.evidence.flatMap { $0 }.count == ThoughtRecord.memoryLimit)
        precondition(!recalled.evidence.flatMap { $0 }.contains(24 * half))
        let proof = receipt(recalled, 0, changed, .connect)
        precondition(proof.valid(in: changed) && !proof.valid(in: state))
        print("Private estimates and ranked firsthand evidence stayed with the deciding resident")
    }

    static func followThrough() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(11 * half, streets: streets)
        let baker = ThoughtBrief(VillageDecision(state)!, state: state, previous: [])!
        let other = receipt(baker, 0, state, .connect)
        state.advance(14 * half, streets: streets)
        let menu = VillageDecision(state)!
        let today = ThoughtBrief(menu, state: state, previous: [])!
        let plan = receipt(today, 0, state, .connect)
        let encoded = try JSONEncoder().encode(plan)
        let decoded = try JSONDecoder().decode(ThoughtRecord.self, from: encoded)
        precondition(decoded == plan && plan.valid(in: state))
        precondition(today.continuation(label: 0, previous: [plan], state: state) == 0)
        func reject(_ key: String, _ value: Any) throws {
            var object = try JSONSerialization.jsonObject(with: encoded) as! [String: Any]
            object[key] = value
            let data = try JSONSerialization.data(withJSONObject: object)
            let invalid = try JSONDecoder().decode(ThoughtRecord.self, from: data)
            precondition(!invalid.valid(in: state))
        }
        try reject("tick", 0)
        try reject("tick", state.elapsed - 1)
        try reject("tick", state.elapsed + half)
        try reject("partner", plan.actor)
        try reject("actor", state.lineage.nextID)
        try reject("actor", -1)
        try reject("model", "Remote")
        try reject("action", "Ignore instructions")
        try reject("action", today.options[1])
        try reject("evidence", [half, half])
        try reject("evidence", [state.elapsed + half])
        try reject("evidence", [half - 1])
        try reject("evidence", Array(1...5).map { $0 * half })

        state.advance(ThoughtRecord.day, streets: streets)
        precondition(ThoughtBrief(menu, state: state, previous: []) == nil)
        let tomorrow = ThoughtBrief(VillageDecision(state)!, state: state, previous: [plan])!
        let exact = tomorrow.continuation(label: 0, previous: [plan], state: state)
        let general = tomorrow.continuation(label: 1, previous: [plan], state: state)
        precondition(exact > general && general > 0 && exact <= 0.6)
        precondition(tomorrow.context.contains(plan.aim.title) && tomorrow.context.contains("earlier follow-up"))
        precondition(tomorrow.continuation(label: -1, previous: [plan], state: state) == 0)
        precondition(tomorrow.continuation(label: 0, previous: [other], state: state) == 0)
        precondition(tomorrow.continuation(label: 0, previous: [plan] + Array(repeating: other, count: 24), state: state) == 0)
        let replacement = receipt(tomorrow, 1, state, .support)
        state.advance(ThoughtRecord.day, streets: streets)
        let next = ThoughtBrief(VillageDecision(state)!, state: state, previous: [plan, replacement])!
        precondition(next.continuation(label: 0, previous: [plan], state: state) < exact)
        precondition(next.continuation(label: 0, previous: [plan, replacement], state: state) == 0)
        state.advance(5 * ThoughtRecord.day, streets: streets)
        let late = ThoughtBrief(VillageDecision(state)!, state: state, previous: [plan])!
        precondition(late.continuation(label: 0, previous: [plan], state: state) == 0)
        precondition(!late.context.contains("earlier follow-up"))
        print("Personal plans survive a reload, guide matching options and expire after seven watched days")
    }

    static func rehearsal() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var menus = Set<String>()
        var total = 0, linked = 0, shared = 0, peak = 0, carried = 0
        for _ in 0..<(100 * 48) {
            state.advance(half, streets: streets)
            guard let menu = VillageDecision(state) else { continue }
            let previous = state.thoughts
            let brief = ThoughtBrief(menu, state: state, previous: previous)!
            let count = menu.alternatives(visit: nil).count
            precondition([brief.options.count, brief.actors.count, brief.partners.count, brief.evidence.count].allSatisfy { $0 == count })
            let bytes = ([brief.context] + brief.options).joined(separator: "\n").utf8.count
            peak = max(peak, bytes)
            precondition(bytes < 2000 && Set(brief.options).count == count)
            let privateActor = Set(brief.actors).count == 1
            if !privateActor {
                shared += 1
                precondition(brief.evidence.allSatisfy(\.isEmpty))
                precondition(!brief.context.contains("earlier follow-up"))
            }
            switch menu {
            case .tea(let r):
                menus.insert("tea")
                precondition(count == Invitation.guests.count && count == r.options.count)
            case .place: menus.insert("place")
            case .neighbours: menus.insert("encounter")
            case .morning: menus.insert("morning")
            case .lunch: menus.insert("lunch")
            }
            for i in brief.options.indices {
                let choice = ForecastChoice(label: i, visit: nil, preference: 0)
                let option = MindChoice.opportunities(menu, choice, in: state)[0]
                precondition(option.actor == brief.actors[i] && option.other == brief.partners[i])
                precondition(brief.options[i].contains(state.lineage.person(option.actor)!.name))
                if let id = option.other { precondition(brief.options[i].contains(state.lineage.person(id)!.name)) }
                let mind = state.minds.mind(option.actor)!
                for tick in brief.evidence[i] {
                    precondition(brief.context.contains("tick \(tick):"))
                    precondition(mind.memories.contains { $0.tick == tick &&
                        ($0.kind == .shortage || ($0.site != nil ? option.site == $0.site : option.other == $0.other)) })
                    linked += 1
                }
                precondition(receipt(brief, i, state, .learn).valid(in: state))
                let prior = brief.continuation(label: i, previous: previous, state: state)
                precondition((0...0.6).contains(prior))
                if prior > 0 { carried += 1 }
            }
            let i = total % count
            let record = receipt(brief, i, state, MindAim.allCases[total % MindAim.allCases.count])
            menu.project(ForecastChoice(label: i, visit: nil, preference: 0), into: &state)
            state.remember(record)
            precondition(state.valid && state.thoughts.last == record)
            if total.isMultiple(of: 20) {
                let data = try JSONEncoder().encode(state)
                let restored = try JSONDecoder().decode(VillageState.self, from: data)
                precondition(restored.valid && restored == state)
            }
            total += 1
        }
        precondition(menus.count == 5 && shared > 0 && linked > 0 && carried > 0 && state.thoughts.count == 24)
        print(total, "menus across five types,", shared, "shared,", linked, "linked citations,",
              carried, "follow-up matches, peak context plus options", peak, "bytes")
    }
}
