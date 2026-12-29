import AppKit

@MainActor
enum CalicoPageTests {
    /// Expand each gesture to a tick trace, independently of the lookahead
    /// algorithm. The cat crosses lap boundaries on its own clock.
    private static func lookahead() {
        var state = VillageState(seed: 71, streets: .east)
        let laps = 4, horizon = 2 * VillageClock.rate
        var trace = [CalicoPage]()
        for lap in 0...laps {
            for gesture in Calico.actions(seed: state.seed, lap: lap) {
                let pages = CalicoPage.allCases.filter { $0.clips.contains(gesture.clip) }
                precondition(pages.count == 1 && pages[0] == CalicoPage.page(for: gesture))
                trace.append(contentsOf: repeatElement(pages[0], count: gesture.length))
            }
            precondition(trace.count == (lap + 1) * Calico.period)
        }
        var overlaps = Set<Set<CalicoPage>>()
        for tick in 0..<(laps * Calico.period) {
            let expected = Set(trace[tick...(tick + horizon)])
            let visible: Set<StreetPanel> = tick.isMultiple(of: 2) ? [.market] : [.market, .east, .west]
            let pages = CalicoPage.required(state, visible: visible)
            precondition(pages.first == trace[tick] && pages.count == expected.count && Set(pages) == expected,
                         "Wrong calico selection at tick \(tick)")
            precondition(pages.count <= 2)
            if pages.count == 2 { overlaps.insert(expected) }
            precondition(CalicoPage.required(state, visible: [.west, .east]).isEmpty)
            precondition(CalicoPage.required(state, visible: []).isEmpty)
            state.advance(1, streets: .east)
        }
        precondition(overlaps == [[.watch, .move], [.move, .sleep]])
        print(state.elapsed, "calico lookahead checks, both overlaps, no third page or demand off market")
    }

    /// Withdraw the market before its first drawings arrive. The return
    /// walk is mirrored and resumes partway through the second lap.
    static func check(_ bundle: Bundle) async throws {
        lookahead()
        var state = VillageState(seed: 71, streets: .east)
        let walk = Calico.actions(seed: state.seed, lap: 1).last { $0.clip == "walk" }!
        precondition(walk.facing == -1 && walk.distance < 0)
        state.advance(Calico.period + walk.start + 7, streets: .east)
        var resumed = state
        resumed.advance(17, streets: .east)
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [])!
        let library = images.motion!
        precondition(library.packsCalico && library.idle)
        let market = VillageStage(panel: .market, images: images)
        let layer = market.layers.first { $0.name == "Stillwick.Calico" }!.sublayers!.first!
        let book = images.cat
        var callbacks = 0
        func project(_ snapshot: VillageState, moving: Bool) {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            _ = market.update(snapshot, moving: moving)
            if !moving { _ = RestingScene(market) }
            CATransaction.commit()
        }
        func render(_ snapshot: VillageState) {
            library.update(snapshot, panels: [.market]) {
                callbacks += 1
                if !library.needsOriginals { render(resumed) }
            }
            project(snapshot, moving: true)
        }
        func held(_ snapshot: VillageState) {
            let sample = book.sample(walk, at: snapshot.elapsed % Calico.period)
            let cell = layer.contents as! CGImage
            let original = images.restingCell(book.image, rect: book.sheet.rect(sample.cell))!
            precondition(layer.animationKeys()?.isEmpty ?? true)
            precondition(abs(layer.position.x - sample.x) < 0.0001 && layer.affineTransform().a == sample.facing)
            precondition(layer.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1))
            precondition((cell.dataProvider!.data! as Data) == (original.dataProvider!.data! as Data))
        }
        render(state)
        held(state)
        library.suspend()
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.idle && callbacks == 0 && !library.needsOriginals)
        render(state)
        held(state)
        for _ in 0..<400 where layer.animation(forKey: "gesture") == nil && !library.needsOriginals {
            try await Task.sleep(for: .milliseconds(10))
        }
        precondition(callbacks > 0 && !library.needsOriginals)
        let page = library.calico(.move)!
        let pose = book.sample(walk, at: resumed.elapsed % Calico.period)
        precondition(layer.contents as AnyObject? === page.image && layer.contentsRect == page.rects[pose.cell])
        precondition(abs(layer.position.x - pose.x) < 0.0001 && layer.affineTransform().a == pose.facing)
        let frames = layer.animation(forKey: "gesture") as! CAKeyframeAnimation
        let travel = layer.animation(forKey: "travel") as! CABasicAnimation
        precondition(frames.beginTime == travel.beginTime && frames.timeOffset == 24.0 / 60)
        precondition(travel.timeOffset == frames.timeOffset && travel.duration == 2 && frames.duration == 2)
        precondition((travel.fromValue as! NSNumber).doubleValue == Double(walk.x))
        precondition((travel.toValue as! NSNumber).doubleValue == Double(walk.x + walk.distance))
        let cells = book.clips["walk"]!.cells
        let values = frames.values as! [NSValue]
        precondition(frames.calculationMode == .discrete && values.count == 48)
        for (i, value) in values.enumerated() {
            precondition(value.rectValue == page.rects[cells[i % cells.count]])
        }
        library.suspend()
        project(resumed, moving: false)
        held(resumed)
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.idle && !library.needsOriginals)
        print("Calico cancellation, held cells and mid-walk rejoin with matched paw and travel timing passed")
    }
}
