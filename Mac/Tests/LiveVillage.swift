import AppKit
import AVFoundation

extension LivePlayback {
    /// Per-process sample, excluding WindowServer, hardware decoder services
    /// and the rest of the system. The sampler itself wakes four times a second.
    static func sampleRSS() -> Double {
        var report = mach_task_basic_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout.size(ofValue: report) / 4)
        let capacity = Int(count)
        let result = withUnsafeMutablePointer(to: &report) {
            $0.withMemoryRebound(to: integer_t.self, capacity: capacity) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        precondition(result == KERN_SUCCESS)
        return Double(report.resident_size) / 1048576
    }

    static func traceVillage() async throws {
        let screens = StreetPanel.screens
        let session = VillageSession.shared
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
        let start = CACurrentMediaTime()
        var peak = sampleRSS()
        print(String(format: "Initial RSS %.1f MiB", peak))
        views.forEach { $0.play(sound: false) }
        var travellers = Set<StreetPanel>(), visits = Set<StreetPanel>()
        var cat = Set<CGRect>(), forge = Set<CGRect>()
        var stepSamples = 0
        var cpu: clock_t = 0
        var ready = 0.0
        var observed = [StreetPanel: CGFloat]()
        for i in 0..<268 {
            try await Task.sleep(for: .milliseconds(250))
            guard PowerPolicy.permitsMotion else { throw Failure("Power policy changed") }
            peak = max(peak, sampleRSS())
            guard peak < 2400 else { throw Failure("Exceeded test RSS guard") }
            if i == 16 { ready = CACurrentMediaTime(); cpu = clock() }
            if i < 16 { continue }
            guard Set(session.visible) == Set(views.map(\.panel)), session.runtime.playing else {
                throw Failure("Lost an active presentation")
            }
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
        print("Walk samples", stepSamples, travellers, "smith visits", visits, "forge cells", forge.count, "cat cells", cat.count)
        guard stepSamples > 30, cat.count >= 10, forge.count >= 10, session.runtime.state.goods.forge >= 4,
              screens.count == 1 || !visits.isEmpty else { throw Failure("Missing activity") }
        session.settle(holding: views)
        for view in views { try checkRest(view.video) }
        let frozen = session.runtime.state
        try await Task.sleep(for: .seconds(1))
        let quiet = clock()
        try await Task.sleep(for: .seconds(4))
        let cost = Double(clock()-quiet)/Double(CLOCKS_PER_SEC)
        guard session.resting && session.runtime.state == frozen && session.visible.isEmpty else {
            throw Failure("Paused clock advanced or retained a deadline")
        }
        print(String(format: "Resting RSS %.1f MiB, CPU seconds over four seconds %.4f", sampleRSS(), cost))
        views.forEach { $0.stop() }
        try await Task.sleep(for: .seconds(1))
        print(String(format: "Detached RSS %.1f MiB", sampleRSS()))
    }
}
