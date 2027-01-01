extension ReviewTests {
    static func incompleteTrial(_ state: VillageState) {
        let speaker = PlacePerson(state.lineage.people[0])
        var council = VillageCouncil(mode: .research)
        let term = CouncilTerm(policy: .thrift, sponsor: speaker, started: half, reviewDay: 4,
                               supporters: [speaker], opponents: [], target: 1, id: 1, hasModel: false)
        var facts = ResearchLedger()
        facts.people = [ResearchProfile(resident: speaker)]
        facts.predict(term, in: council)
        let untested = facts.estimates
        precondition(untested.count == 1 && untested[0].expected)
        let repeal = CouncilReview(term: term, tick: 2 * half, outcome: "Repealed", success: false)
        facts.assess(repeal, at: repeal.tick, in: council)
        precondition(facts.estimates.isEmpty && facts.judgements.isEmpty && facts.lessons[0].early)
        precondition(facts.records(for: term.policy).isEmpty && facts.people[0].attempts == 0)
        council.reviews.append(repeal)
        facts.predict(term, in: council)
        precondition(facts.estimates == untested)
        let missed = CouncilReview(term: term, tick: 5 * 48 * half, outcome: "Missed", success: false)
        facts.assess(missed, at: missed.tick, in: council)
        precondition(facts.judgements.count == 1 && !facts.judgements[0].correct)
        precondition(facts.people[0].confidence < untested[0].confidence)
        council.reviews.append(missed)
        facts.predict(term, in: council)
        precondition(!facts.estimates[0].expected && facts.estimates[0].supported)
        facts.errors.append(.init(tick: half, policy: .thrift, days: 3, closed: -12, jobs: 0))
        precondition(facts.correction(.thrift, days: 3) == -4 && facts.correction(.thrift, days: 7) == 0)
        precondition(facts.correction(.maintenance, days: 3) == 0)
    }
}
