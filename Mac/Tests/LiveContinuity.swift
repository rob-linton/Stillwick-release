import AppKit

extension LivePlayback {
    /// Use the actual writer and both view lifetimes, with a disposable
    /// ledger, private notification channel and simulated host eligibility.
    static func testContinuity() async throws {
        let trial = ProjectionTrial()
        defer { trial.close() }
        trial.inaccessible = false
        var seed = trial.state
        let events = seed.advance(seed.schedule.take - 45, streets: .east)
        guard seed.goods.stool == 4 && seed.goods.forge == 0 else { throw Failure("Missing delivery setup") }
        try VillageLedger(directory: trial.root).commit(seed, events: events)

        func open(_ expected: VillageState) throws -> VillageRuntime {
            let owner = VillageRuntime { nil }
            try owner.activate(support: trial.root, channel: trial.channel, streets: .east) { $0 == .east }
            guard owner.state == expected else { throw Failure("Changed saved clock, job or stock") }
            return owner
        }
        var received = [VillageState]()
        let render = trial.runtime.changed
        trial.runtime.changed = { [weak trial] in
            if let trial { received.append(trial.runtime.state) }
            render?()
        }

        func launch(_ owner: VillageRuntime, reversed: Bool) async throws {
            let frozen = owner.state
            let index = received.count
            let ticket = try await trial.connected(reversed: reversed)
            guard received.count == index + 1, received[index] == frozen, owner.reserved,
                  owner.failure == nil else { throw Failure("Did not resume the owner's exact snapshot") }
            // Both views can finish loading before the first renewal. Wait
            // for the owner's reply to it before testing expiry or shutdown.
            try await wait("No confirmed progress after launch") {
                owner.reserved && owner.state.elapsed > frozen.elapsed &&
                    trial.acknowledgements.filter { $0 == ticket }.count >= 2
            }
        }
        let owner = try open(seed)
        let renewal = trial.renewals()
        defer { renewal.cancel() }
        try await launch(owner, reversed: false)
        try await wait("Delivery failed to reach both clocks") {
            owner.state.goods.forge == 4 && trial.runtime.state.goods.forge == 4
        }
        trial.session.settle(removing: trial.views)
        try await trial.ended(0)
        try await wait("Owner failed to stop on dismissal") { !owner.reserved }
        let stopped = owner.state
        try await Task.sleep(for: .milliseconds(750))
        guard owner.state == stopped, !owner.playing else { throw Failure("Time advanced when both views left") }
        print("Companion paused at tick", stopped.elapsed, "with four rolls delivered")

        try await launch(owner, reversed: true)
        renewal.cancel()
        await renewal.value
        try await Task.sleep(for: .milliseconds(200))
        let confirmed = owner.state
        try await trial.ended(2)
        try await wait("Expired generation retained writer") { !owner.reserved }
        guard confirmed == owner.state, confirmed.elapsed > stopped.elapsed else {
            throw Failure("Owner paid for time after its last confirmed pulse")
        }
        owner.close()
        let replacement: VillageRuntime
        do {
            replacement = try withExtendedLifetime(owner) { try open(confirmed) }
        } catch VillageLedger.Failure.busy {
            throw Failure("Closed companion still owns the writer lock")
        }
        let again = trial.renewals()
        defer { again.cancel() }
        try await launch(replacement, reversed: false)
        guard !owner.reserved, owner.state == confirmed else {
            throw Failure("Closed companion accepted the new request")
        }
        replacement.close()
        try await trial.ended(2)
        let final = replacement.state
        var expected = seed
        expected.advance(final.elapsed - seed.elapsed, streets: .east)
        let saved = try VillageLedger(directory: trial.root).restore()
        guard final.elapsed > confirmed.elapsed, final == saved, final == expected,
              final.goods.forge == 4, final.goods.stool == 0 else {
            throw Failure("Paused handoff or relaunch changed a delivery")
        }
        print("Three paired starts, expiry at", confirmed.elapsed, "and ledger reopen at", final.elapsed, "passed")
    }
}
