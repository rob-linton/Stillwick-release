import Foundation

/// Pass real notifications between two private channels. Drop just one
/// acknowledgement, after the owner has already seen the pulse.
@main @MainActor
struct ReplyTests {
    enum Trial: CaseIterable { case dismissal, missingStart, missingRenewal }
    enum Failure: Error { case timeout(String), setup, release, save }

    static func wait(_ name: String, until ready: () -> Bool) throws {
        let end = ProcessInfo.processInfo.systemUptime + 3
        while !ready() {
            guard ProcessInfo.processInfo.systemUptime < end else { throw Failure.timeout(name) }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
        }
    }

    static func run(_ trial: Trial) throws -> Bool {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        var state = VillageState(seed: 71, streets: .east)
        let events = state.advance(state.schedule.take - 75, streets: .east)
        guard state.goods.stool == 4, state.goods.forge == 0 else { throw Failure.setup }
        try VillageLedger(directory: directory).commit(state, events: events)

        let saver = "Stillwick.Test." + UUID().uuidString
        let omitted: UInt64?
        switch trial {
        case .dismissal: omitted = nil
        case .missingStart: omitted = 1
        case .missingRenewal: omitted = 2
        }
        let relay = ReplyRelay(saver: saver, omit: omitted)
        let owner = VillageRuntime { nil }
        try owner.activate(support: directory, channel: relay.app, streets: .east) { $0 == .east }
        var replies = [SceneEnvelope?]()
        let reader = SceneReader(file: SceneFile(support: directory), channel: saver) { replies.append($0) }
        reader.request(.east)
        try wait("first pulse") { relay.acknowledgements == 1 && (trial == .missingStart || replies.count == 1) }
        guard owner.reserved, trial == .missingStart ? replies.isEmpty : replies[0]?.state == state else {
            throw Failure.setup
        }
        if trial == .missingRenewal {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
            reader.renew()
            try wait("second pulse") { relay.acknowledgements == 2 }
        }
        let confirmed = owner.state
        guard confirmed.goods.stool == 4 else { throw Failure.setup }
        if trial == .missingRenewal {
            // The reader expires first. The owner's later deadline must
            // not turn the missing reply into a pickup during the gap.
            try wait("reader expiry") { replies.count == 2 && replies[1] == nil }
        } else {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.25))
            reader.finish()
        }
        try wait("release") { !owner.reserved }
        let stopped = owner.state
        let age = ProcessInfo.processInfo.systemUptime - relay.confirmedAt
        guard !owner.playing, owner.failure == nil else { throw Failure.release }
        owner.close()
        guard try VillageLedger(directory: directory).restore() == stopped else { throw Failure.save }
        // A lost retirement message would also freeze at the pulse,
        // but the desktop would have to wait for the full owner timeout.
        let timely = age < SceneEnvelope.lifetime - 0.05
        let passed = timely && relay.withheld?.number == omitted &&
            relay.endings == [trial == .dismissal ? .finish : .abandon] &&
            (trial == .dismissal ? stopped.elapsed > confirmed.elapsed : stopped == confirmed)
        print(trial, "last pulse", confirmed.elapsed, "reopened", stopped.elapsed,
              "at forge", stopped.goods.forge, "age ms", Int(age * 1_000), "passed", passed)
        return passed
    }

    static func main() {
        do {
            let results = try Trial.allCases.map(run)
            if results.contains(false) { exit(EXIT_FAILURE) }
        } catch {
            print("Dropped reply check failed", error)
            exit(EXIT_FAILURE)
        }
    }
}
