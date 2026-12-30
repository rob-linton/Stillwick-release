import Foundation

extension MorningTests {
    /// Open only a disposable copy of a standalone SQLite backup.
    static func upgrade(_ backup: URL) throws {
        let manager = FileManager.default
        let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try manager.createDirectory(at: scratch, withIntermediateDirectories: false,
                                    attributes: [.posixPermissions: 0o700])
        defer { try? manager.removeItem(at: scratch) }
        let source = backup.appendingPathComponent("Village.sqlite")
        let data = try Data(contentsOf: source)
        try data.write(to: scratch.appendingPathComponent("Village.sqlite"), options: .withoutOverwriting)
        let start = try VillageLedger(directory: scratch).restore()!
        precondition(start.valid && start.post.goals.isEmpty && start.post.letters.isEmpty)
        var state = start, counts = MorningTally()
        for day in 0..<365 {
            let layout = District(rawValue: [0,1,2,3,5,6,7][day % 7])
            state.setPace(day % 3 == 0 ? .villageLife : .generations)
            let events = try compare(&state, layout, ranked: true, counts: &counts)
            try VillageLedger(directory: scratch).commit(state, events: events)
            let saved = try VillageLedger(directory: scratch).restore()!
            precondition(saved == state && saved.valid && saved.village == start.village)
            state = saved
        }
        let original = try Data(contentsOf: source)
        precondition(original == data && counts.done > 0 && counts.ranked > 0)
        print("365 daily restores from tick", start.elapsed, "to", state.elapsed,
              "residents", start.lineage.people.count, state.lineage.people.count,
              "milestones", start.lineage.lastEvent, state.lineage.lastEvent)
        counts.report()
    }

    static func interruptions() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var seen = Set<PostAction>(), checked = false, rollback = false
        for _ in 0..<(48 * 9) {
            if !rollback, state.post.call?.goal == nil, let j = state.post.letters.firstIndex(where: { $0.phase == .posted }) {
                var bad = state.post
                bad.letters[j].phase = .written
                precondition(!bad.valid(state))
                rollback = true
            }
            if let air = state.post.flight, !checked {
                var port = state.post
                var waiting = port.letters.first!
                waiting = Letter(id: 777, goal: waiting.goal, sender: waiting.sender, recipient: waiting.recipient,
                                 day: waiting.day, start: waiting.start, replyTo: nil, cargo: false, phase: .sorted,
                                 carrier: waiting.carrier, origin: waiting.origin)
                port.letters.append(waiting)
                port.fly(air.start + 1800, line: state.lineage, town: state.neighbourhood, allowDeparture: false)
                precondition(port.flight == nil && port.letters.last?.phase == .sorted && port.log.last?.step == .delivered)
                // A project may now push the first departure to the last
                // daylight slot. A released bag still waits for flying hours.
                var next = air.start + 3600
                while !(7...18).contains(VillageDate(ticks: next).hour) {
                    port.fly(next, line: state.lineage, town: state.neighbourhood, allowDeparture: true)
                    precondition(port.flight == nil && port.letters.last?.phase == .sorted)
                    next += NeighbourShift.duration
                }
                port.fly(next, line: state.lineage, town: state.neighbourhood, allowDeparture: true)
                precondition(port.flight?.letter == waiting.id)

                // Reject false flight records, a redirected parcel, and a
                // duplicate ID before they can reach the renderer.
                var bad = state.post
                bad.flight = nil
                precondition(!bad.valid(state))
                bad = state.post
                bad.letters.append(bad.letters[0])
                precondition(!bad.valid(state))
                bad = state.post
                bad.letters[0].route.reverse()
                precondition(!bad.valid(state))
                bad = state.post
                bad.next = Int.max
                precondition(!bad.valid(state))
                var rerouted = state
                rerouted.advance(1799, streets: .east)
                precondition(rerouted.valid && rerouted.post.flight == air)
                rerouted.advance(1, streets: .east)
                precondition(rerouted.valid && rerouted.post.flight != air)
                checked = true
            }
            if let call = state.post.call, call.tick == state.elapsed + half, seen.insert(call.action).inserted {
                var copy = state
                copy.advance(half-1, streets: streets)
                let encoded = try JSONEncoder().encode(copy)
                var resumed = try JSONDecoder().decode(VillageState.self, from: encoded)
                resumed.advance(1, streets: streets)
                state.advance(half, streets: streets)
                precondition(resumed == state && state.valid)
                var office = state.post, life = state.life, homes = state.homes, town = state.neighbourhood
                office.settle(state.elapsed, life: &life, homes: &homes, street: &town)
                precondition(office == state.post && life == state.life && homes == state.homes && town == state.neighbourhood)
            } else { state.advance(half, streets: streets) }
        }
        precondition(checked && rollback && Set([.write,.post,.sort,.read,.reply,.visit]).isSubset(of: seen))
        print("Resumed at each mail boundary, rejected damaged letters and kept the original flight through a display change")
    }
}
