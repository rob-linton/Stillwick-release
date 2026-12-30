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
        // The market now changes who meets. Seed 11 still exercises every
        // milestone, including an adult leaving town, within 200 years.
        var state = VillageState(seed: 11, streets: streets)
        state.setPace(.generations)
        try VillageLedger(directory: root).commit(state, events: [])
        var interrupted = Set<LifeKind>()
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
              bytes, "SQLite bytes,", interrupted.count, "event kinds interrupted and reopened on both sides")
        // A damaged historical ledger must not silently start a new tree.
        try VillageLedger(directory: root).run("DELETE FROM milestones WHERE id=1")
        do {
            _ = try VillageLedger(directory: root).restore()
            throw Failure.damaged
        } catch VillageLedger.Failure.invalid {}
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
