import Foundation

/// A second process projects the owner's village through a real numbered
/// lease. Only the parent opens the temporary database or runs a worker.
@main @MainActor
enum InvitationRelayTests {
    private static let streets: District = .east
    private static var now: Double { ProcessInfo.processInfo.systemUptime }
    private static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.025)) }

    static func main() throws {
        let args = CommandLine.arguments
        if args.count == 3 {
            try project(URL(fileURLWithPath: args[1]), channel: args[2])
            return
        }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.TeaTest." + UUID().uuidString
        var baseline = VillageState(seed: 71, streets: streets)
        let events = baseline.advance(43200 + 22500, streets: streets)
        try VillageLedger(directory: root).commit(baseline, events: events)
        let owner = VillageRuntime(source: { nil })
        try owner.activate(support: root, channel: channel, streets: streets,
                           decisionWorker: TeaWorker(permitted: { true })) { $0 == streets }

        let child = Process()
        child.executableURL = URL(fileURLWithPath: args[0])
        child.arguments = [root.path, channel]
        try child.run()
        defer { if child.isRunning { child.terminate() } }
        let deadline = now + 9
        while now < deadline && (child.isRunning || owner.reserved) { step() }
        precondition(!child.isRunning && child.terminationStatus == 0 && !owner.reserved)
        let data = try Data(contentsOf: root.appendingPathComponent("projection.json"))
        let presentation = try JSONDecoder().decode(VillageState.self, from: data)
        let stopped = owner.state
        let invitation = stopped.neighbourhood.society.invitation
        precondition(presentation.valid && presentation.neighbourhood.society.invitation == invitation)
        precondition(invitation?.day == 2 && invitation?.provider == TeaRanker.version && invitation?.guest == .baker)
        owner.close()
        let reopened = try VillageLedger(directory: root).restore()!
        precondition(reopened == stopped && reopened.valid)
        let resumed = dinner(reopened)
        precondition(resumed == dinner(presentation))
        precondition(resumed.shift(.tea)?.partner == .baker && dinner(baseline).shift(.tea)?.partner == .post)
        print("Day 2 guest changed from post to baker. Both processes agreed and the same dinner survived dismissal and restore.")
    }

    private static func project(_ root: URL, channel: String) throws {
        let guest = VillageRuntime { (SceneFile(support: root), channel) }
        guest.present(streets, now: now)
        let deadline = now + 6
        while now < deadline {
            step()
            guest.renew()
            guest.sample(now)
            if guest.state.neighbourhood.society.invitation?.day == 2 { break }
        }
        precondition(guest.playing && guest.projection && guest.state.neighbourhood.society.invitation?.day == 2)
        let snapshot = guest.state
        guest.rest(now)
        try JSONEncoder().encode(snapshot).write(to: root.appendingPathComponent("projection.json"))
    }

    private static func dinner(_ input: VillageState) -> VillageState {
        var copy = input
        copy.advance(43200+13*1800+900-input.elapsed, streets: streets)
        return copy
    }
}
