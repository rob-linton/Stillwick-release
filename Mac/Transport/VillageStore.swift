import Foundation
import SQLite3

/// Writes, including the journal and the matching state, are serialized.
/// Once a commit fails no subsequent snapshot may skip over that receipt.
final class VillageStore {
    private let queue = DispatchQueue(label: "Stillwick.VillageStore", qos: .utility)
    private let ledger: VillageLedger
    private var failed = false
    private var village: UUID?

    init(support: URL) throws {
        ledger = try VillageLedger(directory: support)
    }

    func restore(streets: District) throws -> VillageState {
        try queue.sync {
            // Keep the writer fenced until the owner explicitly reloads
            // a validated checkpoint or creates the initial save.
            failed = true
            let state: VillageState
            if let saved = try ledger.restore() {
                state = saved
            } else {
                state = VillageState(seed: UInt64.random(in: 1...UInt64.max), streets: streets)
                try ledger.commit(state, events: [])
            }
            village = state.village
            failed = false
            return state
        }
    }

    func save(_ state: VillageState, _ events: [Receipt], failure: @escaping @MainActor () -> Void) {
        queue.async { [self] in
            guard !failed else { return }
            do { try ledger.commit(state, events: events) }
            catch {
                failed = true
                DispatchQueue.main.async { failure() }
            }
        }
    }

    func flush() { queue.sync {} }

    /// A narrowly scoped reader for the companion. Share the owner's queue
    /// and SQLite connection. A second read-only connection can compete with
    /// the next transaction for file locks even inside the same process.
    var archive: Archive { Archive(owner: self) }

    struct Archive {
        enum Table: String { case people, milestones }
        fileprivate weak var owner: VillageStore?

        /// Read at most one page between commits. The caller decodes the
        /// copied rows after releasing the storage queue.
        func page(_ table: Table, village: UUID, ids: Range<Int>) throws -> [Data] {
            guard let owner, (1...64).contains(ids.count) else { throw VillageLedger.Failure.invalid }
            let sql = "SELECT entry FROM \(table.rawValue) WHERE id >= \(ids.lowerBound) AND id < \(ids.upperBound) ORDER BY id"
            let page = try rows(sql, village: village, owner: owner)
            guard page.count == ids.count else { throw VillageLedger.Failure.invalid }
            return page
        }

        func repairs(village: UUID, through tick: Int) throws -> [Data] {
            guard let owner else { throw VillageLedger.Failure.stale }
            return try rows("SELECT entry FROM repair_log WHERE tick <= \(tick) ORDER BY id",
                            village: village, owner: owner)
        }

        private func rows(_ sql: String, village: UUID, owner: VillageStore) throws -> [Data] {
            try owner.queue.sync {
                guard !owner.failed, owner.village == village else { throw VillageLedger.Failure.stale }
                var query: OpaquePointer?
                defer { sqlite3_finalize(query) }
                try owner.ledger.check(sqlite3_prepare_v2(owner.ledger.db, sql, -1, &query, nil))
                var page = [Data]()
                while true {
                    let status = sqlite3_step(query)
                    if status == SQLITE_DONE { break }
                    guard status == SQLITE_ROW, page.count < 64 else { throw VillageLedger.Failure.invalid }
                    let count = Int(sqlite3_column_bytes(query, 0))
                    guard (1...8192).contains(count), let bytes = sqlite3_column_blob(query, 0) else {
                        throw VillageLedger.Failure.invalid
                    }
                    page.append(Data(bytes: bytes, count: count))
                }
                return page
            }
        }
    }
}
