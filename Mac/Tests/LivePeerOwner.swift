import AppKit

extension LivePeers {
    /// A private writer outlives the first two saver processes. Quit it
    /// during the third and let an independent owner recover the fourth.
    static func companion() async throws {
        let id = UUID()
        let root = directory(id)
        defer { try? FileManager.default.removeItem(at: root) }
        var seed = VillageState(seed: 71, streets: .east, id: id)
        let events = seed.advance(seed.schedule.take - 75, streets: .east)
        guard seed.goods.stool == 4 else { throw Failure("No pickup pending") }
        try VillageLedger(directory: root).commit(seed, events: events)

        func open(_ expected: VillageState) throws -> VillageRuntime {
            let owner = VillageRuntime { nil }
            try owner.activate(support: root, channel: channel(id), streets: .east) {
                $0 == .east && PowerPolicy.permitsMotion
            }
            guard owner.state == expected else { throw Failure("Ledger recovery changed the street") }
            return owner
        }
        var owner = try open(seed)
        defer { owner.close() }
        for step in Step.allCases {
            let before = owner.state
            if step == .restart { owner = try open(before) }
            try await launch(step, owner: owner)
            let paused = owner.state
            var expected = seed
            expected.advance(paused.elapsed - seed.elapsed, streets: .east)
            try await Task.sleep(for: .milliseconds(600))
            guard paused.elapsed > before.elapsed, expected == paused, paused == owner.state,
                  paused.goods.forge == 4, paused.goods.stool == 0, paused.valid else {
                throw Failure("Stock, route or clock changed after \(step)")
            }
            print(step.rawValue, "owner held", paused.elapsed, "forge", paused.goods.forge)
            fflush(stdout)
        }
        owner.close()
        guard try VillageLedger(directory: root).restore() == owner.state else {
            throw Failure("Last dismissal did not reach disk")
        }
        print("Four fresh AppKit players, lost peer, live owner exit and recovery passed")
    }

    private static func launch(_ step: Step, owner: VillageRuntime) async throws {
        let id = owner.state.village
        var stopped = false
        let control = SceneSignals(channel: channel(id) + ".control", listen: [.ready]) { message in
            guard step == .quitOwner, message.ticket == id, owner.reserved, !stopped else { return }
            owner.close()
            stopped = true
        }
        var admitted = [UUID](), pulses = [SceneSignal](), endings = [SceneSignal]()
        var confirmed: VillageState?
        let trace = SceneSignals(channel: channel(id), listen: [.request, .ack, .finish, .abandon]) { message in
            switch message.kind {
            case .request: admitted.append(message.ticket)
            case .ack:
                pulses.append(message)
                confirmed = owner.state
            default: endings.append(message)
            }
        }
        defer { withExtendedLifetime((control, trace)) {} }

        let process = Process()
        let argv = CommandLine.arguments
        process.executableURL = URL(fileURLWithPath: argv[0])
        process.arguments = [argv[1], "--peers", step.rawValue, id.uuidString, String(owner.state.elapsed)]
        try process.run()
        defer { if process.isRunning { process.terminate() } }
        try await LivePlayback.wait("Player failed to exit", attempts: 400) { !process.isRunning }
        guard process.terminationReason == .exit, process.terminationStatus == 0 else {
            throw Failure("Player \(step) exited with \(process.terminationStatus)")
        }
        let onExit = owner.state
        if step == .disconnect && !owner.reserved {
            throw Failure("Child did not leave a live reservation for expiry")
        }
        let dismissed = step == .dismiss || step == .restart
        try await LivePlayback.wait("Missing dismissal or unreleased lease") {
            !owner.reserved && (!dismissed || !endings.isEmpty)
        }
        guard admitted.count == 1, pulses.count >= 2,
              pulses.map(\.number) == Array(1...UInt64(pulses.count)),
              (pulses + endings).allSatisfy({ $0.ticket == admitted[0] }),
              !owner.playing, owner.failure == nil, stopped == (step == .quitOwner) else {
            throw Failure("Competing tickets or writer failure during \(step)")
        }
        if step == .disconnect || step == .quitOwner {
            guard confirmed == owner.state, onExit == owner.state,
                  !endings.contains(where: { $0.kind == .finish }),
                  step != .disconnect || endings.isEmpty else {
                throw Failure("Lost peer credited time beyond its last pulse")
            }
        } else if endings.map(\.kind) != [.finish] {
            throw Failure("Staggered dismissal did not finish exactly once")
        }
    }
}
