import AppKit
import AVFoundation

extension LivePlayback {
    /// Observe decoded audio on real market items at zero test volume. The
    /// view's preference stays off so a replacement queue always starts muted.
    static func testAudioFlow(_ views: [SkygardenView]) async throws {
        guard let market = views.first(where: { $0.panel == .market }) else {
            throw Failure("Need the market display")
        }
        let session = VillageSession.shared
        func start() async throws {
            views.forEach { $0.play(sound: false) }
            try await wait("Silent players did not start") {
                views.allSatisfy { $0.video.isReadyForDisplay && $0.video.player?.rate == 1 &&
                    $0.video.player?.isMuted == true }
            }
        }
        try await start()
        guard let queue = market.video.player as? AVQueuePlayer, let first = queue.currentItem,
              let next = queue.items().dropFirst().first else { throw Failure("Missing market replicas") }
        queue.volume = 0
        defer { queue.isMuted = true }
        let before = LiveAudioMeter(), after = LiveAudioMeter()
        try await before.attach(to: first)
        try await after.attach(to: next)

        func checkOutput() throws {
            guard market.video.player === queue, queue.volume == 0, queue.rate == 1,
                  views.filter({ $0 !== market }).allSatisfy({ $0.video.player?.isMuted == true }),
                  PowerPolicy.permitsMotion else { throw Failure("Player, volume or power changed") }
        }
        func measure(_ meter: LiveAudioMeter, item: AVPlayerItem, phase: String) async throws {
            try checkOutput()
            queue.isMuted = false
            defer { queue.isMuted = true }
            // Ignore pre-roll. Count only newly delivered buffers belonging
            // to this item and wait for the playhead to cross their timestamps.
            let position = queue.currentTime()
            guard position.isNumeric else { throw Failure("Invalid market time") }
            let start = Int(position.seconds * 1000)
            let initial = meter.hits
            var firstSignal: (time: Int, hits: Int)?, lastTime: Int?
            for _ in 0..<100 {
                try await Task.sleep(for: .milliseconds(50))
                try checkOutput()
                guard queue.currentItem === item else { throw Failure("Unexpected item switch") }
                let hits = meter.hits, stamp = meter.milliseconds
                if hits > initial && stamp >= start {
                    if firstSignal == nil { firstSignal = (stamp, hits) }
                    if let firstSignal, lastTime == nil, hits >= firstSignal.hits + 3,
                       stamp - firstSignal.time >= 250 { lastTime = stamp }
                }
                if let firstSignal, let lastTime, queue.currentTime().seconds * 1000 >= Double(lastTime) {
                    print(phase, "nonzero PCM spanning", lastTime - firstSignal.time, "ms at zero test volume")
                    return
                }
            }
            throw Failure("No fresh signal during \(phase), calls \(meter.count), signal \(meter.hits), stamp \(meter.milliseconds)")
        }

        try await measure(before, item: first, phase: "Before pause")
        session.settle(holding: views)
        try await Task.sleep(for: .seconds(1))
        let counts = [before.count, after.count], time = queue.currentTime(), frozen = session.runtime.state
        try await Task.sleep(for: .seconds(2))
        guard session.resting, queue.currentTime() == time, queue.isMuted, queue.rate == 0,
              counts == [before.count, after.count], session.runtime.state == frozen else {
            throw Failure("Audio or village activity continued during hold")
        }
        try await start()
        print("Two seconds of stillness without tap callbacks")
        try await measure(before, item: first, phase: "After resume")
        for _ in 0..<54 {
            try checkOutput()
            if queue.currentItem === next && queue.currentTime().seconds > 0.1 { break }
            try await Task.sleep(for: .seconds(1))
        }
        guard queue.currentItem === next else { throw Failure("Missing natural market rollover") }
        try await measure(after, item: next, phase: "After natural rollover")
        print("Silent hold and market audio flow passed")
    }
}
