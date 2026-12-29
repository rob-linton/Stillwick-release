import AppKit

/// The app owns one durable agent. The saver runs only a deterministic
/// projection. With the app closed it keeps its own unsaved demonstration.
@MainActor
final class VillageRuntime {
    static let channel = "com.rob-linton.stillwick.stage5.scene"
    static let appID = "com.rob-linton.stillwick.desktop"
    private let remote = Bundle.main.bundleIdentifier == "com.apple.ScreenSaver.Engine.legacyScreenSaver"
    private var store: VillageStore?
    private var publisher: ScenePublisher?
    private var reader: SceneReader?
    private var lastSave = 0
    private var agent = VillageAgent(VillageState(seed: UInt64.random(in: 1...UInt64.max), streets: []), streets: [])
    private var projection = false
    private(set) var failure: String?
    private(set) var waiting = false
    var changed: (() -> Void)?
    var suspend: (() -> Void)?
    var state: VillageState { agent.state }
    var reserved: Bool { publisher?.busy == true || failure != nil }
    var playing: Bool { !reserved && !waiting && agent.clock.living }

    func activate() {
        guard store == nil else { return }
        do {
            guard let support = SceneFile.support else { throw VillageLedger.Failure.invalid }
            let store = try VillageStore(support: support)
            let streets = District(StreetPanel.layout(StreetPanel.screens.map(\.frame)))
            let saved = try store.restore(streets: streets)
            self.store = store
            lastSave = saved.elapsed
            agent = VillageAgent(saved, streets: streets)
            publisher = ScenePublisher(file: SceneFile(support: support), channel: Self.channel,
                eligible: { [weak self] district in self?.eligible(district) == true },
                take: { [weak self] ticket, streets, now in
                    guard let self else { return nil }
                    // The outgoing desktop and the new projection meet at
                    // the issue tick, before any window teardown work.
                    self.sample(now, pausing: true)
                    self.suspend?()
                    return SceneEnvelope(ticket: ticket, issued: now, streets: streets, state: self.state)
                }, advance: { [weak self] scene, now, stop in
                    guard let self else { return }
                    if !self.agent.clock.living { self.agent.start(scene.issued, streets: scene.streets) }
                    self.sample(now, pausing: stop)
                })
        } catch { fail("Village paused • Can’t open the save") }
    }

    private func eligible(_ streets: District) -> Bool {
        guard failure == nil, PowerPolicy.permitsMotion, InputAge.seconds > 0.1,
              NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.ScreenSaver.Engine")
                .contains(where: { !$0.isTerminated && $0.bundleURL?.path == "/System/Library/CoreServices/ScreenSaverEngine.app" })
        else { return false }
        let layout = Set(StreetPanel.layout(StreetPanel.screens.map(\.frame)))
        return streets.visible.allSatisfy { layout.contains($0.panel) }
    }

    func present(_ streets: District, now: Double) {
        guard !reserved else { return }
        if remote && (reader != nil || !NSRunningApplication.runningApplications(withBundleIdentifier: Self.appID).isEmpty) {
            guard let url = SceneFile.support else { fail("Scene unavailable"); return }
            if reader == nil {
                reader = SceneReader(file: SceneFile(support: url), channel: Self.channel) { [weak self] scene in
                    guard let self else { return }
                    self.waiting = false
                    guard let scene else { self.suspend?(); return }
                    self.agent = VillageAgent(scene.state, streets: scene.streets)
                    self.agent.start(scene.issued, streets: scene.streets)
                    self.changed?()
                }
            }
            waiting = true
            projection = true
            reader?.request(streets)
        } else {
            sample(now)
            agent.start(now, streets: streets)
        }
    }

    func renew() { reader?.renew() }

    /// A street that just disappeared must not earn a new departure while
    /// AppKit finishes ordering its neighbours. A projection needs fresh
    /// permission. A local clock can immediately use the remaining streets.
    func withdraw(to streets: District, now: Double) {
        if projection {
            reader?.finish()
            sample(now, pausing: true)
            waiting = true
        } else if playing {
            sample(now)
            agent.start(now, streets: streets)
        }
    }

    func sample(_ now: Double, pausing: Bool = false) {
        guard agent.clock.living else { return }
        let events = agent.update(now, pausing: pausing)
        guard let store, state.elapsed > lastSave,
              pausing || !events.isEmpty || state.elapsed - lastSave >= 600 else { return }
        lastSave = state.elapsed
        store.save(state, events) { [weak self] in self?.fail("Village paused • Can’t save progress") }
    }

    func rest(_ now: Double) {
        if !reserved { sample(now, pausing: true) }
        reader?.finish()
        reader = nil
        waiting = false
        if projection {
            agent = VillageAgent(VillageState(seed: state.seed, streets: []), streets: [])
            projection = false
        }
    }

    private func fail(_ message: String) {
        failure = message
        publisher?.revoke()
        suspend?()
    }

    func close() {
        publisher?.revoke()
        rest(ProcessInfo.processInfo.systemUptime)
        store?.flush()
    }
}
