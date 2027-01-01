import Foundation

extension InquiryTests {
    static func branches() throws {
        var test = InquiryFixture()
        var projection = test.council
        projection.simulate(.emergency)
        projection.advance(test.town.elapsed + half, in: test.town)
        precondition(projection.inquiries == test.council.inquiries && !projection.valid(in: test.town))
        let reporter = test.decide(.openInquiry)
        test.step()
        var expired = test
        expired.step(3 * 48 + 1)
        precondition(expired.council.inquiries?.closed.last?.phase == .dismissed && expired.council.term == nil)
        var refused = test
        refused.decide(.declineInquiry)
        precondition(refused.council.inquiries?.active == nil && refused.council.inquiries?.closed.last?.phase == .dismissed)
        let appointer = test.decide(.endorseInquiry)
        let lead = test.council.inquiries!.active!.investigator!
        precondition(lead != reporter && lead != appointer)
        try test.restore()
        test.waitFor(.extendInquiry)
        let initial = test.council.inquiries!.active!
        let evidence = test.council.inquiries!.events
        precondition(evidence.map(\.kind) == [.request, .opening, .inspection, .archive, .assessment])
        precondition(![reporter, appointer, lead, evidence[2].peer].contains(initial.witness))
        precondition(test.menu(.extendInquiry)!.1.context.contains(evidence[3].note))
        var corrupt = test.council
        corrupt.inquiries?.active?.sources = 99
        precondition(!corrupt.valid(in: test.town))
        corrupt = test.council
        corrupt.inquiries?.active?.investigator = reporter
        precondition(!corrupt.valid(in: test.town))
        corrupt = test.council
        corrupt.inquiries?.active?.law = initial.id + 1
        precondition(!corrupt.valid(in: test.town))
        var noChange = test
        noChange.decide(.clearRecord)
        noChange.step(48)
        precondition(noChange.council.inquiries?.closed.last?.id == initial.id &&
                     noChange.council.inquiries?.closed.last?.law == nil && noChange.council.term == nil)
        test.decide(.extendInquiry)
        try test.restore()
        test.waitFor(.recommendRemedy)
        precondition(test.menu(.extendInquiry) == nil)
        let second = test.council.inquiries!.active!
        precondition(initial.witness != second.witness && second.extended)
        test.decide(.recommendRemedy)
        try test.restore()
        for _ in 0..<48 where test.council.inquiries?.active?.phase != .listed { test.step() }
        precondition(test.council.inquiries?.active?.phase == .listed && test.council.term == nil)
        let option = CouncilChoice(rawValue: second.policy.rawValue)!
        test.decide(option)
        let id = test.council.motion!.id
        precondition(test.council.inquiries?.active?.law == id && test.council.term == nil)
        var lost = test
        for _ in 0..<4 {
            lost.step()
            lost.decide(.oppose)
        }
        lost.step(2)
        precondition(lost.council.inquiries?.closed.last?.phase == .dismissed &&
                     lost.council.inquiries?.closed.last?.succeeded == nil && lost.council.term == nil)
        let points = [PolicyArgument.food, .food, .access]
        for (index, point) in points.enumerated() {
            test.step()
            test.decide(.support, citing: point)
            let ballot = test.council.motion!
            precondition(test.council.independentClaims(ballot.supporters, on: ballot) == (index < 2 ? 1 : 2))
        }
        test.step()
        test.decide(.oppose)
        test.step(2)
        precondition(test.council.term?.id == id && test.council.inquiries?.active?.phase == .trial)
        try test.restore()
        for _ in 0..<240 where test.council.inquiries?.active != nil { test.step() }
        let ledger = test.council.inquiries!
        let review = test.council.reviews.last!
        precondition(ledger.closed.last?.law == id && ledger.closed.last?.succeeded == review.success)
        precondition(ledger.closed.last?.result == review.outcome && ledger.events.last?.kind == .lesson)
        precondition(ledger.expertise.count == 5 && ledger.expertise.allSatisfy { $0.total == 1 })
        var repeated = ledger
        repeated.learn(review, in: test.council, line: test.town.lineage.people)
        precondition(repeated == ledger)
        // A public review and its summary must not count twice.
        var archive = InquiryLedger()
        var file = PublicInquiry(id: id + 1, opened: test.town.elapsed, reporter: reporter,
                                 subject: initial.subject, policy: initial.policy, before: initial.before,
                                 phase: .inspected, updated: test.town.elapsed, investigator: lead, sources: 2)
        archive.consult(&file, at: test.town.elapsed + half, in: test.council)
        precondition(file.sources == 3 && file.repeated == 1)
        var early = InquiryLedger()
        let ended = CouncilReview(term: review.term, tick: review.term.started + half, outcome: "Ended early.", success: false)
        early.learn(ended, in: test.council, line: test.town.lineage.people)
        precondition(early.expertise.isEmpty)
        var skill = EarnedExpertise(lead)
        skill.learn(.access, correct: true, revised: true)
        skill.learn(.food, correct: false, revised: true)
        precondition(skill.score(.access) > 50 && skill.score(.food) < 50 && skill.score(.distribution) == 50)
        precondition(skill.corrections == 1 && skill.valid)
        print("Inquiry choices, stale replies, witnesses, independent citations, vote, review and expertise passed")
    }
}
