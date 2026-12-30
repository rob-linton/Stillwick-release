import AppKit
import AVFoundation

extension LivePlayback {
    static func withPanels(_ check: ([SkygardenView]) async throws -> Void) async throws {
        let screens = StreetPanel.screens
        let windows = screens.map { screen in
            NSWindow(contentRect: CGRect(origin: .zero, size: screen.frame.size),
                     styleMask: .borderless, backing: .buffered, defer: false, screen: screen)
        }
        let views = zip(windows,screens).map { window, screen in
            let view = SkygardenView(frame: CGRect(origin: .zero, size: screen.frame.size))
            view.show(StreetPanel.panel(for: screen))
            window.contentView = view
            view.layoutSubtreeIfNeeded()
            print("Offscreen", view.panel.rawValue, view.bounds.size)
            return view
        }
        defer {
            for view in views { view.stop() }
            for window in windows { window.contentView = nil }
        }
        try await check(views)
    }

    static func traceVillage(_ views: [SkygardenView], restSeconds: Int) async throws {
        let session = VillageSession.shared
        let start = CACurrentMediaTime()
        let baseline = LiveResources()
        var peak = baseline.rss
        var footprints = [Double]()
        print("Initial", baseline)
        views.forEach { $0.play(sound: false) }
        var travellers = Set<StreetPanel>(), visits = Set<StreetPanel>()
        var cat = Set<CGRect>(), forge = Set<CGRect>()
        var stepSamples = 0
        var cpu: clock_t = 0
        var ready = 0.0
        var neighbourhood = LiveNeighbourTrace()
        var observed = [StreetPanel: CGFloat]()
        for i in 0..<268 {
            try await Task.sleep(for: .milliseconds(250))
            guard PowerPolicy.permitsMotion else { throw Failure("Power policy changed") }
            let usage = LiveResources()
            peak = max(peak, usage.rss)
            guard peak < 2400 else { throw Failure("Exceeded test RSS guard") }
            if i == 16 { ready = CACurrentMediaTime(); cpu = clock() }
            if i < 16 { continue }
            footprints.append(usage.footprint)
            guard Set(session.visible) == Set(views.map(\.panel)), session.runtime.playing else {
                throw Failure("Lost an active presentation")
            }
            try neighbourhood.observe(views, session.runtime.state)
            var count = 0
            for view in views {
                guard let video = view.video.player, video.isMuted, video.rate > 0 else {
                    throw Failure("An offscreen player stopped or became audible")
                }
                for stage in view.layer?.sublayers ?? [] where !stage.isHidden {
                    let drawing = stage.sublayers?.first?.presentation()
                    switch stage.name {
                    case "Stillwick.SmithVisit":
                        if let drawing, drawing.position.x > 650 { visits.insert(view.panel) }
                    case "Stillwick.Calico":
                        if let drawing { cat.insert(drawing.contentsRect) }
                    case "Stillwick.Smith":
                        if let drawing { forge.insert(drawing.contentsRect) }
                    case "Stillwick.MarketWalk","Stillwick.StreetWalk":
                        if let sprite = stage.sublayers?.first(where: { $0.name == "Stillwick.Apprentice" }),
                           !sprite.isHidden, let x = sprite.presentation()?.position.x {
                            count += 1
                            if let old = observed[view.panel], abs(x-old) > 3 {
                                travellers.insert(view.panel)
                                stepSamples += 1
                            }
                            observed[view.panel] = x
                        }
                    default: break
                    }
                }
            }
            guard count <= 1 else { throw Failure("Duplicate apprentice") }
        }
        let elapsed = CACurrentMediaTime() - start
        let busy = 100 * Double(clock() - cpu) / Double(CLOCKS_PER_SEC) / (CACurrentMediaTime() - ready)
        print(String(format: "Active %.1fs, peak RSS %.1f MiB, process CPU after warmup %.2f%% of one core",
                     elapsed, peak, busy))
        footprints.sort()
        let mid = footprints.count / 2
        let median = (footprints[mid] + footprints[(footprints.count - 1) / 2]) / 2
        print(String(format: "After warmup median physical footprint %.1f MiB across %d samples",
                     median, footprints.count))
        print("Before pause", LiveResources())
        print("Walk samples", stepSamples, travellers, "smith visits", visits, "forge cells", forge.count, "cat cells", cat.count)
        guard stepSamples > 30, cat.count >= 10, forge.count >= 10, session.runtime.state.goods.forge >= 4,
              views.count == 1 || !visits.isEmpty else { throw Failure("Missing activity") }
        try neighbourhood.verify(views, session.runtime.state)
        try await traceRest(views, seconds: restSeconds)
        views.forEach { $0.stop() }
        try await Task.sleep(for: .seconds(1))
        print("Detached", LiveResources())
    }
}
