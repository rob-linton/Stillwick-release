/// Compare two decisions from exactly the same lived history. Continue each
/// village with the proposed visit so its effects can influence later days.
enum GuestComparison {
    static func fortnight() {
        let streets = District(StreetPanel.allCases)
        let hour = NeighbourShift.duration
        var ties = 0, changed = 0, repeats = 0, ordinaryRepeats = 0
        var counts = [Neighbour: Int]()
        for seed in 1...32 {
            var state = VillageState(seed: UInt64(seed), streets: streets)
            var previous: Neighbour?
            for day in 1...14 {
                let meeting = (24 * (day - 1) + 13) * hour
                state.advance(meeting - hour/2 - state.elapsed, streets: streets)
                let request = TeaRequest(state)!
                var rules = state
                rules.advance(hour/2, streets: streets)
                let regular = rules.shift(.tea)!.partner!
                if let label = TeaWorker.rank(request.options) {
                    let choice = request.invitation(label: label)!
                    state.record(choice)
                    if choice.guest != regular { changed += 1 }
                } else {
                    ties += 1
                }
                state.advance(hour/2, streets: streets)
                precondition(state.valid && rules.valid)
                let guest = state.shift(.tea)!.partner!
                if guest == previous { repeats += 1 }
                if regular == previous { ordinaryRepeats += 1 }
                counts[guest, default: 0] += 1
                previous = guest
            }
        }
        precondition(Set(counts.keys) == Set(Invitation.guests))
        precondition(ties > 0 && changed > 0 && repeats < ordinaryRepeats)
        print("448 paired evenings, ties", ties, "changed", changed, "repeats", repeats, "rules", ordinaryRepeats)
        print("Visits in guest order", Invitation.guests.map { counts[$0, default: 0] })
    }
}
