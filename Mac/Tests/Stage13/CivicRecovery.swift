import Foundation

extension CivicTests {
    static func funding() throws {
        var s = VillageState(seed: 71, streets: streets)
        s.advance(1800, streets: streets)
        let original = s.homes
        var homes = original, places = VillagePlaces()
        for i in homes.accounts.indices { homes.accounts[i].coins = homes.accounts[i].need }
        let reserved = homes
        places.provision(s.elapsed, life: s.life, town: s.neighbourhood, homes: &homes, post: s.post)
        precondition(homes == reserved && places.sites.first?.supplies == 0)
        homes = original
        places.provision(s.elapsed, life: s.life, town: s.neighbourhood, homes: &homes, post: s.post)
        let spent = homes
        precondition(homes.fund == original.fund + 2 && places.sites[0].contributors.count == 2)
        places.provision(s.elapsed, life: s.life, town: s.neighbourhood, homes: &homes, post: s.post)
        precondition(homes == spent && places.sites[0].supplies == 3)
        places.sites[0].supplies = 4
        precondition(!places.valid(s))
        places = s.places
        places.sites[0].progress = 3
        precondition(!places.valid(s))
        precondition(!Bulletin.valid(s.bulletins + s.bulletins, through: s.elapsed, day: s.lineage.day))
        precondition(!Bulletin.valid([Bulletin(tick: 900, day: 0, street: nil, kind: .post, text: "\n")],
                                     through: 900, day: 0))
        let bytes = try JSONEncoder().encode(s)
        var old = try JSONSerialization.jsonObject(with: bytes) as! [String:Any]
        old.removeValue(forKey: "places")
        old.removeValue(forKey: "bulletins")
        precondition((try? JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: old))) == nil)
        old["schema"] = 7
        let legacy = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: old))
        precondition(legacy.valid && legacy.post == s.post && legacy.places.sites.isEmpty && legacy.bulletins.isEmpty)
    }

    /// Never open the supplied database as a writer or copy a live WAL.
    static func upgrade(_ backup: URL) throws {
        let source = backup.appendingPathComponent("Village.sqlite")
        let bytes = try Data(contentsOf: source)
        let scratch = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: scratch) }
        try bytes.write(to: scratch.appendingPathComponent("Village.sqlite"), options: .withoutOverwriting)
        let start = try VillageLedger(directory: scratch).restore()!
        precondition(start.valid && start.places.sites.isEmpty && start.bulletins.isEmpty)
        var state = start
        for day in 0..<365 {
            let layout = District(rawValue: [0,1,2,3,5,6,7][day % 7])
            state.setPace(day % 3 == 0 ? .villageLife : .generations)
            var shadow = state
            let events = state.advance(48*half, streets: layout)
            var rows = [Receipt]()
            for _ in 0..<48 { rows += shadow.advance(half, streets: layout); precondition(shadow.valid) }
            precondition(events == rows && state == shadow)
            try VillageLedger(directory: scratch).commit(state, events: events)
            let restored = try VillageLedger(directory: scratch).restore()!
            precondition(state == restored && restored.valid && restored.village == start.village)
            state = restored
        }
        let final = try Data(contentsOf: source)
        precondition(bytes == final && state.places.sites.count == 8 && state.places.sites.allSatisfy(\.built))
        print("365 daily restores, ticks", start.elapsed, state.elapsed, "milestones", start.lineage.lastEvent,
              state.lineage.lastEvent, "landmarks", state.places.sites.count)
    }
}
