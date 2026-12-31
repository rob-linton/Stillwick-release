import Foundation

/// Fixed replies exercise the resident logic independently of a model,
/// the real village and power admission.
@main
enum ResidentTests {
    static let half = NeighbourShift.midpoint
    static let streets = District([.market, .east])
    static let local = "Qwen3 14B"

    static func main() throws {
        try admission()
        try exchange()
        try night()
        try midnight()
        try exercise(days: CommandLine.arguments.contains("--long") ? 500 : 8)
    }

    static func exercise(days: Int) throws {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var counts = [CognitionKind: Int]()
        var personal = [Int: Int]()
        var peakQueue = 0, peakPrompt = 0, peakRecord = 0, peakBanner = 0
        var total = 0, windows = 0
        state.advance(10, streets: streets)
        for i in 0..<(48 * days) {
            if i > 0 { state.advance(half, streets: streets) }
            if state.date.minute == 30 && [0, 5, 6, 9, 11, 14, 17, 18].contains(state.date.hour) { continue }
            windows += 1
            let queue = CognitionOpportunity.candidates(in: state)
            guard let first = queue.first else { continue }
            peakQueue = max(peakQueue, queue.count)
            precondition(Set(queue.map(\.actor)).count == queue.count)
            precondition(zip(queue, queue.dropFirst()).allSatisfy { $0.priority >= $1.priority })
            precondition(queue.allSatisfy {
                (2...9).contains($0.options.count) && Set($0.options).count == $0.options.count &&
                    state.lineage.person($0.actor)?.stage(on: state.lineage.day) != .infant
            })
            peakPrompt = max(peakPrompt, first.context.utf8.count)
            let choice = total % first.options.count
            let receipt = first.makeRecord(in: state, choice: choice, aim: .connect, model: local)!
            peakRecord = max(peakRecord, try JSONEncoder().encode(receipt).count)
            peakBanner = max(peakBanner, receipt.text(in: state.lineage)!.count)
            personal[first.actor, default: 0] += 1
            counts[first.kind, default: 0] += 1
            total += 1
            precondition(receipt.wireValid && receipt.tick == state.elapsed, "Wire failure at slot \(i)")
            precondition(state.applyReflection(receipt) && state.valid, "Invalid state at slot \(i)")
        }
        print("Resident requests \(total)/\(windows) from \(personal.count) residents over \(days) days")
        print(CognitionKind.allCases.map { "\($0.rawValue) \(counts[$0] ?? 0)" }.joined(separator: ", "))
        print("Maxima for queue, context bytes, record bytes and banner characters", peakQueue, peakPrompt, peakRecord, peakBanner)
        precondition(state.reflections.count == CognitionRecord.limit && counts[.reply] != nil && counts[.consolidation] != nil)
        precondition(personal.count >= 18 && total * 5 >= windows * 4)
        precondition(peakQueue <= 24 && peakRecord <= 768 && peakBanner <= 80)
        let saved = try JSONEncoder().encode(state)
        let copy = try JSONDecoder().decode(VillageState.self, from: saved)
        precondition(saved.count < VillageState.byteLimit && state == copy && copy.valid)
        print("Reopened \(saved.count) bytes at family date \(state.lineage.day)")
    }

