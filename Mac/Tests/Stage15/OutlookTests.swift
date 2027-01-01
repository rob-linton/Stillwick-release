import Foundation

@main enum OutlookTests {
    static let half = NeighbourShift.midpoint

    static func main() async throws {
        precondition(ForecastBatch.width(processors: 1) == 1 && ForecastBatch.width(processors: 8) == 6)
        precondition(ForecastBatch.width(processors: 12) == 8)
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        town.advance(37 * half, streets: streets)
        let origin = town
        let request = OutlookRequest(town)!
        var season = town
        while season.lineage.day < 90 { season.advance(48 * half, streets: streets) }
        let contacts = OutlookRequest(season)!.contacts
        precondition(contacts.contains { !$0.prior.isEmpty })
        precondition(contacts.allSatisfy { !$0.met(in: season.lineage) })
        let expired = await request.search(in: town, streets: streets, deadline: 0)
        precondition(expired == nil)
        let cancelled = Task { await request.search(in: town, streets: streets, deadline: .infinity) }
        cancelled.cancel()
        let skipped = await cancelled.value
        precondition(skipped == nil && town == origin)
        for code in [Int.min, -1, 0, Int.max, OutlookRequest.signal(38, mask: 3)] {
            precondition(OutlookRequest.read(code) == nil)
        }
        let first = await request.search(in: town, streets: streets, deadline: .infinity, limit: 64)!
        let again = await request.search(in: town, streets: streets, deadline: .infinity, limit: 64)!
        precondition(first == again && first.futures == 64 && town == origin)
        var owner = VillageAgent(town, streets: streets), reader = owner
        owner.start(0, streets: streets)
        reader.start(0, streets: streets)
        precondition(!owner.accept(request, mask: -1))
        precondition(!owner.accept(request, mask: 1 << request.contacts.count))
        precondition(owner.accept(request, mask: first.label))
        let signal = owner.state.outlook.signal!
        let wire = UUID().uuidString + ".1." + String(signal)
        precondition(SceneSignal(.ack, object: wire)?.invitation == signal)
        precondition(SceneSignal(.pulse, object: wire) == nil)
        reader.project(OutlookRequest.signal(request.revision + 48, mask: first.label))
        precondition(reader.state.outlook.signal == nil)
        reader.project(signal)
        reader.project(signal)
        precondition(reader.state == owner.state && reader.state.valid && !owner.accept(request, mask: 0))
        var shown = reader.state
        town = owner.state
        for _ in 0..<46 { shown.advance(half, streets: streets) }
        town.advance(46 * half, streets: streets)
        precondition(town == shown && town.valid && town.outlook.settled)
        precondition(town.outlook.history.count == town.lineage.people.count)
        for (i, target) in request.contacts.enumerated() {
            let record = town.outlook.history[i]
            let actual = target.met(in: town.lineage)
            precondition(record.trials == 1 && record.person == target.person)
            precondition(record.correct == (actual == town.outlook.predicted(i) ? 1 : 0))
            precondition(record.bias == (record.correct == 1 ? 0 : (actual ? 6 : -6)))
        }
        // Removing the trial history from a settled day is corruption.
        var raw = try JSONSerialization.jsonObject(with: JSONEncoder().encode(town)) as! [String: Any]
        var damaged = raw["outlook"] as! [String: Any]
        damaged["history"] = []
        raw["outlook"] = damaged
        let altered = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: raw))
        precondition(!altered.valid)
        let restored = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(town))
        precondition(restored.valid && restored == town)
        town.advance(half, streets: streets)
        precondition(town.outlook.signal == nil && town.outlook.contacts.isEmpty && town.valid)
        print("Night forecast cancellation, deterministic sampling, repeated signals, outcome calibration and reset passed")
        if CommandLine.arguments.count == 2 { try await upgrade(URL(fileURLWithPath: CommandLine.arguments[1])) }
    }

    /// Only write to a fresh private copy of an offline backup.
    static func upgrade(_ source: URL) async throws {
        let bytes = try Data(contentsOf: source)
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: dir) }
        try bytes.write(to: dir.appendingPathComponent("Village.sqlite"), options: .withoutOverwriting)
        var town = try VillageLedger(directory: dir).restore()!
        let start = town
        precondition(town.valid && town.schema == VillageState.currentSchema && town.minds.residents.allSatisfy {
            $0.memories.isEmpty && $0.beliefs.isEmpty && $0.reflections == 0
        })
        var peak = 0, days = 0
        for day in 0..<365 {
            let streets = District(rawValue: [0, 1, 2, 3, 5, 6, 7][day % 7])
            var events = [Receipt]()
            for _ in 0..<48 {
                events += town.advance(half - town.elapsed % half, streets: streets)
                if let night = OutlookRequest(town) {
                    let prediction = await night.search(in: town, streets: streets, deadline: .infinity, limit: 12)!
                    town.record(night, mask: prediction.label)
                    days += 1
                }
                precondition(town.valid)
            }
            try VillageLedger(directory: dir).commit(town, events: events)
            let restored = try VillageLedger(directory: dir).restore()!
            precondition(restored == town && restored.valid && restored.village == start.village)
            peak = max(peak, try JSONEncoder().encode(restored).count)
        }
        let unchanged = try Data(contentsOf: source)
        precondition(bytes == unchanged && days == 365 && peak < VillageState.byteLimit)
        print("365 watched days, ledger upgrades and nightly predictions. Peak bytes", peak,
              "family register", start.lineage.day, "to", town.lineage.day, "events", start.lineage.lastEvent,
              "to", town.lineage.lastEvent)
    }
}
