import AppKit

/// The app owns one durable agent. The saver runs only a deterministic
/// projection. With the app closed it keeps its own unsaved demonstration.
@MainActor
final class VillageRuntime {
    static let channel = "com.rob-linton.stillwick.stage23.scene"
    static let appID = "com.rob-linton.stillwick.desktop"
    typealias Source = (file: SceneFile, channel: String)
    private let source: () throws -> Source?
    private var store: VillageStore?
    private var tea: TeaWorker?
    private var lastLanguage: LanguageReading?
    private var lastCognition: CognitionTelemetry?
    var languageMode: LanguageMode = .automatic {
        didSet {
            guard oldValue != languageMode else { return }
            tea?.configure(languageMode)
            performanceChanged?(performance)
        }
    }
    var localInvitations = true {
        didSet {
            guard localInvitations != oldValue else { return }
            if !localInvitations { tea?.stop() }
            performanceChanged?(performance)
        }
    }
    private var publisher: ScenePublisher?
    private var activity = SaverActivity()
    private var reader: SceneReader?
    private var lastSave = 0
    private var agent = VillageAgent(VillageState(seed: UInt64.random(in: 1...UInt64.max), streets: []), streets: [])
    private(set) var projection = false
    var saverOverlays: SaverOverlays?
    private(set) var failure: String?
    private(set) var waiting = false
    var changed: (() -> Void)?
    var suspend: (() -> Void)?
    // Only the open Live page listens. Do not take a second simulation
    // sample, reload the archive or publish the whole state to a view.
    var liveJournal: (([Bulletin], Int) -> Void)?
    var performanceChanged: ((AIPerformance?) -> Void)?
    var performance: AIPerformance? {
        guard let tea else { return nil }
        return localInvitations ? tea.performance : AIPerformance(enabled: false)
    }
    var reading: AIReading? { projection ? reader?.reading : performance?.reading }
    var state: VillageState { agent.state }
    var archive: VillageStore.Archive? { store?.archive }
    var reserved: Bool { publisher?.busy == true || failure != nil }
    var playing: Bool { !reserved && !waiting && agent.clock.living }

    init(source: @escaping () throws -> Source?) {
        self.source = source
    }

    /// A standalone engine may run a demo. A loginwindow launch needs a
    /// companion to confirm the start before any motion or sound.
    convenience init() {
        self.init {
            guard SaverHost.remote else { return nil }
            if NSRunningApplication.runningApplications(withBundleIdentifier: Self.appID).isEmpty {
                // A vanished companion must not turn an unconfirmed
                // loginwindow request into an unsaved, audible demo.
                guard SaverHost.engine != nil else { throw SceneFile.Failure.unsafe }
                return nil
            }
            guard let url = SceneFile.support else { throw SceneFile.Failure.unsafe }
            return (SceneFile(support: url), Self.channel)
        }
    }

    // A saver lease already has its immutable copy of the calendar.
    // The menu is available again once the lease returns to the owner.
    @discardableResult
    func setPace(_ pace: VillagePace) -> Bool {
        guard store != nil, !reserved, !projection else { return false }
        agent.setPace(pace)
        return true
    }

    func activate() {
        guard store == nil else { return }
        do {
            guard let support = SceneFile.support else { throw VillageLedger.Failure.invalid }
            let streets = District(StreetPanel.layout(StreetPanel.screens.map(\.frame)))
            try activate(support: support, channel: Self.channel, streets: streets) { [weak self] district in
                self?.eligible(district) == true
            }
        } catch { fail("Village paused • Can’t open the save") }
    }

    /// The menu supplies the real storage, channel and host checks. An
    /// isolated owner can exercise the same writer without a system saver.
    func activate(support: URL, channel: String, streets: District, decisionWorker: TeaWorker? = nil,
                  eligible: @escaping (District) -> Bool) throws {
        guard store == nil else { return }
        let store = try VillageStore(support: support)
        let saved = try store.restore(streets: streets)
        self.store = store
        let resources = StrategicPlanning(language: LanguageModel.installed(languageMode).map(LanguageEngine.init))
        tea = decisionWorker ?? TeaWorker(planning: true, meter: IntentionMeter(), resources: resources, permitted: { [weak self] in
            guard let self else { return false }
            // Only a confirmed full saver lease qualifies for the shorter
            // idle threshold. Ordinary motion while working keeps its wait.
            return TeaWorker.Conditions.current.admits(activeSaver: self.publisher?.busy == true)
        })
        lastSave = saved.elapsed
        agent = VillageAgent(saved, streets: streets)
        publisher = ScenePublisher(file: SceneFile(support: support), channel: channel,
            eligible: eligible,
            take: { [weak self] ticket, streets, now in
                guard let self else { return nil }
                // The outgoing desktop and the new projection meet at
                // the issue tick, before any window teardown work.
                self.sample(now, pausing: true)
                self.suspend?()
                return SceneEnvelope(ticket: ticket, issued: now, streets: streets,
                                     state: self.state, overlays: self.saverOverlays)
            }, advance: { [weak self] scene, now, stop in
                guard let self else { return }
                if !self.agent.clock.living { self.agent.start(scene.issued, streets: scene.streets) }
                self.sample(now, pausing: stop)
            })
        publisher?.reading = { [weak self] in
            guard let self, self.saverOverlays?.meter != false else { return nil }
            guard self.localInvitations, self.agent.clock.living else { return self.performance?.reading }
            return self.tea?.saverReading(self.state)
        }
        publisher?.reflection = { [weak self] in self?.state.reflections.last }
        publisher?.invitation = { [weak self] in
            guard let self else { return nil }
            if let signal = self.agent.languageSignal { return signal }
            let date = self.state.date, society = self.state.neighbourhood.society
            if date.hour == 0, let signal = self.state.outlook.signal { return signal }
            if let place = self.state.places.pending { return place.signal }
            if let goal = self.state.post.pending { return goal.signal }
            if let social = self.state.stories.pending { return social.signal }
            if date.hour == HelpRequest.hour, let plan = society.help, plan.day == date.day {
                return plan.signal
            }
            guard date.hour == 18, let tea = society.invitation, tea.day == date.day else { return nil }
            return tea.signal
        }
    }

