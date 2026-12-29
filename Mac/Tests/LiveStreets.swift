import AppKit
import AVFoundation

extension LivePlayback {
    /// One real-time round and a second outing. Hide and return a street
    /// only after the travellers have committed to their paths. A reference
    /// with uninterrupted demand must therefore yield the same state.
    static func testStreets() async throws {
        let trial = ProjectionTrial(panels: [.west, .market, .east], seed: 1)
        defer { trial.close() }
        trial.inaccessible = false
        let all: District = [.east, .west]
        var seed = trial.state
        let events = seed.advance(seed.schedule.offer - 60, streets: all)
        guard seed.job.visit == .east && seed.job.smith == .west else { throw Failure("Unexpected first outing") }
        try VillageLedger(directory: trial.root).commit(seed, events: events)

        let renewal = trial.renewals()
        defer { renewal.cancel() }
        var admissions = [VillageState]()
        let render = trial.runtime.changed
        trial.runtime.changed = { [weak trial] in
            if let trial { admissions.append(trial.runtime.state) }
            render?()
        }
        func open(_ saved: VillageState) throws -> VillageRuntime {
            let owner = VillageRuntime { nil }
            try owner.activate(support: trial.root, channel: trial.channel, streets: all) {
                !$0.visible.isEmpty && PowerPolicy.permitsMotion
            }
            guard owner.state == saved else { throw Failure("A restart changed the saved route") }
            return owner
        }
        var owner = try open(seed)
        defer { owner.close() }
        var trace = LiveStreetTrace()
        let start = ProcessInfo.processInfo.systemUptime
        func check(_ state: VillageState) throws {
            var expected = seed
            expected.advance(state.elapsed - seed.elapsed, streets: all)
            guard expected == state && state.valid else { throw Failure("Different village at tick \(state.elapsed)") }
        }
        func launch(reversed: Bool) async throws {
            let saved = owner.state
            let count = admissions.count
            _ = try await trial.connected(reversed: reversed)
            guard admissions.count == count + 1, admissions.last == saved else {
                throw Failure("Did not reopen at the exact saved position")
            }
            print("Three projected streets opened at", saved.elapsed, "reversed", reversed)
            fflush(stdout)
        }
        func watch(_ views: [SkygardenView], until ready: (VillageState) -> Bool) async throws {
            while !ready(trial.runtime.state) {
                try await Task.sleep(for: .milliseconds(250))
                let state = trial.runtime.state
                guard owner.reserved, owner.failure == nil, trial.runtime.playing, trial.runtime.projection,
                      abs(owner.state.elapsed - state.elapsed) < 120,
                      ProcessInfo.processInfo.systemUptime - start < 300 else {
                    throw Failure("Lost the shared clock or exceeded five minutes")
                }
                try check(owner.state)
                try check(state)
                try trace.observe(views, state: state)
            }
        }
        func withdrawAndReturn(_ panel: StreetPanel) async throws {
            let leaving = trial.views.first { $0.panel == panel }!
            let kept = trial.views.filter { $0 !== leaving }
            let index = trial.requests.count
            let count = admissions.count
            leaving.stop()
            guard leaving.video.player == nil, trial.runtime.waiting,
                  kept.allSatisfy({ $0.video.player?.isMuted == true && $0.video.player?.rate == 0 }) else {
                throw Failure("Failed to hold neighbours on withdrawal")
            }
            let first = try await trial.admitted(kept, after: index)
            let at = trial.runtime.state.elapsed
            try await watch(kept) { $0.elapsed >= at + 90 }
            leaving.play(sound: false)
            let next = try await trial.admitted(trial.views, after: index + 1)
            guard first != next, admissions.count == count + 2, admissions.last!.elapsed > at,
                  trial.requests.last?.1 == all else { throw Failure("Reused an old presentation") }
            print("Rejoined", panel.rawValue, "at", admissions.last!.elapsed)
            fflush(stdout)
        }
        func dismiss() async throws -> VillageState {
            let count = trial.requests.count
            for view in trial.views {
                view.stop()
                try await Task.sleep(for: .milliseconds(24))
            }
            try await trial.ended(0)
            try await wait("Owner retained the empty street") { !owner.reserved }
            let paused = owner.state
            try await Task.sleep(for: .milliseconds(600))
            guard owner.state == paused, !owner.playing, count == trial.requests.count else {
                throw Failure("Staggered dismissal created extra work")
            }
            try check(paused)
            owner.close()
            let saved = try VillageLedger(directory: trial.root).restore()
            guard saved == paused else { throw Failure("Final checkpoint did not match the paused owner") }
            return paused
        }

        try await launch(reversed: false)
        try await watch(trial.views) { $0.phase >= $0.schedule.departure + 420 }
        try await withdrawAndReturn(.market)
        let paused = try await dismiss()
        guard paused.goods.forge == 4, paused.schedule.smithAway.contains(paused.phase),
              paused.schedule.activity(at: paused.phase).action == .east else {
            throw Failure("Did not pause mid-journey")
        }
        owner = try open(paused)
        try await launch(reversed: true)
        try await watch(trial.views) { $0.round == 1 && $0.phase >= $0.schedule.counterTurn + 540 }
        guard owner.state.job.visit == .west, owner.state.job.smith == .east else {
            throw Failure("Did not swap the two streets")
        }
        try await withdrawAndReturn(.west)
        let phase = trial.runtime.state.phase
        try await watch(trial.views) { $0.phase > phase + 300 }
        let final = try await dismiss()
        guard final.goods.forge == 8, final.round == 1, admissions.count == 6,
              Set(trial.requests.map { $0.0 }).count == 6 else { throw Failure("Unexpected delivery or generation") }
        try trace.verify()
        print("Six admissions, both wings, mid-walk restart and eight rolls passed at tick", final.elapsed)
    }
}