    /// Perform the same JSON round trip as loading a snapshot. This
    /// permits controlled changes without a public mutation API for minds.
    static func edited(_ state: VillageState, _ edit: (inout [String: Any]) throws -> Void) throws -> VillageState {
        let original = try JSONEncoder().encode(state)
        var object = try JSONSerialization.jsonObject(with: original) as! [String: Any]
        try edit(&object)
        return try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: object))
    }

    static func withMinds(_ state: VillageState, _ edit: (inout ResidentMind) -> Void) throws -> VillageState {
        var minds = state.minds
        for i in minds.residents.indices { edit(&minds.residents[i]) }
        let updated = try edited(state) {
            $0["minds"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(minds))
        }
        precondition(updated.valid)
        return updated
    }

    static func admission() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(half - 30, streets: streets)
        let old = try edited(state) { $0["schema"] = 10; $0["reflections"] = nil }
        precondition(old.valid && old == state && old.schema == VillageState.currentSchema)
        do {
            _ = try edited(state) { $0["reflections"] = nil }
            preconditionFailure("Missing schema 11 history")
        } catch is DecodingError {}
        let first = CognitionOpportunity.candidates(in: old).first!
        func build(_ state: VillageState, choice: Int = 0, model: String = local) -> CognitionRecord? {
            first.makeRecord(in: state, choice: choice, aim: .connect, model: model)
        }
        precondition(build(state, choice: -1) == nil && build(state, choice: first.options.count) == nil)
        precondition(build(state, model: "Other") == nil)
        let record = build(state)!
        var foreign = VillageState(seed: 71, streets: streets)
        precondition(!foreign.applyReflection(record))
        foreign.advance(state.elapsed, streets: streets)
        precondition(build(foreign) == nil && !foreign.applyReflection(record))
        let changed = try withMinds(old) { if $0.person == first.actor { $0.emotions.worry = 98 } }
        precondition(build(changed) == nil)
        precondition(state.applyReflection(record) && !state.applyReflection(record) && state.valid)
        precondition(CognitionOpportunity.candidates(in: state).isEmpty)
        for (key, value) in ["t": Int.max, "a": -1, "p": record.actor, "m": "Other", "k": "tomorrow"] as [String: Any] {
            let broken = try edited(state) { object in
                var list = object["reflections"] as! [[String: Any]]
                list[0][key] = value
                object["reflections"] = list
            }
            precondition(!broken.valid && !broken.reflections[0].wireValid)
        }
        let duplicate = try edited(state) { object in
            let list = object["reflections"] as! [[String: Any]]
            object["reflections"] = list + list
        }
        precondition(!duplicate.valid)
        var reader = old, expired = old
        reader.advance(120, streets: streets)
        state.advance(120, streets: streets)
        expired.advance(121, streets: streets)
        precondition(build(reader) == nil && reader.applyReflection(record) && state == reader)
        precondition(!expired.applyReflection(record))
        print("Upgraded schema 10, rejected foreign, stale and corrupt records, replayed across a half hour")
    }

    static func exchange() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(24 * half, streets: streets)
        let sender = state.lineage.holder(.tea)!.id, receiver = state.lineage.holder(.baker)!.id
        let tick = state.elapsed, day = state.lineage.day
        state = try withMinds(state) { mind in
            guard mind.person == sender || mind.person == receiver else { return }
            let gave = mind.person == sender
            mind.memories.removeAll()
            _ = mind.observe(gave ? .gave : .received, with: gave ? receiver : sender, day: day, tick: tick)
            mind.memories[0].strength = 100
        }
        let opening = CognitionOpportunity.candidates(in: state).first { $0.actor == sender }!
        precondition(opening.kind == .exchange && opening.partner == receiver)
        let altered = try withMinds(state) { if $0.person != sender { $0.emotions.grief = 77 } }
        let same = CognitionOpportunity.candidates(in: altered).first { $0.actor == sender }
        precondition(same == opening)
        let initial = opening.makeRecord(in: state, choice: 0, aim: .connect, model: local)!
        let before = state
        precondition(state.applyReflection(initial))
        precondition(state.minds == before.minds && state.homes == before.homes && state.life == before.life)
        state.advance(half, streets: streets)
        let response = CognitionOpportunity.candidates(in: state).first!
        precondition(response.actor == receiver && response.kind == .reply && response.partner == sender)
        precondition(response.context.contains(initial.stance.phrase) && response.context.contains("Received help"))
        let hidden = try withMinds(state) { if $0.person == receiver { $0.memories.removeAll() } }
        precondition(response.makeRecord(in: hidden, choice: 0, aim: .connect, model: local) == nil)
        let welcome = response.makeRecord(in: state, choice: 0, aim: .connect, model: local)!
        let decline = response.makeRecord(in: state, choice: response.options.count - 1, aim: .connect, model: local)!
        var yes = state, no = state, unwitnessed = hidden
        precondition(!unwitnessed.applyReflection(welcome))
        precondition(yes.applyReflection(welcome) && no.applyReflection(decline))
        precondition(yes.minds == no.minds && yes.homes == no.homes && yes.life == no.life)
        let menu = VillageDecision(state)!
        let brief = ThoughtBrief(menu, state: yes, previous: [])!
        precondition(brief.context.contains("Your recent preference") && brief.context.contains(initial.stance.phrase))
        precondition(brief.context == ThoughtBrief(menu, state: no, previous: [])?.context)
        let forgotten = try withMinds(state) { if $0.person == sender { $0.memories.removeAll() } }
        let reminder = ThoughtBrief(menu, state: forgotten, previous: [])!
        precondition(reminder.context.contains("Your recent priority") && !reminder.context.contains(initial.stance.phrase))
        let offered = ForecastChoice(label: 0, visit: nil, preference: 0)
        let other = ForecastChoice(label: 1, visit: nil, preference: 0)
        precondition(MindChoice.adjustment(menu, offered, in: yes) > MindChoice.adjustment(menu, offered, in: no))
        precondition(MindChoice.adjustment(menu, other, in: yes) == MindChoice.adjustment(menu, other, in: no))
        let action = MindChoice.Opportunity(actor: sender, other: receiver, aim: .connect)
        precondition(MemoryConsolidation.adjustment(action, in: before) == 0)
        no.advance(2 * ThoughtRecord.day, streets: streets)
        precondition(MemoryConsolidation.adjustment(action, in: no) == 0)
        precondition(ThoughtBrief(VillageDecision(no)!, state: no, previous: [])?.context.contains("Your recent") == false)
        print("Each side required firsthand evidence. The reply changed the matching tea score only")
    }

    static func night() throws {
        var base = VillageState(seed: 71, streets: streets)
        base.advance(26 * half, streets: streets)
        let sender = base.lineage.holder(.tea)!.id, receiver = base.lineage.holder(.baker)!.id
        for experience in [MindExperience.rivalry, .received] {
            let state = try withMinds(base) { mind in
                guard mind.person == sender else { return }
                mind.memories.removeAll()
                _ = mind.observe(experience, with: receiver, day: base.lineage.day, tick: 25 * half)
            }
            let event = CognitionOpportunity.candidates(in: state).first { $0.actor == sender }!
            precondition(event.kind == .consolidation)
            var held = state, released = state
            precondition(held.applyReflection(event.makeRecord(in: state, choice: 0, aim: .connect, model: local)!))
            precondition(released.applyReflection(event.makeRecord(in: state, choice: 1, aim: .connect, model: local)!))
            let action = MindChoice.Opportunity(actor: sender, other: receiver, aim: .connect)
            let stronger = MemoryConsolidation.adjustment(action, in: held)
            let weaker = MemoryConsolidation.adjustment(action, in: released)
            precondition(experience == .rivalry ? stronger < weaker : stronger > weaker)
            held.advance(10 * half, streets: streets)
            precondition(held.date.hour == 0 && !CognitionOpportunity.candidates(in: held).contains { $0.actor == sender })
            precondition(held.valid)
        }
        print("A night spans midnight. Recalling help and rivalry had opposite effects")
    }

    /// Family losses and abandoned letters enter memory during midnight
    /// reconciliation. A resident who slept through the change can decide
    /// how to respond at dawn without needing an active night session.
    static func midnight() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(46 * half, streets: streets)
        let actor = state.lineage.people.first { person in
            person.stage(on: state.lineage.day).grown && state.homes.account(for: person.id)?.need == 0
        }!.id
        let other = state.lineage.people.first { $0.id != actor }!.id
        for experience in [MindExperience.setback, .loss] {
            var morning = try withMinds(state) { mind in
                guard mind.person == actor else { return }
                mind.memories.removeAll()
                _ = mind.observe(experience, with: other, day: state.lineage.day, tick: 36 * half)
            }
            let event = CognitionOpportunity.candidates(in: morning).first { $0.actor == actor }!
            precondition(event.kind == (experience == .loss ? .loss : .setback))
            let record = event.makeRecord(in: morning, choice: 0, aim: .learn, model: local)!
            precondition(record.partner == nil && morning.applyReflection(record))
            morning.advance(half, streets: streets)
            precondition(!CognitionOpportunity.candidates(in: morning).contains {
                $0.actor == actor && $0.kind == event.kind
            })
        }
    }
}
