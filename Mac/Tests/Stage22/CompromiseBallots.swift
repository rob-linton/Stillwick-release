import Foundation

extension CompromiseTests {
    /// Choose real opening proposals until all four modifiers and each
    /// kind of question have been exercised with eligible residents.
    static func ballots() throws {
        var changes = Set<CouncilCondition>(), questions = Set<CouncilQuestion.Kind>()
        for seed in 71...102 {
            let elected = CompromiseFixture(seed: UInt64(seed))
            let sponsor = elected.council.seats[0].person
            let agenda = elected.menus().first { $0.0.id == sponsor.id }!.1
            for rule in agenda.choices where rule.policy != nil {
                var floor = elected
                floor.decide(rule, by: sponsor.id)
                floor.step()
                for asking in [CouncilChoice.askEvidence, .askCost, .askDissent] where !floor.menus(asking).isEmpty {
                    if questions.insert(asking.question!).inserted { try answers(floor, asking) }
                }
                floor.decide(.oppose)
                floor.step()
                for change in CouncilCondition.allCases where !floor.menus(change.choice).isEmpty {
                    if changes.insert(change).inserted { try amend(floor, change) }
                }
            }
            if changes.count == 4 && questions.count == 3 { break }
        }
        precondition(changes.count == 4 && questions.count == 3)
        print("Four counteroffers, independent consent, revised votes, refusal, expiry, evidence and abstention passed")
    }

    static func amend(_ floor: CompromiseFixture, _ change: CouncilCondition) throws {
        var test = floor
        let old = test.council.motion!
        let mover = test.decide(change.choice, model: true)
        let offer = test.council.motion!.amendment!
        precondition(offer.pending && offer.mover == mover && offer.opponents == old.opponents)
        precondition(offer.projection?.proposed.condition == change && offer.projection?.proposed.strained == 2)
        precondition(test.council.condition == nil && test.council.motion?.condition == nil)
        try test.restore()
        test.step()
        precondition(test.menus().count == 1 && test.menus(.support).isEmpty)
        var rejected = test
        rejected.decide(.refuseTerms, by: old.sponsor.id)
        precondition(rejected.council.motion?.opponents == old.opponents && rejected.council.motion?.condition == nil)
        precondition(rejected.council.motion?.amendment?.accepted == false)
        rejected.step()
        precondition(rejected.menus().allSatisfy { $0.1.alternative == nil })
        var expired = test
        while expired.town.elapsed < offer.deadline { expired.step() }
        precondition(expired.council.motion?.amendment?.decided == offer.deadline)
        precondition(expired.council.motion?.amendment?.accepted == nil && expired.menus(.acceptTerms).isEmpty)
        test.decide(.acceptTerms, by: old.sponsor.id)
        let revised = test.council.motion!
        precondition(revised.condition == change && revised.opponents.isEmpty && revised.supporters == [old.sponsor])
        precondition(revised.projection?.proposed.condition == change && test.council.condition == nil)
        var corrupt = test.council
        corrupt.motion?.talks?.amendment?.accepted = false
        precondition(!corrupt.valid(in: test.town))
        try test.restore()
        test.step()
        let objector = old.opponents.first!
        test.decide(.support, by: objector.id)
        precondition(test.council.motion?.reconsidered.isEmpty == true)
        test.step()
        test.decide(.support, by: mover.id)
        for _ in 0..<2 { test.step(); test.decide(.support) }
        test.step()
        let term = test.council.term!
        precondition(test.council.condition == change && term.condition == change && term.projection?.proposed.condition == change)
        precondition(term.reviewDay == test.council.today.day + 1 + change.days)
        while test.council.term != nil { test.step() }
        precondition(test.council.reviews.last?.term.condition == change && test.council.condition == nil)
        precondition(test.council.today.day == term.reviewDay)
        try test.restore()
    }

    static func answers(_ floor: CompromiseFixture, _ asking: CouncilChoice) throws {
        var test = floor
        let asker = test.decide(asking, model: true)
        precondition(test.council.motion?.supporters.count == 1 && test.council.motion?.awaiting.count == 1)
        try test.restore()
        test.step()
        precondition(test.council.issue(for: asker.id, in: test.town) == nil)
        if asking == .askDissent {
            var quiet = test
            let deadline = quiet.council.motion!.questions[0].deadline
            while quiet.town.elapsed < deadline { quiet.step() }
            let unanswered = quiet.council.motion!.questions.first!
            precondition(unanswered.answered == deadline && unanswered.witness == nil && unanswered.change == 0)
            quiet.decide(.wait, by: asker.id)
            precondition(quiet.council.motion?.questions[0].followUp == nil)
            quiet.step(2)
            quiet.decide(.support, by: asker.id)
            precondition(quiet.council.motion?.questions[0].followUp == .support)
            precondition(quiet.council.motion?.abstainers.isEmpty == true)
        }
        let witness = asking == .askDissent ? test.decide(.oppose) : test.council.motion!.sponsor
        test.step()
        let query = test.council.motion!.questions.first!
        precondition(query.witness == witness && query.reply != nil && query.answered == test.town.elapsed)
        let menu = test.council.issue(for: asker.id, in: test.town)!
        precondition(menu.choices == [.support, .oppose, .abstain, .wait])
        precondition(menu.context.contains(query.reply!))
        var corrupt = test.council
        corrupt.motion?.talks?.questions[0].followUp = .acceptTerms
        precondition(!corrupt.valid(in: test.town))
        test.decide(.abstain, by: asker.id)
        precondition(test.council.motion?.questions.first?.followUp == .abstain)
        precondition(test.council.motion?.abstainers == [asker])
        precondition(test.council.motion?.supporters.count == 1)
        try test.restore()
        test.step(2)
        precondition(test.council.issue(for: asker.id, in: test.town) == nil)
    }
}
