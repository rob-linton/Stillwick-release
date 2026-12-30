import AppKit
import AVFoundation

/// A new AppKit process plays both muted streets on each launch. Its
/// only access to the parent's disposable ledger is the scene protocol.
@MainActor
enum LivePeers {
    enum Step: String, CaseIterable {
        case dismiss, disconnect, quitOwner, restart

        var reversed: Bool { self == .disconnect || self == .restart }
    }

    static func directory(_ id: UUID) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(id.uuidString)
    }

    static func channel(_ id: UUID) -> String { "Stillwick.Test." + id.uuidString }

    static func run() async throws {
        let args = CommandLine.arguments
        if args.count == 3 { return try await companion() }
        guard args.count == 6, let step = Step(rawValue: args[3]), let id = UUID(uuidString: args[4]),
              let tick = Int(args[5]), (0...10_000).contains(tick) else { throw Failure("Invalid peer arguments") }
        try await saver(step, id: id, tick: tick)
    }

    static func saver(_ step: Step, id: UUID, tick: Int) async throws {
        let trial = ProjectionTrial(peer: id)
        defer { trial.close() }
        trial.inaccessible = false
        var expected = trial.state
        expected.advance(tick, streets: .east)
        var snapshots = [VillageState]()
        let render = trial.runtime.changed
        trial.runtime.changed = { [weak trial] in
            if let trial { snapshots.append(trial.runtime.state) }
            render?()
        }
        let renewal = trial.renewals()
        defer { renewal.cancel() }
        let ticket = try await trial.connected(reversed: step.reversed)
        try await LivePlayback.wait("No shared progress after fresh launch") {
            trial.acknowledgements.filter { $0 == ticket }.count >= 2 && trial.runtime.state.goods.forge == 4
        }
        renewal.cancel()
        await renewal.value
        guard snapshots == [expected], trial.runtime.playing, trial.runtime.projection,
              trial.views.allSatisfy({ $0.video.player?.isMuted == true }),
              PowerPolicy.permitsMotion, LiveResources().rss < 2300 else {
            throw Failure("Wrong projected checkpoint, sound or resources on \(step)")
        }
        print("Child", getpid(), "opened at", tick, "reversed", step.reversed, LiveResources())
        fflush(stdout)
        switch step {
        case .disconnect:
            // Only this temporary player exits. Skip defer and AppKit
            // teardown so no finish message can hide a stranded lease.
            _exit(EXIT_SUCCESS)
        case .quitOwner:
            let control = SceneSignals(channel: trial.channel + ".control", listen: []) { _ in }
            control.send(.ready, id)
            try await trial.ended(2)
        case .dismiss, .restart:
            let ordered = step.reversed ? Array(trial.views.reversed()) : trial.views
            ordered[0].stop()
            try await Task.sleep(for: .milliseconds(30))
            ordered[1].stop()
            try await trial.ended(0)
        }
    }
}
