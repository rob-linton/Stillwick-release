import Foundation
import SQLite3

/// Run on a verified backup. Only a disposable copy is opened with SQLite.
/// Neither the trial nor its output needs a resident's name or private notes.
@main enum MigrationTests {
    static func main() throws {
        let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        let source = folder.appendingPathComponent("Stillwick/Village.sqlite")
        let bytes = try Data(contentsOf: source)
        let files = FileManager.default
        let dir = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.createDirectory(at: dir, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? files.removeItem(at: dir) }
        guard files.createFile(atPath: dir.appendingPathComponent("Village.sqlite").path, contents: bytes,
                               attributes: [.posixPermissions: 0o600]) else { throw CocoaError(.fileWriteUnknown) }
        let original = try migrated(VillageLedger(directory: dir))
        var state = original
        var count = 0, peak = 0
        let half = NeighbourShift.midpoint
        for day in 0..<30 {
            let streets = District(rawValue: [0, 1, 2, 3, 5, 6, 7][day % 7])
            precondition(!streets.visible.isEmpty)
            var events = [Receipt]()
            for _ in 0..<48 {
                events += state.advance(half - state.elapsed % half, streets: streets)
                guard let job = CognitionOpportunity.candidates(in: state).first else { continue }
                let record = job.makeRecord(in: state, choice: count % job.options.count, aim: .connect, model: "Qwen3 14B")!
                precondition(state.applyReflection(record) && state.valid)
                count += 1
            }
            events += state.advance(original.elapsed % half, streets: streets)
            try VillageLedger(directory: dir).commit(state, events: events)
            let restored = try VillageLedger(directory: dir).restore()!
            precondition(restored == state && restored.valid && restored.village == original.village)
            peak = max(peak, try JSONEncoder().encode(restored).count)
            state = restored
        }
        let unchanged = try Data(contentsOf: source)
        precondition(unchanged == bytes && count > CognitionRecord.limit && peak < VillageState.byteLimit)
        print("Backup copy matched field for field. 30 commits and reloads,", count, "fixture decisions, peak bytes", peak)
    }

    private static func migrated(_ ledger: VillageLedger) throws -> VillageState {
        var query: OpaquePointer?
        defer { sqlite3_finalize(query) }
        try ledger.check(sqlite3_prepare_v2(ledger.db, "SELECT state FROM village WHERE id=1", -1, &query, nil))
        precondition(sqlite3_step(query) == SQLITE_ROW)
        let data = Data(bytes: sqlite3_column_blob(query, 0)!, count: Int(sqlite3_column_bytes(query, 0)))
        let state = try ledger.restore()!
        var old = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        guard let version = old["schema"] as? Int, (10...17).contains(version) else {
            preconditionFailure("Add a field-level rehearsal for this save format before release.")
        }
        precondition((version >= 12) == (old["social"] != nil))
        old["schema"] = state.schema
        if version == 10 {
            precondition(old["reflections"] == nil && state.reflections.isEmpty)
            old["reflections"] = [String]()
        }
        var defaults = try JSONSerialization.jsonObject(with: JSONEncoder().encode(SocialLedger())) as! [String: Any]
        if version == 12 {
            let history = old["social"] as! [String: Any]
            precondition(Set(history.keys) == ["commitments", "events", "plans", "relationships", "knowledge"])
            for (key, value) in history { defaults[key] = value }
        }
        if version < 13 { old["social"] = defaults }
        if version < 14 {
            precondition(old["collective"] == nil && state.collective == CollectiveLedger())
            old["collective"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(CollectiveLedger()))
        }
        if version == 15 || version == 16 {
            var publicRecord = old["council"] as! [String: Any]
            precondition(publicRecord["mode"] as? String == (version == 15 ? "governance" : "compromise"))
            precondition(state.council.research == nil && state.council.inquiries == nil)
            publicRecord["mode"] = "research"
            old["council"] = publicRecord
        } else if version < 15 {
            precondition(old["council"] == nil && state.council == VillageCouncil())
            old["council"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(VillageCouncil()))
        } else {
            // A second installation must retain the whole Stage 23 ledger,
            // including a partially completed inquiry. Compare it unchanged.
            precondition(version == 17 && state.council.mode == .research)
        }
        let current = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! NSDictionary
        precondition(state.valid && state.schema == VillageState.currentSchema && current.isEqual(to: old))
        return state
    }
}
