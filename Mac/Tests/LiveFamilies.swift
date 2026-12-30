import AppKit
import AVFoundation

extension LivePlayback {
    /// Exercise four simultaneous family books, the original workers and
    /// the resident films. This owner uses a private, disposable register.
    static func testFamilies(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let streets = District(views.map(\.panel))
        var initial = VillageState(seed: 1, streets: streets)
        initial.setPace(.generations)
        var receipts = [Receipt]()
        for _ in 0..<240 {
            if initial.familyScene.first?.occasion == .wedding { break }
            receipts += initial.advance(NeighbourShift.duration, streets: streets)
        }
        guard let gathering = initial.familyScene.first, gathering.occasion == .wedding else {
            throw Failure("No four-person gathering")
        }
        try VillageLedger(directory: root).commit(initial, events: receipts)
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString,
                                     streets: streets) { _ in false }
        var samples = [Double](), frames = [String: Set<CGRect>]()
        let start = CACurrentMediaTime()
        var ready = start, cpu = clock()
        views.forEach { $0.play(sound: false) }
        while session.runtime.state.elapsed < initial.elapsed + 975 {
            try await Task.sleep(for: .milliseconds(125))
            guard CACurrentMediaTime()-start < 34, PowerPolicy.permitsMotion else { throw Failure("Interrupted wedding") }
            if session.runtime.state.elapsed < initial.elapsed + 180 { cpu = clock(); ready = CACurrentMediaTime(); continue }
            samples.append(LiveResources().footprint)
            for view in views {
                guard view.video.player?.isMuted == true else { throw Failure("Unexpected audio") }
                for layer in view.layer?.sublayers ?? [] where !layer.isHidden {
                    guard let name = layer.name, name.hasPrefix("Stillwick.Family."),
                          let sprite = layer.sublayers?.first?.presentation(), sprite.contents != nil else { continue }
                    guard view.panel == gathering.panel else { throw Failure("Duplicate ceremony") }
                    frames[name, default: []].insert(sprite.contentsRect)
                }
            }
        }
        let load = 100 * Double(clock()-cpu) / Double(CLOCKS_PER_SEC) / (CACurrentMediaTime()-ready)
        print("Wedding cells", frames.mapValues(\.count), LiveResources())
        guard frames.count == 4, frames.values.allSatisfy({ $0.count >= 12 }), !samples.isEmpty else {
            throw Failure("Missing moving partner or witness")
        }
        print(String(format: "Wedding median %.1f MiB, CPU %.2f%% of one core", samples.sorted()[samples.count/2], load))
        try await traceRest(views, seconds: 8)
        let held = session.runtime.state
        views.forEach { $0.play(sound: false) }
        try await wait("Wedding did not resume", attempts: 180) {
            session.runtime.state.elapsed >= held.elapsed + 260
        }
        let resumed = session.runtime.state
        var reference = held
        reference.advance(resumed.elapsed-held.elapsed, streets: streets)
        guard reference == resumed && resumed.familyScene == held.familyScene else {
            throw Failure("Resumed ceremony changed")
        }
        print("Both partners, both witnesses, one ceremony, rest and resumption passed")
    }
}
