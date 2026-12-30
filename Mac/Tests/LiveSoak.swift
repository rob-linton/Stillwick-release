import AppKit

/// In-process owner and two offscreen views. Only this opt-in host samples
/// once a second. No display settings, preferences or real saves are used.
extension LivePlayback {
    static func testSoak() async throws {
        let trial = ProjectionTrial()
        trial.inaccessible = false
        defer { trial.close() }
        let seed = trial.state
        try VillageLedger(directory: trial.root).commit(seed, events: [])
        var admissions = [VillageState]()
        let render = trial.runtime.changed
        trial.runtime.changed = { [weak trial] in
            if let trial { admissions.append(trial.runtime.state) }
            render?()
        }
        let limit = Date(timeIntervalSinceNow: 31 * 60)
        var saved = seed
        for pass in 1...3 {
            let owner = VillageRuntime { nil }
            defer { owner.close() }
            try owner.activate(support: trial.root, channel: trial.channel, streets: .east) {
                $0 == .east && PowerPolicy.permitsMotion
            }
            guard owner.state == saved else { throw Failure("Writer reopened the wrong checkpoint") }
            let renewals = trial.renewals()
            defer { renewals.cancel() }
            let ticket = try await trial.connected(reversed: pass == 2)
            guard admissions.count == pass, admissions.last == saved,
                  trial.requests.count == pass, Set(trial.requests.map(\.0)).count == pass else {
                throw Failure("New presentation skipped or repeated its starting tick")
            }
            print("Paired start", pass, "tick", saved.elapsed, "delivered", saved.goods.forge, LiveResources())
            fflush(stdout)
            var trace = SoakTrace(start: saved, readyAt: owner.state.elapsed)
            let started = ProcessInfo.processInfo.systemUptime
            var minute = 0
            while true {
                try await Task.sleep(for: .seconds(1))
                let now = ProcessInfo.processInfo.systemUptime
                guard Date() < limit, owner.reserved, owner.failure == nil,
                      trial.runtime.projection, trial.runtime.playing, trial.requests.count == pass,
                      trial.acknowledgements.last == ticket, trial.session.visible.count == 2 else {
                    throw Failure("Lost the projection or exceeded 31 minutes")
                }
                try trace.sample(trial.views, writer: owner.state, reader: trial.runtime.state, at: now)
                let elapsed = now - started
                if Int(elapsed / 60) > minute {
                    minute += 1
                    print("Minute", (pass - 1) * 10 + minute, "tick", owner.state.elapsed, LiveResources())
                    fflush(stdout)
                }
                if elapsed >= 600 { break }
            }
            try trace.finish()
            trial.session.settle(removing: trial.views)
            renewals.cancel()
            await renewals.value
            try await trial.ended(0)
            try await wait("Writer retained a dismissed pair") { !owner.reserved }
            let stopped = owner.state
            try await Task.sleep(for: .seconds(1))
            guard owner.state == stopped, !owner.playing, owner.failure == nil,
                  trial.detached, trial.session.resting, stopped.elapsed > saved.elapsed else {
                throw Failure("Activity continued after dismissal")
            }
            owner.close()
            // Recompute from the original village on each pass, independent
            // of the prior checkpoint and both clocks' sampling intervals.
            var expected = seed
            let events = expected.advance(stopped.elapsed, streets: .east)
            let deliveries = events.filter { $0.event == .received }.count
            guard stopped == expected, stopped.goods.forge == deliveries * 4,
                  try VillageLedger(directory: trial.root).restore() == stopped else {
                throw Failure("Wrong stock, route or saved tick after dismissal")
            }
            saved = stopped
            print("Detached", pass, "tick", saved.elapsed, "deliveries", deliveries, LiveResources())
            fflush(stdout)
        }
        print("Three ten-minute presentations, two returns and three ledger checks passed")
    }
}
