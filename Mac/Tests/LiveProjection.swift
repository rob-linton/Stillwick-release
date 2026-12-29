import AppKit
import AVFoundation

/// An offscreen full-size market and quay consume the real scene protocol.
/// Test messages and the only scene file live on an isolated, random channel.
@MainActor
final class ProjectionTrial {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let channel = "Stillwick.Test." + UUID().uuidString
    let state = VillageState(seed: 71, streets: .east)
    var inaccessible = true
    var file: SceneFile { SceneFile(support: root) }
    lazy var runtime = VillageRuntime { [unowned self] in
        guard !self.inaccessible else { throw SceneFile.Failure.unsafe }
        return (self.file, self.channel)
    }
    lazy var session = VillageSession(runtime: runtime)
    private var windows = [NSWindow]()
    private(set) var views = [SkygardenView]()
    private var stops = 0
    private var stoppedEarly = false
    private var players = [AVQueuePlayer]()
    private(set) var requests = [(UUID, District)]()
    private(set) var pulses = [UUID]()
    private(set) var acknowledgements = [UUID]()
    lazy var signals = SceneSignals(channel: channel, listen: [.request, .pulse, .ack]) {
        [weak self] kind, ticket, streets in
        if kind == .request { self?.requests.append((ticket, streets)) }
        else if kind == .ack { self?.acknowledgements.append(ticket) }
        else { self?.pulses.append(ticket) }
    }

    init() {
        _ = signals
        for (panel, size) in [(StreetPanel.market, CGSize(width: 1728, height: 1117)),
                              (.east, CGSize(width: 3440, height: 1440))] {
            let rect = CGRect(origin: .zero, size: size)
            let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            let view = SkygardenView(frame: rect, session: session)
            view.show(panel)
            window.contentView = view
            view.layoutSubtreeIfNeeded()
            view.playbackFailed = { [weak self] in
                guard let self else { return }
                self.stops += 1
                if !self.detached { self.stoppedEarly = true }
            }
            views.append(view)
            windows.append(window)
        }
    }

    private func actors(_ view: SkygardenView) -> Bool {
        view.layer?.sublayers?.contains { $0.name?.hasPrefix("Stillwick.") == true } == true
    }

    var detached: Bool {
        session.visible.isEmpty && views.allSatisfy { $0.video.player == nil && !actors($0) }
            && players.allSatisfy { $0.isMuted && $0.rate == 0 && $0.items().isEmpty }
    }

    func close() {
        session.settle(removing: views)
        for window in windows { window.contentView = nil; window.close() }
        try? FileManager.default.removeItem(at: root)
    }

    func owner() -> ScenePublisher {
        ScenePublisher(file: file, channel: channel, eligible: { _ in true },
            take: { [state] ticket, streets, now in
                SceneEnvelope(ticket: ticket, issued: now, streets: streets, state: state)
            }, advance: { _, _, _ in })
    }

    func renewals() -> Task<Void, Never> {
        Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(500))
                if !Task.isCancelled { runtime.renew() }
            }
        }
    }

    func start(reversed: Bool = false) async throws {
        stops = 0
        players.removeAll()
        views[reversed ? 1 : 0].play(sound: false)
        try await Task.sleep(for: .milliseconds(36))
        views[reversed ? 0 : 1].play(sound: false)
    }

    func connected(reversed: Bool = false) async throws -> UUID {
        let index = requests.count
        try await start(reversed: reversed)
        try await LivePlayback.wait("Two projected streets did not appear", attempts: 160) {
            self.views.allSatisfy { self.actors($0) && $0.video.player?.rate == 1 && $0.video.isReadyForDisplay }
        }
        players = views.compactMap { $0.video.player as? AVQueuePlayer }
        guard players.count == 2, players.allSatisfy({ $0.isMuted }),
              requests.count == index + 1, requests[index].1 == .east, runtime.projection,
              runtime.playing, runtime.state.village == state.village,
              LiveResources().rss < 2300 && PowerPolicy.permitsMotion
        else { throw Failure("Wrong projected generation, player, or resource limit") }
        return requests[index].0
    }

    func ended(_ expected: Int) async throws {
        try await LivePlayback.wait("Projection did not release all clients") {
            self.stops >= expected && self.session.resting
        }
        guard stops == expected, !stoppedEarly, detached, !runtime.waiting, !runtime.projection else {
            throw Failure("Host notified before withdrawal, duplicate stop or retained resources")
        }
    }
}

extension LivePlayback {
    static func testProjection() async throws {
        let trial = ProjectionTrial()
        defer { trial.close() }
        let renewal = trial.renewals()
        defer { renewal.cancel() }

        // Discovery can fail before any reader exists. The next launch
        // should be able to recover without replacing the host process.
        try await trial.start()
        try await trial.ended(2)
        trial.inaccessible = false
        try await trial.start()
        try await wait("No request on retry") { trial.requests.count == 1 }
        let token = trial.requests[0].0
        try trial.file.publish(SceneEnvelope(ticket: token, issued: ProcessInfo.processInfo.systemUptime,
                                            streets: .east, state: trial.state))
        trial.signals.send(.ready, token)
        try await wait("No confirmation of file read") { trial.pulses.contains(token) }
        try await Task.sleep(for: .milliseconds(200))
        guard trial.runtime.waiting, trial.views.allSatisfy({ $0.video.player == nil }) else {
            throw Failure("Unacknowledged scene started playback")
        }
        trial.signals.send(.revoke, token)
        try await trial.ended(2)
        trial.signals.send(.ack, token)
        trial.signals.send(.ready, token)
        print("Unavailable storage, withheld acknowledgement and cancelled starts passed")

        var publisher: ScenePublisher? = trial.owner()
        let first = try await trial.connected()
        publisher?.revoke()
        try await trial.ended(2)
        let next = try await trial.connected()
        guard next != first else { throw Failure("Replayed generation") }
        weak var retired = publisher
        publisher = nil
        try await wait("Publisher retained after exit") { retired == nil }
        try await trial.ended(2)
        let frozen = trial.runtime.state
        trial.signals.send(.ack, next)
        trial.signals.send(.ready, next)
        try await Task.sleep(for: .milliseconds(250))
        guard trial.detached, trial.runtime.state == frozen else { throw Failure("Dead owner revived") }
        print("Paired revocation, silent publisher exit and delayed replies passed")

        publisher = trial.owner()
        let pair = try await trial.connected()
        publisher = nil
        let index = trial.requests.count
        trial.views[1].stop()
        try await wait("No request from remaining market") { trial.requests.count > index }
        let (market, district) = trial.requests[index]
        trial.signals.send(.revoke, pair)
        trial.signals.send(.ack, pair)
        try await Task.sleep(for: .milliseconds(200))
        guard district == [], market != pair, trial.runtime.waiting,
              trial.views[0].video.player?.rate == 0, trial.views[0].video.player?.isMuted == true,
              trial.views[1].video.player == nil else { throw Failure("Stale reply changed pending market") }
        trial.signals.send(.revoke, market)
        try await trial.ended(1)
        print("Withdrawn wing, held neighbour and replacement generation passed")
    }
}
