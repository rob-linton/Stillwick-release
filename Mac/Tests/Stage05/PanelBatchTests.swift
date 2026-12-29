import Foundation

/// Reproduce the independently ordered windows in the installed Mac host.
/// A launch may change the display set twice before the first scene arrives.
@main
@MainActor
struct PanelBatchTests {
    static func wait(until satisfied: () -> Bool) {
        let end = Date(timeIntervalSinceNow: 3)
        while !satisfied() && Date() < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
        }
        precondition(satisfied())
    }

    static func main() throws {
        // Simulate a late lock-screen start, then two successive full
        // savers. Old callbacks cannot borrow the second host's lifetime.
        var orphan = SaverHost()
        precondition(!orphan.admitRemote { nil })
        var original = SaverHost()
        var living = true
        precondition(original.admitRemote { { living } })
        precondition(original.admitRemote { fatalError("Repeated lookup") })
        living = false
        precondition(!original.admitRemote { { true } })
        var replacement = SaverHost()
        precondition(replacement.admitRemote { { true } })
        for elapsed in [0.25, 2, 60] {
            precondition(InputAge.permitsSaver(elapsed: elapsed, idle: elapsed + 0.01))
            precondition(!InputAge.permitsSaver(elapsed: elapsed, idle: elapsed - 0.1))
            precondition(!InputAge.permitsSaver(elapsed: elapsed, idle: .infinity))
        }
        // At 60 ticks/s the 120 ms startup batch can span a departure.
        // A panel withdrawn before it must not get the trip off camera.
        let runtime = VillageRuntime()
        runtime.present(.east, now: 0)
        let departure = runtime.state.schedule.departure
        let removed = Double(departure - 3) / 60 + 0.001
        for second in 1...Int(removed) { runtime.sample(Double(second)) }
        precondition(runtime.state.job.visit == .east)
        runtime.withdraw(to: [], now: removed)
        runtime.sample(removed + 0.12)
        precondition(runtime.state.phase > departure && runtime.state.job.visit == .market)
        runtime.rest(removed + 0.12)

        let support = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: support) }
        let file = SceneFile(support: support)
        let channel = "Stillwick.Test." + UUID().uuidString
        var state = VillageState(seed: 97, streets: .east)
        state.advance(state.schedule.offer, streets: .east)
        let batch = PanelBatch()
        var requests = [District](), replies = [SceneEnvelope]()
        var releases = 0, renewals = 0
        var pulseTime = 0.0, stopTime = 0.0
        let owner = ScenePublisher(file: file, channel: channel, eligible: { _ in true },
            take: { ticket, streets, time in
                requests.append(streets)
                return SceneEnvelope(ticket: ticket, issued: time, streets: streets, state: state)
            }, advance: { _, time, stopping in
                if stopping { releases += 1; stopTime = time }
                else { renewals += 1; pulseTime = time }
            })
        let client = SceneReader(file: file, channel: channel) { scene in
            guard let scene else { preconditionFailure("Unexpected revocation") }
            replies.append(scene)
        }
        let events = DesktopEvents()
        defer { events.stop() }
        var transitions = [Bool]()
        events.changed = { _, reset in if reset { transitions.append(owner.busy) } }
        var panels = [StreetPanel]()
        func changed() {
            if panels.isEmpty {
                batch.cancel()
                client.finish()
            } else {
                batch.collect { client.request(District(panels)) }
            }
        }

        // The OS may start one screen, then retract both before permission.
        for _ in 0..<100 {
            panels = [.market]
            changed()
            panels = []
            changed()
        }
        precondition(!batch.pending && !owner.busy)
        for first in [StreetPanel.market, .east] {
            let startCount = requests.count
            panels = [first]
            changed()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.036))
            precondition(batch.pending && !owner.busy)
            panels = [first, first == .east ? .market : .east]
            changed()
            wait { renewals == startCount + 1 && replies.count == renewals && transitions.last == true }
            precondition(requests.count == startCount + 1 && requests.last == .east)
            precondition(replies.last?.state == state && !batch.pending)
            panels.removeLast()
            changed()
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.024))
            panels = []
            changed()
            wait { releases == startCount + 1 && transitions.last == false }
            precondition(!owner.busy && !batch.pending)
        }
        // A genuine change in demand must still propagate.
        panels = [.market]
        changed()
        wait { renewals == 3 && replies.count == 3 }
        precondition(requests == [.east, .east, []])
        // Simulate a delayed finish racing an expired timer, without
        // delaying the real machine or leaving the reader subscribed.
        client.finish()
        owner.revoke(at: pulseTime + SceneEnvelope.lifetime + 0.1)
        precondition(stopTime == pulseTime)
        wait { releases == 3 && !owner.busy }
        print("Staggered starts, cancelled generations, single handoff and desktop release passed")
    }
}
