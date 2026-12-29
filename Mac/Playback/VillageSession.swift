import AppKit

/// There is one alarm for all participating screens. Its longest interval
/// is a second. Shorter intervals are exact activity or receipt boundaries.
@MainActor
final class VillageSession {
    static let shared = VillageSession(runtime: VillageRuntime())
    let runtime: VillageRuntime
    private let views = NSHashTable<SkygardenView>.weakObjects()
    private var images: CastArt?
    private var decoding: Task<CastArt?, Never>?
    private var alarm: Timer?
    private let batch = PanelBatch()
    private var district: District?
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    var visible: [StreetPanel] { views.allObjects.map(\.panel) }
    var resting: Bool {
        alarm == nil && !runtime.playing && !runtime.waiting && !batch.pending &&
            views.allObjects.isEmpty && images == nil && decoding == nil
    }

    init(runtime: VillageRuntime) {
        self.runtime = runtime
        runtime.changed = { [weak self] in self?.render() }
        runtime.suspend = { [weak self] in
            guard let self else { return }
            let clients = self.views.allObjects
            let lostProjection = self.runtime.projection
            self.settle(removing: clients)
            // End host callbacks and their expiry timers after all queues
            // have stopped. A desktop handing off is still available later.
            if lostProjection {
                for view in clients { view.playbackFailed?() }
            }
        }
    }

    func join(_ view: SkygardenView) {
        guard !views.contains(view), !runtime.reserved else { return }
        views.add(view)
        reconcile()
    }

    /// One policy decision has one stop instant. Silence every departing
    /// player before copying cells, and never charge that work to the clock.
    func settle(holding: [SkygardenView] = [], removing: [SkygardenView] = []) {
        let departing = holding + removing
        guard !departing.isEmpty else { return }
        let instant = now
        var changed = false
        for view in departing {
            if views.contains(view) {
                views.remove(view)
                changed = true
            }
            view.hold()
        }
        let last = views.allObjects.isEmpty
        if changed && runtime.playing { runtime.sample(instant, pausing: last) }
        let snapshot = runtime.state
        if changed {
            if last { endPresentation(at: instant) }
            else {
                let remaining = District(visible)
                if remaining != district, district != nil {
                    runtime.withdraw(to: remaining, now: instant)
                    district = runtime.waiting ? nil : remaining
                    if runtime.waiting { holdClients() }
                }
                reconcile()
            }
        }
        for view in removing { view.detach() }
        for view in holding { view.freezeDesktop(snapshot) }
    }

    private func endPresentation(at instant: TimeInterval? = nil) {
        batch.cancel()
        alarm?.invalidate()
        alarm = nil
        district = nil
        runtime.rest(instant ?? now)
        decoding?.cancel()
        images?.motion?.suspend()
        images = nil
    }

    // Join simultaneous windows in one transaction. A connected display is
    // never considered a destination until a live view actually claims it.
    private func reconcile() {
        batch.collect { [weak self] in
            guard let self else { return }
            let panels = self.visible
            guard !panels.isEmpty else { self.endPresentation(); return }
            let streets = District(panels)
            if streets != self.district {
                self.district = streets
                self.runtime.present(streets, now: self.now)
            }
            if self.runtime.waiting { self.holdClients() }
            self.render()
        }
    }

    private func holdClients() {
        let clients = views.allObjects
        for view in clients { view.hold() }
        decoding?.cancel()
        images?.motion?.suspend()
        for view in clients { view.resident.pause(runtime.state) }
    }

    private func render() {
        alarm?.invalidate()
        alarm = nil
        let clients = views.allObjects
        guard !clients.isEmpty else { endPresentation(); return }
        guard runtime.playing, !batch.pending else { return }
        runtime.sample(now)
        let state = runtime.state
        images?.motion?.update(state, panels: Set(visible)) { [weak self] in self?.render() }
        var ticks = VillageClock.rate
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for view in clients {
            guard view.showMovie(at: state.elapsed) else {
                // Withdrawal can revoke the shared scene synchronously.
                // Remaining panels must wait for reconciliation.
                view.failPlayback()
                break
            }
            if let images {
                let delay = view.resident.show(state, panel: view.panel, images: images, above: view.video)
                ticks = min(ticks, delay)
            }
        }
        CATransaction.commit()
        guard let first = views.allObjects.first, !batch.pending else { return }
        if decoding == nil && (images == nil || images?.motion?.needsOriginals == true) {
            load(first.assets)
        }
        let timer = Timer(timeInterval: Double(max(1,ticks)) / 60, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.render() }
        }
        timer.tolerance = 0.004
        alarm = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    /// Let a cancelled decode drain before any replacement. A late load
    /// cannot reattach a dismissed view or start a player.
    private func load(_ assets: Bundle) {
        // A missing movement falls back once for this presentation.
        // Keep the clock and both movies alive during the replacement.
        let state = images == nil ? runtime.state : nil
        let panels = Set(visible)
        let work = Task.detached(priority: .utility) {
            CastArt.prepared(bundle: assets, state: state, panels: panels)
        }
        decoding = work
        Task {
            let result = await work.value
            decoding = nil
            guard runtime.playing, !views.allObjects.isEmpty else { return }
            // If a new generation joined while the old decode was draining,
            // it may start its own load only once this one has finished.
            if work.isCancelled { render(); return }
            guard let result else {
                for view in views.allObjects { view.failPlayback() }
                return
            }
            images = result
            render()
        }
    }
}
