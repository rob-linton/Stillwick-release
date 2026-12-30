import AppKit

extension NeighbourReview {
    /// Reproduce day two of the private relay test, including the actual
    /// decision. Only the isolated renderer bypasses the real idle guard.
    static func socialVillage(_ first: Int, _ streets: District, ranked: Bool) -> VillageState {
        var state = VillageState(seed: 71, streets: streets)
        let selection = 43200 + 22500
        if ranked && first >= selection {
            state.advance(selection, streets: streets)
            let request = TeaRequest(state)!
            let scores = request.options.map(TeaRanker.score)
            let label = scores.firstIndex(of: scores.max()!)!
            precondition(scores.filter({ $0 == scores[label] }).count == 1)
            var agent = VillageAgent(state, streets: streets)
            agent.start(0, streets: streets)
            precondition(agent.accept(request, label: label))
            state = agent.state
        }
        state.advance(first-state.elapsed, streets: streets)
        return state
    }

    static func socialShots(_ streets: District) {
        for (key, hour, person) in [("walk",12,Neighbour.elder), ("lesson",14,.baker),
                                    ("tea",19,.tea), ("gift",20,.elder)] {
            let start = 43200 + (hour-6)*1800 + 420
            let state = socialVillage(start, streets, ranked: true)
            let host = NeighbourPlan(state).bookings.first { $0.person == person }!
            let lane = host.site.lane, foot = host.target
            let size = StreetJourney.size(for: lane.panel)
            let zoom: CGFloat = lane.panel == .market ? 2 : 1
            let offset: CGFloat = key == "lesson" ? 0.44 : key == "tea" ? 0.375 : 0.25
            let x = (foot.x - lane.approach*foot.height*offset) * zoom
            let y = (foot.y - foot.height*0.47) * zoom
            let left = max(0, min(Int(size.width*zoom)-960, Int(x)-480))
            let top = max(0, min(Int(size.height*zoom)-540, Int(y)-270))
            print(key, lane.panel.rawValue, start, left/2*2, top/2*2, MarketAmbience.level(at: start+480))
        }
    }
}
