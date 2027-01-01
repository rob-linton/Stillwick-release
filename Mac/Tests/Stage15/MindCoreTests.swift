import Foundation

@main
enum MindCoreTests {
    static let seed: UInt64 = 71
    static let half = NeighbourShift.midpoint

    static func main() throws {
        let line = Lineage(seed: seed)
        cognition(line)
        practice()
        rejection(line)
        try generations()
    }

    static func cognition(_ line: Lineage) {
        let opening = VillageMinds(lineage: line, seed: seed)
        precondition(opening.residents.allSatisfy { $0.memories.isEmpty && $0.beliefs.isEmpty })
        precondition(opening.residents[0].traits != opening.residents[1].traits)
        precondition(opening == VillageMinds(lineage: line, seed: seed))
        var experiencer = opening.residents[0]
        let traits = experiencer.traits
        let first = experiencer.observe(.received, with: 1, day: 0, tick: half)
        precondition(first?.kind == .trust && first!.after > first!.before)
        let initial = experiencer.belief(about: 1)!
        precondition(initial.error == 48 && initial.need < 50)
        let intensity = experiencer.memories[0].strength
        _ = experiencer.observe(.received, with: 1, day: 0, tick: 2 * half)
        precondition(experiencer.memories.count == 1 && experiencer.memories.first?.count == 2)
        precondition(experiencer.memories[0].strength > intensity)
        let prior = experiencer.belief(about: 1)!
        _ = experiencer.observe(.rivalry, with: 1, day: 0, tick: 3 * half)
        let revised = experiencer.belief(about: 1)!
        precondition(revised.error < 0 && revised.trust < prior.trust && revised.confidence < prior.confidence)
        precondition(experiencer.emotions.frustration > 0)
        _ = experiencer.observe(.promise, with: 2, day: 0, tick: 4 * half)
        _ = experiencer.observe(.setback, with: 2, day: 0, tick: 5 * half)
        precondition(experiencer.belief(about: 2) == nil)
        let home = HouseholdEconomy(lineage: line, tick: 0).account(for: experiencer.person)!
        _ = experiencer.observe(.company, with: 3, day: 0, tick: 6 * half)
        for day in 1...8 { _ = experiencer.reflect(day: day, tick: day * 48 * half, home: home, plans: []) }
        precondition(!experiencer.memories.contains { $0.kind == .company })
        precondition(experiencer.memories.contains { $0.kind == .received && $0.confidence < 100 })
        precondition(experiencer.traits == traits && experiencer.reflections == 8)
        for day in 9...85 { _ = experiencer.reflect(day: day, tick: day * 48 * half, home: home, plans: []) }
        precondition(experiencer.memories.isEmpty && experiencer.beliefs.isEmpty)

        experiencer.intention = MindIntention(kind: .connect, since: 85, target: 2)
        for day in 86...89 {
            _ = experiencer.observe(.company, with: 2, day: day, tick: day * 48 * half)
            let update = experiencer.reflect(day: day, tick: (day * 48 + 1) * half, home: home, plans: [])
            precondition(update?.kind == .progress && update!.after == (day - 85) * 25)
        }
        let switchAim = experiencer.reflect(day: 90, tick: 90 * 48 * half, home: home, plans: [])
        precondition(switchAim?.kind == .intention && experiencer.intention.kind != .connect)
        var caregiver = opening.residents[0]
        caregiver.intention = MindIntention(kind: .support, since: 0, target: 1)
        _ = caregiver.observe(.fulfilled, with: 1, day: 0, tick: 4 * half, purpose: AmbitionKind.care.mindAim)
        _ = caregiver.reflect(day: 0, tick: 35 * half, home: home, plans: [])
        precondition(caregiver.intention.progress == 25 && AmbitionKind.care.partnerAim != .support)
        var builder = opening.residents[0]
        builder.intention = MindIntention(kind: .create, since: 0)
        _ = builder.observe(.place, with: nil, day: 0, tick: 5 * half, site: 0, purpose: .connect)
        _ = builder.reflect(day: 0, tick: 35 * half, home: home, plans: [])
        precondition(builder.intention.progress == 0)
        print("Evidence, prediction error, reinforcement, forgetting, night reflection and intention progress passed")
    }

