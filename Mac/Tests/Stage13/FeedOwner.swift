import Foundation

/// Replay one watched day with an isolated writer, independent of the
/// installed companion, display activity and the user's idle time.
extension FeedChecks {
    static func checkOwner() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let streets = District(StreetPanel.allCases)
        var initial = VillageState(seed: 71, streets: streets)
        initial.setPace(.generations)
        try VillageLedger(directory: directory).commit(initial, events: [])
        let owner = VillageRuntime { nil }
        owner.localInvitations = false
        try owner.activate(support: directory, channel: UUID().uuidString, streets: streets) { _ in false }
        owner.present(streets, now: 0)
        var stamps: [(tick: Int?, day: Int)] = []
        owner.liveJournal = { entries, day in stamps.append((entries.last?.tick, day)) }
        for step in 1...1440 {
            let before = owner.state.bulletins.last?.tick
            let day = owner.state.lineage.day
            let count = stamps.count
            owner.sample(Double(step) / 2)
            if owner.state.bulletins.last?.tick != before || owner.state.lineage.day != day {
                precondition(stamps.count == count + 1)
                precondition(stamps.last?.tick == owner.state.bulletins.last?.tick && stamps.last?.day == owner.state.lineage.day)
            } else {
                precondition(stamps.count == count)
            }
        }
        precondition(!stamps.isEmpty && owner.failure == nil)
        let count = stamps.count
        owner.liveJournal = nil
        let last = owner.state.bulletins.last?.tick
        for step in 1441...1920 { owner.sample(Double(step) / 2) }
        precondition(owner.state.bulletins.last?.tick != last && stamps.count == count)
        owner.rest(960)
        owner.close()
        print("Delivered", count, "day and entry changes over 1440 owner samples. No callbacks while detached.")
    }
}
