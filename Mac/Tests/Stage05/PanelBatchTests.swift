import AppKit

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

    /// A returning market replaces a projection of the two wings. The
    /// camera change can fall between alarms, just after a pickup. Keep
    /// the new request pending so a fast reply cannot conceal a stale pose.
    static func returningMarket() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = SceneFile(support: root)
        let channel = "Stillwick.Test." + UUID().uuidString
        let wings = District([.west, .east])
        var state = VillageState(seed: 1, streets: wings)
        state.advance(state.schedule.take - 30, streets: wings)
        var issued = 0.0
        let owner = ScenePublisher(file: file, channel: channel, eligible: { $0 == wings },
            take: { ticket, streets, time in
                issued = time
                return SceneEnvelope(ticket: ticket, issued: time, streets: streets, state: state)
            }, advance: { _, _, _ in })
        let client = VillageRuntime { (file, channel) }
        defer { client.close(); owner.close() }
        client.present(wings, now: ProcessInfo.processInfo.systemUptime)
        wait { client.playing }
        precondition(client.projection && client.state == state && client.state.goods.stool == 4)

        client.present([.west, .east], now: issued + 0.875)
        var expected = state
        expected.advance(52, streets: wings)
        let held = client.state
        client.sample(issued + 1.5)
        guard client.waiting, !client.playing, held == expected, client.state == held,
              held.goods.forge == 4, held.goods.stool == 0 else {
            print("Returning market expected", expected.elapsed, "held", held.elapsed,
                  "while waiting", client.state.elapsed)
            exit(1)
        }
        print("Returning market froze both wings after pickup at tick", held.elapsed)
    }

    static func cornerHandoff() {
        var corner = SaverActivity()
        precondition(!corner.permits(at: 88, idle: 30))
        corner.start(at: 90)
        precondition(corner.permits(at: 90.7, idle: 0.45))
        for second in 91...710 { precondition(corner.permits(at: Double(second), idle: Double(second - 90))) }
        precondition(!corner.permits(at: 711, idle: 0.4))
        corner.end()
        precondition(!corner.permits(at: 712, idle: 625))
        corner.start(at: 713)
        precondition(corner.permits(at: 714, idle: 1))
        precondition(!corner.permits(at: 718, idle: 5))
        corner.start(at: 719)
        precondition(!corner.permits(at: 732, idle: 13))

        let events = DesktopEvents()
        defer { events.stop() }
        var active = false
        events.fullSaverChanged = { active = $0 }
        events.update(.init("com.apple.screensaver.didstart"))
        events.update(.init("com.apple.screenIsLocked"))
        precondition(active && !events.awake)
        events.update(.init("com.apple.screenIsUnlocked"))
        precondition(!active && events.awake)
        events.update(.init("com.apple.screensaver.didstart"))
        precondition(active && !events.awake)
        events.update(NSWorkspace.screensDidSleepNotification)
        events.update(.init("com.apple.screensaver.didstop"))
        events.update(.init("com.apple.screenIsUnlocked"))
        precondition(!active && !events.awake)
        events.update(NSWorkspace.screensDidWakeNotification)
        precondition(events.awake)
        print("Hot corner, input veto, inactive lock screen and fresh saver interval passed")
    }

    // Exercise the real run loop separately from the ordering checks.
    // A busy machine may deliver this late. The callback must still run once.
    static func scheduledDelivery() {
        let batch = PanelBatch()
        var deliveries = 0
        batch.collect {
            deliveries += 1
        }
        batch.collect { preconditionFailure("Replaced the initial callback") }
        wait { !batch.pending }
        precondition(deliveries == 1)
    }

    static func main() throws {
        scheduledDelivery()
        returningMarket()
        cornerHandoff()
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
        // Hold each timer off the run loop until both display callbacks
        // have arrived. The notification transport and file I/O remain real.
        var scheduled = [Timer]()
        let batch = PanelBatch { scheduled.append($0) }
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
        precondition(scheduled.count == 100 && scheduled.allSatisfy { !$0.isValid })
        scheduled.removeAll()
        for first in [StreetPanel.market, .east] {
            let startCount = requests.count
            panels = [first]
            let earliest = Date(timeIntervalSinceNow: 0.12)
            changed()
            precondition(batch.pending && !owner.busy && scheduled.count == 1)
            let firstTimer = scheduled[0]
            precondition(firstTimer.fireDate >= earliest && firstTimer.fireDate <= Date(timeIntervalSinceNow: 0.12))
            panels = [first, first == .east ? .market : .east]
            changed()
            precondition(scheduled.count == 1 && scheduled[0] === firstTimer && firstTimer.isValid)
            scheduled.removeFirst().fire()
            wait { renewals == startCount + 1 && replies.count == renewals && transitions.last == true }
            precondition(requests.count == startCount + 1 && requests.last == .east)
            precondition(replies.last?.state == state && !batch.pending)
            panels.removeLast()
            changed()
            precondition(batch.pending && scheduled.count == 1)
            let withdrawn = scheduled.removeFirst()
            panels = []
            changed()
            precondition(!withdrawn.isValid)
            withdrawn.fire()
            precondition(requests.count == startCount + 1)
            wait { releases == startCount + 1 && transitions.last == false }
            precondition(!owner.busy && !batch.pending)
        }
        // A genuine change in demand must still propagate.
        panels = [.market]
        changed()
        precondition(scheduled.count == 1 && scheduled[0].isValid)
        scheduled.removeFirst().fire()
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
