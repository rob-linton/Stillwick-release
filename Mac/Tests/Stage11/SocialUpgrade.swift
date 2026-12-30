import Foundation

extension SocialTests {
    /// The optional argument is a folder with a standalone Stage 10
    /// SQLite backup. Never open the supplied file with the village writer.
    static func rehearse(_ backup: URL) throws {
        let manager = FileManager.default
        let scratch = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try manager.createDirectory(at: scratch, withIntermediateDirectories: false,
                                    attributes: [.posixPermissions: 0o700])
        defer { try? manager.removeItem(at: scratch) }
        let snapshot = try Data(contentsOf: backup.appendingPathComponent("Village.sqlite"))
        let destination = scratch.appendingPathComponent("Village.sqlite")
        try snapshot.write(to: destination, options: .withoutOverwriting)
        let start = try VillageLedger(directory: scratch).restore()!
        precondition(start.valid && start.stories.history.isEmpty)
        var owner = start
        var total = 0, different = 0, ties = 0, memory = 0, elected = 0, ranked = 0, peak = 0
        var occasions = Set<StoryKind>(), panels = Set<Visit>()
        var eventIDs = Set<Int>()
        // A projection runs in smaller, uneven steps. Change the district
        // between watched dates, including the two invisible-market layouts.
        let fractions = [1,59,181,60,30,509,60]
        precondition(fractions.reduce(0,+) == half)
        for day in 0..<365 {
            let district = District(rawValue: [0,1,2,3,5,6,7][day % 7])
            owner.setPace(day % 3 == 0 ? .villageLife : .generations)
            var projection = owner
            var events = [Receipt]()
            for _ in 0..<48 {
                if let request = StoryRequest(owner), let choice = PersonalGoals.rank(request.goals) {
                    if request.goals.contains(where: { $0.gratitude != 0 }) { memory += 1 }
                    if let other = PersonalGoals.rank(request.goals, remembering: false) {
                        if choice != other { different += 1 }
                    } else { ties += 1 }
                    var a = VillageAgent(owner, streets: district), b = VillageAgent(projection, streets: district)
                    a.start(0, streets: district)
                    b.start(0, streets: district)
                    precondition(a.accept(request, label: choice))
                    b.project(a.state.stories.pending!.signal)
                    owner = a.state
                    projection = b.state
                    elected += 1
                }
                let calls = owner.advance(half, streets: district)
                var check = [Receipt]()
                for ticks in fractions { check += projection.advance(ticks, streets: district) }
                precondition(owner == projection && owner.valid && calls == check)
                events += calls
                if let event = owner.stories.current, event.tick == owner.elapsed {
                    precondition(eventIDs.insert(event.id).inserted)
                    occasions.insert(event.kind)
                    panels.insert(event.street)
                    total += 1
                    if event.learned { ranked += 1 }
                }
            }
            let data = try JSONEncoder().encode(owner)
            peak = max(peak, data.count)
            try VillageLedger(directory: scratch).commit(owner, events: events)
            let loaded = try VillageLedger(directory: scratch).restore()!
            precondition(loaded == owner && loaded.village == start.village && loaded.valid)
            owner = loaded
        }
        print("Initial tick", start.elapsed, "people", start.lineage.people.count, "milestones", start.lineage.lastEvent)
        print("365 restores, visits", total, "kinds", occasions.count, "streets", panels.count,
              "model", ranked, "accepted", elected, "gift feature", memory, "different", different,
              "ties after masking", ties, "peak", peak)
        print("Final tick", owner.elapsed, "people", owner.lineage.people.count, "milestones", owner.lineage.lastEvent)
    }
}