    static func practice() {
        var record = PracticalMemory()
        let bench = MindChoice.Opportunity(actor: 1, other: 2, aim: .create, project: .bench)
        let site = MindChoice.Opportunity(actor: 1, other: nil, aim: .connect, site: 0)
        precondition(record.value(bench, loneliness: 0) == 0)
        record.finish(.bench, succeeded: false)
        precondition(record.value(bench, loneliness: 0) < 0)
        for _ in 0..<80 { record.finish(.bench, succeeded: true) }
        precondition(record.value(bench, loneliness: 0) > 0 && record.valid)
        precondition(record.value(site, loneliness: 100) == 0)
        record.visit(0, together: true)
        precondition(record.value(site, loneliness: 100) > 0 && record.value(site, loneliness: 0) == 0)
        record.visit(0, together: false)
        precondition(record.value(site, loneliness: 100) == 0 && record.valid)
        record.visit(-1, together: true)
        precondition(!record.valid)
    }

    static func rejection(_ line: Lineage) {
        let base = VillageMinds(lineage: line, seed: seed)
        precondition(base.valid(lineage: line, tick: 0, seed: seed))
        func reject(_ change: (inout VillageMinds) -> Void) {
            var test = base
            change(&test)
            precondition(!test.valid(lineage: line, tick: 0, seed: seed))
        }
        reject { $0.residents.removeLast() }
        reject { $0.residents[0] = $0.residents[1] }
        reject { $0.residents[0].emotions.grief = Int.min }
        reject { $0.residents[0].intention.target = $0.residents[0].person }
        reject { $0.residents[0].reflections = Int.max }
        reject { _ = $0.residents[0].observe(.gave, with: 1, day: 0, tick: half) }
        reject { $0.residents[0].beliefs.append(MindBelief(other: 1, day: 0, confidence: 1, error: 101, count: 1)) }
        reject { $0.changes.append(MindChange(tick: 0, person: 2, other: 4, kind: .trust, before: 50, after: 51)) }
    }

    static func generations() throws {
        let district = District([.market, .east])
        var state = VillageState(seed: seed, streets: district)
        state.setPace(.generations)
        var kinds = Set<MindExperience>()
        var revised = 0, losses = 0, births = 0, peak = 0, gifts = 0
        var twin = state
        for step in 1...(48 * 180) {
            let prior = state
            state.advance(half, streets: district)
            twin.advance(1, streets: district)
            twin.advance(half - 1, streets: district)
            precondition(state.minds == twin.minds && state.valid)
            if let update = state.minds.changes.last, update.tick == state.elapsed {
                precondition(update.text(in: state.lineage)!.utf8.count <= 96)
                if update.kind == .intention { revised += 1 }
            }
            if let gift = state.homes.transfers.last, gift.tick == state.elapsed, gift.kind == .gift {
                let witnesses = state.minds.residents.filter { person in
                    person.memories.contains { $0.tick == gift.tick && $0.kind == .received && $0.other == gift.from }
                }
                precondition(witnesses.map(\.person) == [gift.to])
                gifts += 1
            }
            if state.date.hour == 0 && state.date.minute == 0 {
                for resident in state.minds.residents {
                    if let priorMind = prior.minds.mind(resident.person) {
                        precondition(resident.traits == priorMind.traits)
                    } else {
                        births += 1
                        precondition(resident.beliefs.isEmpty && resident.reflections == 0)
                    }
                    if resident.memories.contains(where: { $0.kind == .loss && $0.tick == state.elapsed }) {
                        losses += 1
                        precondition(resident.emotions.grief > 0)
                    }
                }
            }
            if step.isMultiple(of: 48) {
                for profile in state.minds.residents { kinds.formUnion(profile.memories.map(\.kind)) }
                let bytes = try JSONEncoder().encode(state)
                peak = max(peak, bytes.count)
                twin = try JSONDecoder().decode(VillageState.self, from: bytes)
                precondition(state == twin && bytes.count < VillageState.byteLimit)
            }
        }
        precondition(revised > 0 && gifts > 0 && losses > 0 && births > 0)
        precondition(kinds.isSuperset(of: [.received, .gave, .company, .promise, .fulfilled, .loss, .lesson, .place]))
        print("180 watched days", state.lineage.day, "family days,", births, "new residents,", losses,
              "mourning memories,", gifts, "witnessed gifts,", revised, "reported intentions,", kinds.count,
              "memory types, peak", peak, "bytes")
    }
}
