import AppKit
import AVFoundation

extension LivePlayback {
    /// Compare the same two offscreen windows in one host. Keep even the
    /// empty player layers attached so that only their contents change.
    static func testWakeups(_ views: [SkygardenView]) async throws {
        guard let market = views.first(where: { $0.panel == .market }),
              let wing = views.first(where: { $0.panel != .market }) else {
            throw Failure("This comparison needs the market and a second display")
        }
        let pair = [market, wing]
        let session = VillageSession.shared
        let released = NSHashTable<AVPlayer>.weakObjects()

        func actors(_ view: SkygardenView) -> Bool {
            view.layer?.sublayers?.contains { $0.name?.hasPrefix("Stillwick.") == true } == true
        }
        func prepare() async throws {
            guard PowerPolicy.permitsMotion else { throw Failure("Power policy changed") }
            for view in pair { view.play(sound: false) }
            try await wait("Missing active village", attempts: 160) {
                pair.allSatisfy { actors($0) && $0.video.isReadyForDisplay &&
                    $0.video.player?.rate == 1 && $0.video.player?.isMuted == true }
            }
            session.settle(holding: pair)
        }
        func release(_ view: SkygardenView) throws {
            guard let player = view.video.player else { throw Failure("Missing paused movie") }
            released.add(player)
            view.stop()
        }
        func observe(_ label: String, _ held: [SkygardenView], frozen: Bool = false) async throws {
            // Allow the same drain interval in every condition. Weak
            // tracking detects any player retained after apparent removal.
            try await Task.sleep(for: .seconds(2))
            func matches() -> Bool {
                released.allObjects.isEmpty && pair.allSatisfy { view in
                    view.video.superlayer === view.layer && actors(view) == frozen &&
                        (view.video.player != nil) == held.contains(view)
                }
            }
            guard matches() else { throw Failure("Unexpected attachments before " + label) }
            print("Condition", label)
            try await measureRest(held, seconds: 60)
            guard matches() else { throw Failure("Attachments changed during " + label) }
        }

        try await observe("initial posters", [])
        try await prepare()
        try await observe("both films and still actors", pair, frozen: true)
        pair.forEach { $0.resident.detach() }
        try await observe("both films only", pair)
        try release(wing)
        try await observe("market only", [market])
        try release(market)
        try await observe("first dismissal", [])

        try await prepare()
        pair.forEach { $0.resident.detach() }
        try release(market)
        try await observe("wing only", [wing])
        try release(wing)
        try await observe("final dismissal", [])
        print("Controlled wakeup comparison passed")
    }
}
