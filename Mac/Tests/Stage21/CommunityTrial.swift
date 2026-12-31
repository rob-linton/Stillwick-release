import Foundation

extension CommunityGallery {
    /// A recorded worker run and its follow-up play on an isolated copy.
    /// Only render the review if the residents actually adopted a rule.
    func trial(at url: URL) throws {
        let state = try JSONDecoder().decode(VillageState.self, from: Data(contentsOf: url))
        precondition(state.valid)
        let record = state.reflections.last { $0.kind == .council && $0.policyEvidence != nil }
            ?? state.reflections.last { $0.kind == .council }
        guard let record, let event = JournalBook(state, archive: nil).councilDecision(record) else {
            preconditionFailure("The trial needs a retained council decision")
        }
        render(state, bookmark: .init(page: .minutes, tick: record.tick, motion: event.id),
               name: "LocalTrial")
        if let rule = state.council.motion?.projection?.proposed.policy ??
                state.council.term?.projection?.proposed.policy ??
                state.council.reviews.last(where: { $0.term.projection != nil })?.term.policy {
            render(state, bookmark: .init(page: .policies, policy: rule), name: "LocalPolicy")
        }

        var follow = state
        let streets = state.neighbourhood.district
        for _ in 0..<(6 * 48) {
            follow.advance(NeighbourShift.midpoint, streets: streets)
            precondition(follow.valid)
            guard let review = follow.council.reviews.last, review.tick > state.elapsed,
                  let forecast = review.term.projection else { continue }
            let restored = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(follow))
            precondition(restored == follow && restored.valid)
            print("Review of", review.term.policy.title, forecast.summary)
            render(restored, bookmark: .init(page: .policies, policy: review.term.policy), name: "LocalReview")
            break
        }
    }
}
