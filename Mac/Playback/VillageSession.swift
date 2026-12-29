import AppKit

/// There is one alarm for all participating screens. Its longest interval
/// is a second. Shorter intervals are exact activity or receipt boundaries.
@MainActor
final class VillageSession {
    static let shared = VillageSession()
    let runtime = VillageRuntime()
    private let views = NSHashTable<SkygardenView>.weakObjects()
    private var images: CastArt?
    private var loading = false
    private var alarm: Timer?
    private var updatePending = false
    private var district: District?
    private var now: Double { ProcessInfo.processInfo.systemUptime }
    var visible: [StreetPanel] { views.allObjects.map(\.panel) }
    var resting: Bool { alarm == nil && !runtime.playing && images == nil && !loading }

    private init() {
        runtime.changed = { [weak self] in self?.render() }
        runtime.suspend = { [weak self] in
            for view in self?.views.allObjects ?? [] { view.pause() }
        }
    }

    func join(_ view: SkygardenView) {
        guard !views.contains(view), !runtime.reserved else { return }
        views.add(view)
        reconcile()
    }

    func leave(_ view: SkygardenView, keepFrame: Bool) {
        guard views.contains(view) else { return }
        views.remove(view)
        if runtime.playing { runtime.sample(now) }
        view.resident.pause(runtime.state, keepFrame: keepFrame)
        if views.allObjects.isEmpty {
            alarm?.invalidate()
            alarm = nil
            district = nil
            runtime.rest(now)
            images = nil
        } else { reconcile() }
    }

    // Join simultaneous windows in one transaction. A connected display is
    // never considered a destination until a live view actually claims it.
    private func reconcile() {
        guard !updatePending else { return }
        updatePending = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.updatePending = false
            let panels = self.visible
            guard !panels.isEmpty else { return }
            let streets = District(panels)
            if streets != self.district {
                self.district = streets
                self.runtime.present(streets, now: self.now)
            }
            if self.runtime.waiting {
                for view in self.views.allObjects {
                    view.hold()
                    view.resident.pause(self.runtime.state, keepFrame: true)
                }
            }
            self.render()
        }
    }

    private func render() {
        alarm?.invalidate()
        alarm = nil
        let clients = views.allObjects
        guard let first = clients.first else { runtime.rest(now); images = nil; return }
        guard runtime.playing else { return }
        runtime.sample(now)
        let state = runtime.state
        var ticks = VillageClock.rate
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for view in clients {
            view.showMovie(at: state.elapsed)
            if let images {
                let delay = view.resident.show(state, panel: view.panel, images: images, above: view.video)
                ticks = min(ticks, delay)
            }
        }
        CATransaction.commit()
        if images == nil && !loading { load(first.assets) }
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
        loading = true
        Task {
            let result = await Task.detached(priority: .utility) { CastArt(bundle: assets) }.value
            loading = false
            guard runtime.playing, !views.allObjects.isEmpty else { return }
            guard let result else {
                for view in views.allObjects { view.pause() }
                return
            }
            images = result
            render()
        }
    }
}
