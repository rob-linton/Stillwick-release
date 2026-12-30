import AppKit
import AVFoundation

extension LivePlayback {
    /// Use a private owner and a test-only idle permit to reach a specific
    /// evening. Ordinary power, window and video guards still apply.
    static func testSocial(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let streets = District(views.map(\.panel))
        let evening = 43200 + 13*1800
        var initial = VillageState(seed: 71, streets: streets)
        let receipts = initial.advance(evening-1000, streets: streets)
        try VillageLedger(directory: root).commit(initial, events: receipts)
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString, streets: streets,
                                     decisionWorker: TeaWorker(permitted: { PowerPolicy.permitsMotion })) { _ in false }
        let begin = CACurrentMediaTime()
        var cpu = clock(), ready = begin
        var memory = [Double](), cells = [String: Set<CGRect>]()
        var seenTable = false
        views.forEach { $0.play(sound: false) }
        let first = evening + 885
        while session.runtime.state.elapsed < first {
            try await Task.sleep(for: .milliseconds(125))
            let tick = session.runtime.state.elapsed
            guard CACurrentMediaTime() - begin < 43, PowerPolicy.permitsMotion else { throw Failure("Interrupted tea") }
            if tick < evening-760 { cpu = clock(); ready = CACurrentMediaTime(); continue }
            memory.append(LiveResources().footprint)
            guard session.runtime.playing else { throw Failure("Stopped before tea") }
            if tick < evening+760 { continue }
            for view in views {
                for layer in view.layer?.sublayers ?? [] where !layer.isHidden {
                    guard let name = layer.name, let sprite = layer.sublayers?.first?.presentation(),
                          sprite.contents != nil else { continue }
                    if name == "Stillwick.TeaTable" && sprite.opacity > 0.9 { seenTable = true }
                    if ["Stillwick.Neighbour.tea","Stillwick.Neighbour.baker"].contains(name) {
                        cells[name, default: []].insert(sprite.contentsRect)
                    }
                }
            }
        }
        let elapsed = CACurrentMediaTime() - ready
        let load = 100 * Double(clock()-cpu)/Double(CLOCKS_PER_SEC)/elapsed
        guard cells.count == 2, cells.values.allSatisfy({ $0.count >= 6 }), seenTable,
              session.runtime.state.neighbourhood.society.invitation?.provider == TeaRanker.version
        else { throw Failure("Missing guest, tea service or movement") }
        print("Live cup and conversation cells", cells.mapValues(\.count))
        print(String(format: "Active median %.1f MiB over %d samples, CPU %.2f%% of one core", memory.sorted()[memory.count/2], memory.count, load))
        let queues = views.map { $0.video.player }
        try await traceRest(views, seconds: 8)
        let held = session.runtime.state
        views.forEach { $0.play(sound: false) }
        try await wait("Guest did not get back up", attempts: 180) {
            session.runtime.state.elapsed >= evening+1190
        }
        let resumed = session.runtime.state
        var reference = held
        reference.advance(resumed.elapsed-held.elapsed, streets: streets)
        guard reference == resumed,
              zip(views,queues).allSatisfy({ $0.video.player === $1 && $1?.rate == 1 && $1?.isMuted == true })
        else { throw Failure("Tea changed the clocks or replaced a movie") }
        print("One invitation, both queues reused, held at", held.elapsed, "resumed at", resumed.elapsed)
    }
}
