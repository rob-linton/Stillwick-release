import Foundation

/// Writes, including the journal and the matching state, are serialized.
/// Once a commit fails no subsequent snapshot may skip over that receipt.
final class VillageStore {
    private let queue = DispatchQueue(label: "Stillwick.VillageStore", qos: .utility)
    private let ledger: VillageLedger
    private var failed = false

    init(support: URL) throws {
        ledger = try VillageLedger(directory: support)
    }

    func restore(streets: District) throws -> VillageState {
        try queue.sync {
            if let saved = try ledger.restore() { return saved }
            let state = VillageState(seed: UInt64.random(in: 1...UInt64.max), streets: streets)
            try ledger.commit(state, events: [])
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
}