    func fullSaverChanged(_ active: Bool) {
        let now = ProcessInfo.processInfo.systemUptime
        if active {
            activity.start(at: now)
        } else {
            activity.end()
            publisher?.revoke(at: now)
        }
    }

    private func eligible(_ streets: District) -> Bool {
        guard failure == nil, PowerPolicy.permitsMotion else { return false }
        let layout = Set(StreetPanel.layout(StreetPanel.screens.map(\.frame)))
        guard streets.visible.allSatisfy({ layout.contains($0.panel) }) else { return false }
        let now = ProcessInfo.processInfo.systemUptime
        let idle = InputAge.seconds
        guard idle > 0.1 else { return false }
        return SaverHost.engine != nil || activity.permits(at: now, idle: idle)
    }

    func present(_ streets: District, now: Double) {
        guard !reserved else { return }
        if reader == nil {
            do {
                guard let endpoint = try source() else {
                    sample(now)
                    agent.start(now, streets: streets)
                    return
                }
                reader = SceneReader(file: endpoint.file, channel: endpoint.channel) { [weak self] scene in
                    self?.receive(scene)
                }
                reader?.reflection = { [weak self] record in self?.agent.projectReflection(record) }
                reader?.invitation = { [weak self] token in self?.agent.project(token) }
            } catch {
                // The host must end its callbacks even when discovery fails
                // before a reader exists. Leave the next launch free to retry.
                projection = true
                suspend?()
                return
            }
        }
        // An added view replaces a live projection between alarms.
        // Freeze its neighbours at the handoff tick, before waiting for
        // permission. Only the companion can commit that elapsed time.
        if projection && playing { sample(now, pausing: true) }
        waiting = true
        projection = true
        reader?.request(streets)
    }

    private func receive(_ scene: SceneEnvelope?) {
        waiting = false
        guard let scene else { suspend?(); return }
        saverOverlays = scene.overlays
        agent = VillageAgent(scene.state, streets: scene.streets)
        agent.start(scene.issued, streets: scene.streets)
        changed?()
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
        let revision = state.neighbourhood.revision
        let commitment = state.social.events.last
        let lesson = state.social.learning.history.last
        let proposal = performanceChanged == nil ? nil : state.collective.events.last
        let councilEvent = performanceChanged == nil ? nil : state.council.events.last?.tick
        let belief = performanceChanged == nil ? nil : state.council.outlook?.changes.last?.tick
        let research = performanceChanged == nil ? nil : state.council.research?.events.last
        let inquiry = performanceChanged == nil ? nil : state.council.inquiries?.events.last
        let stamp = liveJournal == nil ? nil : state.bulletins.last?.tick
        let day = state.lineage.day
        let events = agent.update(now, pausing: pausing)
        if let liveJournal, stamp != state.bulletins.last?.tick || day != state.lineage.day {
            liveJournal(state.bulletins, state.lineage.day)
        }
        if pausing { tea?.stop() }
        let chosen = localInvitations && !pausing && state.elapsed > lastSave && tea?.sample(&agent, now: now) == true
        if let performanceChanged, let performance {
            let current = performance.reading.language
            if chosen || commitment != state.social.events.last || lesson != state.social.learning.history.last ||
                proposal != state.collective.events.last || councilEvent != state.council.events.last?.tick ||
                research != state.council.research?.events.last || inquiry != state.council.inquiries?.events.last ||
                belief != state.council.outlook?.changes.last?.tick || lastLanguage != current || lastCognition != performance.reading.cognition {
                lastCognition = performance.reading.cognition
                lastLanguage = current
                performanceChanged(performance)
            }
        }
        guard let store, state.elapsed > lastSave,
              chosen || pausing || !events.isEmpty || revision != state.neighbourhood.revision || state.elapsed - lastSave >= 600 else { return }
        lastSave = state.elapsed
        store.save(state, events) { [weak self] in self?.fail("Village paused • Can’t save progress") }
    }

    func rest(_ now: Double) {
        if !reserved { sample(now, pausing: true) }
        reader?.finish()
        reader = nil
        waiting = false
        if projection {
            saverOverlays = nil
            agent = VillageAgent(VillageState(seed: state.seed, streets: []), streets: [])
            projection = false
        }
    }

    private func fail(_ message: String) {
        tea?.stop()
        failure = message
        publisher?.revoke()
        suspend?()
    }

    func close() {
        activity.end()
        tea?.stop()
        tea = nil
        let instant = ProcessInfo.processInfo.systemUptime
        publisher?.close()
        publisher = nil
        rest(instant)
        store?.flush()
        store = nil
    }
}
