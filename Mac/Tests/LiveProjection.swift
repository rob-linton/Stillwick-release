import AppKit
import AVFoundation

/// Full-size offscreen streets consume the real scene protocol.
/// Test messages and the only scene file live on an isolated, random channel.
@MainActor
final class ProjectionTrial {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let channel: String
    let state: VillageState
    var inaccessible = true
    let file: SceneFile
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
        [weak self] signal in
        let kind = signal.kind, ticket = signal.ticket, streets = signal.streets
        if kind == .request { self?.requests.append((ticket, streets)) }
        else if kind == .ack { self?.acknowledgements.append(ticket) }
        else { self?.pulses.append(ticket) }
    }

    init(panels: [StreetPanel] = [.market, .east], seed: UInt64 = 71, peer: UUID? = nil) {
        channel = LivePeers.channel(peer ?? UUID())
        // Only the local root is removed in close(). A child reads
        // through the scene file owned by its parent.
        if let peer { file = SceneFile(support: LivePeers.directory(peer)) }
        else { file = SceneFile(support: root) }
        state = VillageState(seed: seed, streets: District(panels), id: peer ?? UUID())
        _ = signals
        for panel in panels {
            let size = panel == .market ? CGSize(width: 1728, height: 1117) : CGSize(width: 3440, height: 1440)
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
        let order = reversed ? Array(views.reversed()) : views
        for (index, view) in order.enumerated() {
            if index > 0 { try await Task.sleep(for: .milliseconds(36)) }
            view.play(sound: false)
        }
    }

    func connected(reversed: Bool = false) async throws -> UUID {
        let index = requests.count
        try await start(reversed: reversed)
        return try await admitted(views, after: index)
    }

    func admitted(_ active: [SkygardenView], after index: Int) async throws -> UUID {
        let panels = active.map(\.panel)
        try await LivePlayback.wait("Projected streets did not appear", attempts: 160) {
            self.requests.count > index && self.runtime.playing && active.allSatisfy {
                self.actors($0) && $0.video.player?.rate == 1 && $0.video.isReadyForDisplay
            }
        }
        let queues = active.compactMap { $0.video.player as? AVQueuePlayer }
        for queue in queues where !players.contains(where: { $0 === queue }) { players.append(queue) }
        guard queues.count == active.count, queues.allSatisfy({ $0.isMuted }),
              Set(session.visible) == Set(panels), requests.count == index + 1,
              requests[index].1 == District(panels), runtime.projection,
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
        trial.signals.send(.ack, token, number: 1)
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
        trial.signals.send(.ack, next, number: 1)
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
        trial.signals.send(.ack, pair, number: 1)
        try await Task.sleep(for: .milliseconds(200))
        guard district == [], market != pair, trial.runtime.waiting,
              trial.views[0].video.player?.rate == 0, trial.views[0].video.player?.isMuted == true,
              trial.views[1].video.player == nil else { throw Failure("Stale reply changed pending market") }
        trial.signals.send(.revoke, market)
        try await trial.ended(1)
        print("Withdrawn wing, held neighbour and replacement generation passed")
    }
}
