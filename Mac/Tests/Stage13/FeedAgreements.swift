/// A repeatable visual fixture for the journal and the street review.
/// Pick from real menus without a model. The owner still decides which
/// offers can be admitted, when a shift has priority and who can deliver.
enum FeedAgreements {
    static let streets = District(StreetPanel.allCases)

    static func scene(delivery: Bool, brief: Bool = false, watch: (VillageState) -> Void = { _ in }) -> VillageState {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        let half = NeighbourShift.midpoint
        let order: [CognitionStance] = [.requestFee, .payFee, .agree, .delegate, .acceptTask,
                                        brief ? .shorten : .relocate, .reschedule,
                                        .apologise, .forgive, .welcome, delivery ? .offer : .invite]
        for _ in 0..<(48 * 60) {
            watch(state)
            if let scene = state.familyScene.first, scene.start == state.elapsed,
               let promise = state.social.appointment(at: state.elapsed + half),
               scene.cooperation == (delivery ? .delivery : .rearranged),
               delivery ? promise.fee == 1 : scene.story == (brief ? .wave : .tea) {
                precondition(state.valid)
                return state
            }
            for _ in 0..<CognitionRecord.maximumPerSlot {
                let choices = CognitionOpportunity.candidates(in: state)
                let next = choices.first { $0.kind == .negotiation } ??
                    choices.first { $0.kind == .response || $0.kind == .reply } ??
                    choices.first { $0.kind == .initiative || $0.kind == .exchange }
                guard let next else { break }
                let option = order.lazy.compactMap { next.options.firstIndex(of: $0.phrase) }.first ?? 0
                let row = next.makeRecord(in: state, choice: option, aim: delivery ? .support : .connect, model: "Qwen3 14B")!
                precondition(state.applyReflection(row))
                watch(state)
                state.advance(CognitionRecord.spacing, streets: streets)
            }
            state.advance(half - state.elapsed % half, streets: streets)
        }
        preconditionFailure("Expected an approved change of arrangement")
    }
}
