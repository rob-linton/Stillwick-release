import Foundation

extension SocialTests {
    static func interruptions() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var state = VillageState(seed: 71, streets: streets)
        var gifts = 0
        for _ in 0..<150 {
            let receipts = state.advance(half - 1, streets: streets)
            try VillageLedger(directory: root).commit(state, events: receipts)
            let before = try VillageLedger(directory: root).restore()!
            precondition(before == state)
            var other = before
            let receipt = state.advance(1, streets: streets)
            let start = state.stories.current
            if let event = start, event.tick == state.elapsed && event.kind.transfers {
                gifts += 1
                try rejectChange(before) { $0.removeValue(forKey: "current") }
                try rejectChange(state) { $0.removeValue(forKey: "current") }
                other.advance(1, streets: District([.west]))
                precondition(other == state)
                var duplicate = state.homes
                precondition(!duplicate.give(from: event.cast[0], to: event.cast[1], tick: event.tick))
                var obj = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! [String: Any]
                var stories = obj["stories"] as! [String: Any]
                stories["history"] = []
                obj["stories"] = stories
                let bad = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: obj))
                precondition(!bad.valid)
            }
            try VillageLedger(directory: root).commit(state, events: receipt)
            let after = try VillageLedger(directory: root).restore()!
            precondition(after == state && after.valid)
        }
        precondition(gifts > 0)
        try rejectChange(state) { book in
            var list = book["history"] as! [[String: Any]]
            list.removeFirst()
            book["history"] = list
        }
        try rejectChange(state) { book in
            var list = book["history"] as! [[String: Any]]
            list[0]["d"] = state.lineage.day
            book["history"] = list
        }
        print("Reopened 300 sides of settlements including", gifts, "gifts")
    }

    static func rejectChange(_ state: VillageState, edit: (inout [String: Any]) -> Void) throws {
        var data = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! [String: Any]
        var book = data["stories"] as! [String: Any]
        edit(&book)
        data["stories"] = book
        let changed = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: data))
        precondition(!changed.valid)
    }

    static func pause() async throws {
        let start = first(), request = StoryRequest(start)!
        let offer = request.choice(at: 0)!
        let ticket = UUID().uuidString + "." + String(UInt64.max) + "."
        precondition(SceneSignal(.ack, object: ticket + String(offer.signal)) != nil)
        precondition(SceneSignal(.request, object: ticket + String(offer.signal)) == nil)
        for bad in [Int.max, Int.min, offer.signal + 9, offer.signal - 10] {
            precondition(StoryChoice.read(bad) == nil)
        }
        var owner = living(start)
        let blocked = TeaWorker(permitted: { false })
        precondition(!blocked.sample(&owner, now: 0) && !blocked.working)
        let worker = TeaWorker(permitted: { true })
        precondition(!worker.sample(&owner, now: 0) && worker.working)
        worker.stop()
        owner.update(0, pausing: true)
        try await Task.sleep(for: .milliseconds(20))
        precondition(!worker.sample(&owner, now: 10) && owner.state == start)
        precondition(!owner.accept(request, label: 0))
        owner.start(86400, streets: streets)
        precondition(owner.state == start && !owner.accept(request, label: -1))
    }
}
