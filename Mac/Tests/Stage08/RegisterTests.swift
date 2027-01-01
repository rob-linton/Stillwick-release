import Darwin
import Foundation
import SQLite3

/// A child exits from inside the actual SQLite commit hook, after every
/// insert and the state update. Its second pass exits just after COMMIT.
/// A reopened writer must see a complete old or complete new village.
@main
enum RegisterTests {
    static let streets = District(StreetPanel.allCases)
    static let day = 24 * NeighbourShift.duration
    enum Failure: Error { case missing, torn, process, damaged }

    static func scratch(_ id: UUID) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(id.uuidString)
    }

    static func child(_ url: URL, during: Bool) throws {
        let ledger = try VillageLedger(directory: url)
        guard var state = try ledger.restore() else { throw Failure.missing }
        let receipts = state.advance(1, streets: streets)
        guard !state.lineage.events.isEmpty else { throw Failure.missing }
        if during {
            sqlite3_commit_hook(ledger.db, { _ in _exit(27) }, nil)
        }
        try ledger.commit(state, events: receipts)
        _exit(28)
    }

    static func interrupt(_ url: URL, before: VillageState, after: VillageState) throws {
        for during in [true, false] {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
            process.arguments = [during ? "--during" : "--after", url.lastPathComponent]
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == (during ? 27 : 28) else { throw Failure.process }
            let recovered = try VillageLedger(directory: url).restore()
            guard recovered == (during ? before : after) else { throw Failure.torn }
        }
    }

    static func main() throws {
        let args = CommandLine.arguments
        if args.count == 3, let token = UUID(uuidString: args[2]) {
            try child(scratch(token), during: args[1] == "--during")
            return
        }
        try modes()
        try migration()
        let root = scratch(UUID())
        defer { try? FileManager.default.removeItem(at: root) }
        // A healthy village can spend centuries below the travel threshold.
        // Exercise that branch independently of natural population growth.
        var interrupted: Set<LifeKind> = [try departure()]
        var state = VillageState(seed: 11, streets: streets)
        state.setPace(.generations)
        try VillageLedger(directory: root).commit(state, events: [])
        while state.lineage.day < 72_000 {
            // Midnight relative to a 06:00 founding.
            let ticks = state.elapsed == 0 ? 18 * NeighbourShift.duration : day
            let before = state.advance(ticks-1, streets: streets)
            let old = state
            let change = state.advance(1, streets: streets)
            let kinds = Set(state.lineage.events.map(\.kind))
            if !kinds.isSubset(of: interrupted) {
                try VillageLedger(directory: root).commit(old, events: before)
                try interrupt(root, before: old, after: state)
                interrupted.formUnion(kinds)
            } else {
                try VillageLedger(directory: root).commit(state, events: before + change)
            }
        }
        guard Set(LifeKind.allCases) == interrupted,
              try VillageLedger(directory: root).restore() == state else { throw Failure.missing }
        let file = root.appendingPathComponent("Village.sqlite")
        let bytes = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize!
        print("200 years,", state.lineage.nextID, "identities,", state.lineage.lastEvent, "entries,",
              bytes, "SQLite bytes,", interrupted.count, "event kinds including the separate departure trial")
        // A damaged historical ledger must not silently start a new tree.
        try VillageLedger(directory: root).run("DELETE FROM milestones WHERE id=1")
        do {
            _ = try VillageLedger(directory: root).restore()
            throw Failure.damaged
        } catch VillageLedger.Failure.invalid {}
    }

    /// Admit a group of newcomers at the first midnight. At least one
    /// independent adult wants to travel. The normal seasonal review decides
    /// who goes, then the same child process interrupts their departure.
    static func departure() throws -> LifeKind {
        let root = scratch(UUID())
        defer { try? FileManager.default.removeItem(at: root) }
        var state = VillageState(seed: 1, streets: streets)
        state.setPace(.generations)
        let receipts = state.advance(18 * NeighbourShift.duration, streets: streets)
        var town = state.lineage
        while town.people.count < 22 { town.newcomer(nil, age: 25) }
        let traveller = Villager(id: town.nextID, birth: town.day - 25 * 360, appearance: 16,
            sociability: 6, generosity: 6, curiosity: 10, lifespan: 84,
            parents: [], grandparents: [], greatGrandparents: [], home: town.nextID)
        town.admit(traveller)
        town.record(.arrival, traveller)
        // Build only the fixture through the snapshot format. Keep the
        // real day, receipts and market orders. Include every new identity
        // in the civil register and open their matching household accounts.
        func json(_ value: some Encodable) throws -> Any {
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(value))
        }
        var snapshot = try json(state) as! [String: Any]
        var life = snapshot["life"] as! [String: Any]
        life["lineage"] = try json(town)
        life["recent"] = try json(town.events)
        snapshot["life"] = life
        // This fixture bypasses midnight admission. Give only the added
        // residents fresh minds, preserving all first-hand history.
        var minds = state.minds
        for person in town.people where minds.mind(person.id) == nil {
            minds.residents.append(ResidentMind(person, day: town.day, seed: state.seed))
        }
        snapshot["minds"] = try json(minds)
        var homes = state.homes
        homes.move(town, tick: state.elapsed)
        snapshot["homes"] = try json(homes)
        state = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: snapshot))
        // The newcomers arrived just after the midnight council update.
        // Run its normal roster reconciliation without discarding any votes.
        let previous = state.council.outlook!.profiles
        var council = state.council
        council.observePolitics(state.elapsed, in: state)
        precondition(previous.allSatisfy { council.outlook?.profile($0.resident.id) == $0 })
        snapshot["council"] = try json(council)
        state = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: snapshot))
        precondition(state.valid && state.council.outlook?.profiles.count == town.people.count)
        try VillageLedger(directory: root).commit(state, events: receipts)
        while state.lineage.day < 90 {
            let before = state.advance(day - 1, streets: streets)
            let old = state
            let change = state.advance(1, streets: streets)
            if let event = state.lineage.events.first(where: { $0.kind == .departure }) {
                guard old.lineage.person(event.subject) != nil, state.lineage.person(event.subject) == nil,
                      old.homes.account(for: event.subject) != nil, state.homes.account(for: event.subject) == nil,
                      state.lineage.exported == old.lineage.exported + event.amount else { throw Failure.torn }
                try VillageLedger(directory: root).commit(old, events: before)
                try interrupt(root, before: old, after: state)
                print("Departure at date", event.day, "interrupted and reopened on both sides of the commit")
                return event.kind
            }
            try VillageLedger(directory: root).commit(state, events: before + change)
        }
        throw Failure.missing
    }

    static func modes() throws {
        var slow = VillageState(seed: 23, streets: streets)
        slow.advance(7 * day, streets: streets)
        precondition(slow.lineage.day == 7)
        let tick = slow.elapsed
        slow.setPace(.generations)
        precondition(slow.elapsed == tick && slow.lineage.day == 7)
        let next = slow.lineage.nextMilestone
        var owner = VillageAgent(slow, streets: streets)
        owner.start(0, streets: streets)
        owner.update(24 * 3600)
        owner.update(24 * 3600, pausing: true)
        precondition(owner.state == slow)
        slow.advance(day, streets: streets)
        precondition(slow.lineage.day == next)
        slow.setPace(.villageLife)
        slow.advance(day, streets: streets)
        precondition(slow.lineage.day == next + 1)
        print("Calendar changes, exact ageing, no wall-clock catch-up passed")
    }
}
