import CoreText

extension FeedChecks {
    /// Exercise validated menu choices with an injected follow-up. The
    /// gallery obtains its examples from a separate recorded model run.
    static func checkLocalPlans() {
        let streets = District([.market, .east])
        var state = VillageState(seed: 71, streets: streets)
        var trace = FeedTrace(), accepted = 0
        let half = NeighbourShift.midpoint
        for _ in 0..<(48 * 12) {
            var atBoundary = trace
            state.advance(half, streets: streets)
            let before = trace.read(state)
            guard let menu = VillageDecision(state),
                  let brief = ThoughtBrief(menu, state: state, previous: state.thoughts) else { continue }
            let aim = MindAim.allCases[accepted % MindAim.allCases.count]
            let record = ThoughtRecord(tick: state.elapsed, actor: brief.actors[0], partner: brief.partners[0],
                                       action: brief.options[0], evidence: brief.evidence[0], aim: aim,
                                       model: "Qwen3 8B", changed: accepted.isMultiple(of: 2))
            state.remember(record)
            precondition(state.thoughts.last == record && state.valid)
            let cards = trace.read(state)
            guard let row = cards.last else { preconditionFailure("Missing accepted plan") }
            precondition(row.source == .plan && row.tick == record.tick)
            precondition(row.text.contains(record.action) && row.text.contains("Follow-up") && row.text.contains(aim.title))
            precondition(cards.count <= 2 && cards.filter { $0.tick == row.tick }.count == 1)
            precondition(cards == Array((before.filter { $0.tick < row.tick } + [row]).suffix(2)))
            precondition(atBoundary.read(state) == cards)
            // Both another display and a duplicate relay read the same pair.
            state.remember(record)
            precondition(trace.read(state) == cards)
            var reopened = FeedTrace()
            precondition(reopened.read(state).last == row)
            let lines = FeedDrawing.lines(row.text)
            precondition((2...3).contains(lines.count))
            precondition(lines.allSatisfy { CTLineGetTypographicBounds($0, nil, nil, nil) <= FeedDrawing.lineWidth + 1 })
            accepted += 1
            if accepted > ThoughtRecord.limit { break }
        }
        precondition(accepted > ThoughtRecord.limit)
        print("Same-revision plan, duplicate, reopen and bounded history passed for", accepted, "records")
    }
}
