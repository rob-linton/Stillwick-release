import Foundation

/// Probe the same five-way choices as the live worker without its idle
/// guard. Keep the owner's accepted labels fixed across projection and
/// restore. This measures behaviour, not whether viewers prefer a choice.
enum VisitTests {
    static func compare() throws {
        let streets = District(StreetPanel.allCases)
        var state = VillageState(seed: 8, streets: streets)
        state.setPace(.generations)
        var offered = 0, chosen = 0, different = 0, grief = 0
        var activities = Set<FamilyOccasion>()
        state.advance(12 * 1800 + 900, streets: streets)
        for _ in 0..<512 {
            let request = TeaRequest(state)!
            var rules = state
            rules.advance(2700, streets: streets)
            precondition(rules.valid && rules.date.hour == 20)
            if let tea = TeaWorker.rank(request.options) {
                offered += 1
                let visit = TeaWorker.rank(request.visits.map(\.input))
                guard let answer = request.invitation(label: tea, visit: visit), let token = answer.signal else {
                    preconditionFailure("Incomplete decision")
                }
                let message = SceneSignal(.ack, object: "\(UUID().uuidString).\(UInt64.max).\(token)")!
                var projection = VillageAgent(state, streets: streets)
                projection.start(17, streets: streets)
                projection.project(message.invitation!)
                state.record(answer)
                precondition(state == projection.state && state.valid)
                let bytes = try JSONEncoder().encode(state)
                var resumed = try JSONDecoder().decode(VillageState.self, from: bytes)
                state.advance(2700, streets: streets)
                resumed.advance(2700, streets: streets)
                precondition(state == resumed && state.valid)
                if let visit {
                    let decision = request.visits[visit], appearance = state.familyScene.first!
                    precondition(appearance.occasion == decision.activity)
                    precondition(Set(appearance.people.map(\.id)) == Set([decision.host, decision.guest]))
                    activities.insert(decision.activity)
                    chosen += 1
                    if decision.input.hardship > 0 { grief += 1 }
                    if state.life.appointment != rules.life.appointment { different += 1 }
                }
            } else { state = rules }
            state.advance(43_200 - 2700, streets: streets)
        }
        print("512 evenings, eligible tea results", offered, "second rankings", chosen,
              "changed calls", different, "visits during grief", grief, activities.map(\.rawValue).sorted())
        precondition(grief > 0 && different > 0 && chosen <= offered && activities.contains(.help))
    }
}
