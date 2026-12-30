import AppKit
import AVFoundation

extension LivePlayback {
    /// Join the first repair through the regular owner and offscreen players.
    /// Only the approach to the appointment is advanced ahead of real time.
    static func testEconomy(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let streets = District(views.map(\.panel))
        let start = 6 * NeighbourShift.duration, impact = start + NeighbourShift.midpoint
        var reference = VillageState(seed: 71, streets: streets)
        let events = reference.advance(start + 420, streets: streets)
        guard let run = reference.neighbourhood.cartRun, run.action == .fit, run.start == start,
              let street = views.first(where: { $0.panel == run.street.panel }) else {
            throw Failure("Missing the first repair appointment")
        }
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        try VillageLedger(directory: root).commit(reference, events: events)
        session.runtime.localInvitations = false
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString,
                                     streets: streets) { _ in false }

        func stage(_ name: String) -> CALayer? {
            street.layer?.sublayers?.first { $0.name == "Stillwick." + name && !$0.isHidden }
        }
        func mender() -> CALayer? { stage("Mender")?.sublayers?.first }
        func pin() -> CALayer? {
            stage("Cart")?.sublayers?.first?.sublayers?.first { $0.name == "Stillwick.Cart.collar" }
        }
        func stationary(_ layer: CALayer) -> Bool {
            (layer.animationKeys()?.isEmpty ?? true) && (layer.sublayers ?? []).allSatisfy(stationary)
        }
        func checkLog(_ state: VillageState, _ kinds: [TradeFact.Kind]) throws {
            guard let archive = session.runtime.archive else { throw Failure("No repair register") }
            let rows = try archive.repairs(village: state.village, through: state.elapsed)
            let log = try rows.map { try JSONDecoder().decode(TradeFact.self, from: $0) }
            guard log == state.neighbourhood.trade?.facts.filter({ $0.repair == 1 }),
                  log.map(\.kind) == kinds else { throw Failure("Unexpected repair entries") }
        }

        views.forEach { $0.play(sound: false) }
        try await wait("Missing cart or carpenter", attempts: 160) {
            views.allSatisfy { $0.video.isReadyForDisplay && $0.video.player?.isMuted == true } &&
                pin()?.animation(forKey: "position") != nil && mender()?.animation(forKey: "contentsRect") != nil
        }
        let players = views.map { $0.video.player }
        try await wait("Carpenter never reached the hub", attempts: 160) {
            session.runtime.state.elapsed >= start + 570
        }
        guard let low = pin()?.presentation()?.position, let first = mender()?.presentation()?.contentsRect else {
            throw Failure("Missing live repair layers")
        }
        let running = ProcessInfo.processInfo.systemUptime
        let cpu = clock()
        try await wait("The pin or the carpenter did not move") {
            guard let lifted = pin()?.presentation()?.position, let next = mender()?.presentation()?.contentsRect else {
                return false
            }
            return lifted.y > low.y + 20 && next != first
        }
        try await wait("Missed the first strike") { session.runtime.state.elapsed >= start + 720 }
        let duration = ProcessInfo.processInfo.systemUptime - running
        let cost = Double(clock() - cpu) / Double(CLOCKS_PER_SEC)
        print("Raised the axle pin on", street.panel.rawValue, LiveResources())
        print(String(format: "Active %.2f s, CPU %.4f s (%.2f%% of one core, including probe)",
                     duration, cost, 100 * cost / duration))
        try await traceRest(views, seconds: 5)
        let paused = session.runtime.state
        guard (start + 720..<impact).contains(paused.elapsed), paused.neighbourhood.trade?.pins == 1,
              let cart = stage("Cart"), stationary(cart), let artisan = stage("Mender"), stationary(artisan),
              let contents = mender()?.contents else { throw Failure("Lost the unfinished repair at \(paused.elapsed)") }
        let frame = contents as! CGImage
        guard frame.width == 222, frame.height == 324 else { throw Failure("Repair sheet retained at rest") }
        try checkLog(paused, [.breakdown, .delayed, .forged])
        reference.advance(paused.elapsed - reference.elapsed, streets: streets)
        guard reference == paused else { throw Failure("The interrupted village diverged from its clock") }

        views.forEach { $0.play(sound: false) }
        try await wait("The carpenter did not resume") {
            mender()?.animation(forKey: "contentsRect") != nil && session.runtime.state.elapsed >= impact + 45
        }
        guard zip(views, players).allSatisfy({ view, player in
            view.video.player === player && player?.rate == 1 && player?.isMuted == true
        }) else { throw Failure("Lost a player during the repair") }
        print("Resumed the same", views.count, "muted players", LiveResources())
        session.settle(holding: views)
        let final = session.runtime.state
        reference.advance(final.elapsed - reference.elapsed, streets: streets)
        try checkLog(final, [.breakdown, .delayed, .forged, .fitted])
        session.runtime.close()
        guard reference == final, final.neighbourhood.trade?.pins == 0, final.neighbourhood.trade?.repairs == 1,
              try VillageLedger(directory: root).restore() == final else {
            throw Failure("Repair changed after saving and reopening")
        }
        print("Paused at", paused.elapsed, "and resumed through", final.elapsed, "with one fitted pin and an exact ledger")
    }
}
