import Foundation

enum LearningTests {
    private static let streets = District([.market, .east])
    private static let half = NeighbourShift.midpoint

    static func run() throws {
        let start = VillageState(seed: 71, streets: streets)
        try counterfactual(start)
        testInference()
        testConsequences(start)
        try replay(start)
    }

    /// Two copies of one resident live through different experiences.
    /// Their birth traits, household, intention and menus stay identical.
    private static func counterfactual(_ state: VillageState) throws {
        let mind = state.minds.mind(0)!
        let initial = mind.traits
        var supported = SocialLedger(), short = supported
        var saved = Data()
        for step in 1...12 {
            let tick = step * half
            precondition(supported.learning.begin(tick, roster: state.lineage))
            precondition(short.learning.begin(tick, roster: state.lineage))
            supported.learning.record(.receive, for: mind, with: 3, growing: false)
            short.learning.record(.shortage, for: mind, with: nil, growing: false)
            if step == 1 {
                precondition(supported.adapted(mind) == initial && short.adapted(mind) == initial)
                saved = try JSONEncoder().encode(supported)
                supported = try JSONDecoder().decode(SocialLedger.self, from: saved)
            }
        }
        let helping = MindChoice.Opportunity(actor: 0, other: 1, aim: .support, portion: true)
        precondition(supported.adapted(mind).generosity == initial.generosity + 6)
        precondition(short.adapted(mind).caution == initial.caution + 4)
        precondition(supported.values(mind).preference(helping) > short.values(mind).preference(helping))
        precondition(supported.learning.history.last?.quality == .generosity)
        precondition(short.learning.history.last?.quality == .caution)
        precondition(supported.adapted(state.minds.mind(3)!) == state.minds.mind(3)!.traits)
        precondition(!short.learning.begin(12 * half, roster: state.lineage))
        supported.adaptive = false
        precondition(supported.adapted(mind) == initial)
        precondition(mind.traits == initial)

        var life = PersonalityDevelopment(0)
        for _ in 0..<1000 {
            _ = life.learn(.receive, mind: mind, partner: 2, at: half, growing: false)
            _ = life.learn(.shortage, mind: mind, partner: nil, at: half, growing: false)
        }
        precondition(life.valid(mind))
        let limit = min(100, initial.caution + 20)
        precondition(life.adapted(initial).caution == limit && life.adapted(initial).generosity == 90)
        _ = life.learn(.plenty, mind: mind, partner: nil, at: half, growing: false)
        precondition(life.adapted(initial).caution == limit - 1)
        _ = life.learn(.mentor, mind: mind, partner: 2, at: half, growing: true)
        precondition(life.adapted(initial).curiosity == initial.curiosity + 1)
        for id in [0, 1] {
            let mourner = state.minds.mind(id)!
            var personal = PersonalityDevelopment(id)
            let event = personal.learn(.loss, mind: mourner, partner: 2, at: half, growing: false)!
            precondition(event.after - event.before == (id == 0 ? 1 : -1))
        }
    }

    private static func testInference() {
        var ledger = SocialLedger()
        var bond = SocialTie(actor: 1, partner: 2, tick: half)
        bond.resentment = 30
        bond.trust = 40
        ledger.relationships.append(bond)
        let wary = ledger.inference(1, about: 2, at: half)
        let reverse = ledger.inference(2, about: 1, at: half)
        precondition(wary.affinity < 50 && wary.caution > 50 && wary.repair < 50)
        precondition(reverse.affinity == 50 && reverse.caution == 50)
        let distant = ledger.inference(1, about: 2, at: half + 7 * SocialLedger.day)
        precondition(distant.caution < wary.caution && distant.affinity > wary.affinity)
        ledger.relationships[0].resentment = 0
        ledger.relationships[0].loyalty = 40
        let friend = ledger.inference(1, about: 2, at: half)
        precondition(friend.repair > 50 && friend.affinity > 50)
    }

    /// A proposal has no learning effect. Collect a subsequent withdrawal
    /// at the next settlement and a two-sided reconciliation only once.
    private static func testConsequences(_ state: VillageState) {
        let pair = state.minds.residents.filter { $0.traits.loyalty < 100 }
        let a = pair[0].person, b = pair[1].person
        var ledger = SocialLedger()
        ledger.events.append(CommitmentEvent(id: 10, tick: half, actor: a, partner: b,
                                             kind: .tea, status: .proposed, due: nil))
        ledger.learnOutcomes(in: state, at: half)
        precondition(ledger.learning.profiles.isEmpty)
        ledger.events.append(CommitmentEvent(id: 10, tick: half, actor: a, partner: b,
                                             kind: .tea, status: .broken, due: nil, blocker: .withdrawal))
        ledger.learnOutcomes(in: state, at: 2 * half)
        precondition(ledger.learning.profiles.count == 2 && ledger.learning.history.isEmpty)
        let tick = 2 * half + 30
        ledger.turns.append(NegotiationTurn(id: 10, tick: tick, trigger: half, actor: b, partner: a,
            stance: .forgive, choices: [.forgive, .distance], blocker: .withdrawal,
            due: nil, street: nil, helper: nil, fee: 0, shortened: false))
        ledger.learnOutcomes(in: state, at: 3 * half)
        precondition(ledger.learning.history.count == 2)
        precondition(ledger.learning.history.allSatisfy { $0.reason == .repair && $0.after == $0.before + 1 })
        ledger.learnOutcomes(in: state, at: 4 * half)
        precondition(ledger.learning.history.count == 2)
    }

    private static func replay(_ start: VillageState) throws {
        var village = start
        village.setPace(.generations)
        var control = village, imagined = village
        control.useStage18Policy()
        imagined.advance(5 * SocialLedger.day, streets: streets, projecting: true)
        precondition(imagined.social.learning == LearningLedger())
        for _ in 1...30 {
            village.advance(SocialLedger.day, streets: streets)
            control.advance(SocialLedger.day, streets: streets)
            precondition(village.valid && control.valid)
            precondition(village.social.learning.valid(in: village))
            precondition(village.social.learning.settled == village.elapsed)
            let data = try JSONEncoder().encode(village)
            let restored = try JSONDecoder().decode(VillageState.self, from: data)
            precondition(restored == village && data.count <= VillageState.byteLimit)
            village = restored
        }
        precondition(control.social.learning == LearningLedger())
        let ledger = village.social.learning
        precondition(ledger.history.count == LearningLedger.limit)
        var duplicate = village.social
        duplicate.learnOutcomes(in: village, at: village.elapsed)
        precondition(duplicate.learning == ledger)
        var invalid = ledger
        invalid.history.removeFirst()
        invalid.history.append(LearningEvent(actor: 1, tick: village.elapsed, partner: 1, reason: .repair,
                                             quality: .loyalty, before: 50, after: 51))
        precondition(!invalid.valid(in: village))
        let bad = Data(#"{"actor":0,"steps":[1,2]}"#.utf8)
        let broken = try JSONDecoder().decode(PersonalityDevelopment.self, from: bad)
        precondition(!broken.valid(village.minds.mind(0)!))
        print("Learning verified through 30 watched days with", ledger.profiles.count, "living profiles.")
    }
}
