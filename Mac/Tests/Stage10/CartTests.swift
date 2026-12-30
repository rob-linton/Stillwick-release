import AppKit

/// Exercise the real scene and the shared page loader. Only the optional
/// review mode requests Metal or writes stills to the selected folder.
@MainActor @main
enum CartTests {
    static let hour = NeighbourShift.duration
    static let panels = StreetPanel.allCases
    static let all = District(panels)

    static func main() throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        crossing()
        for panel in panels {
            let streets = District([panel])
            var state = VillageState(seed: 71, streets: streets)
            for (hour, offset) in [(6,639), (10,950), (11,237), (12,820), (13,1140)] {
                let tick = (hour-6)*Self.hour + offset
                state.advance(tick - state.elapsed, streets: streets)
                precondition(state.neighbourhood.cartRun?.street.panel == panel)
                autoreleasepool {
                    let images = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
                    if args.count > 2 {
                        let file = URL(fileURLWithPath: args[2]).appendingPathComponent("\(panel.rawValue)-\(hour).jpg")
                        render(state, images: images, panel: panel, file: file)
                    }
                    check(state, images: images, panel: panel)
                }
            }
        }
        print("Three cart routes passed, including impact, cargo, kneeling poses, pause, resume and release")
    }

    static func crossing() {
        // Every crossing is assigned to one and only one panel. Each
        // itinerary through all three paintings follows the physical order.
        for visit in Visit.allCases {
            let run = CartRun(action: .haul, load: .flour, street: visit, start: 0, quantity: 2)
            let roads = panels.compactMap { CartRoad(run, district: all, panel: $0) }
            var seen = [StreetPanel]()
            for time in 0..<hour {
                let active = roads.filter { $0.range.contains(time) }
                precondition(active.count == 1)
                let road = active[0]
                if road.panel != seen.last { seen.append(road.panel) }
                let frame = CartMotion(road, at: time)
                let previous = CartMotion(road, at: max(time-1, road.range.lowerBound))
                precondition(frame.foot.x <= previous.foot.x && frame.spin >= previous.spin)
                precondition(frame.spin-previous.spin < 0.35)
                if time < 830 { precondition(frame.loadOpacity == 1) }
                if time > 940 { precondition(frame.loadOpacity == 0) }
            }
            if visit == .market { precondition(seen == [.east, .market, .west]) }
            let lane = roads.first { $0.leg == .counter }!
            let repair = CartMender(lane)
            for strike in CartMotion.strikes {
                let cue = repair.cue(at: strike)
                let pose = repair.frame(cue, at: strike, cells: 24)
                precondition(cue.clip == "drive" && pose.index == 12)
                precondition(abs(pose.foot.x - lane.stop.x - 132*lane.stop.height/200) < 0.001)
            }
        }
    }

    static func check(_ state: VillageState, images: CastArt, panel: StreetPanel) {
        let library = images.motion!
        let stage = CartStage(panel: panel)
        let run = state.neighbourhood.cartRun!
        let time = state.elapsed - run.start
        let road = CartRoad(run, district: state.neighbourhood.district, panel: panel)!
        let pose = CartMotion(road, at: time)
        precondition(library.prepared && library.cart(.wagon) != nil)
        precondition((library.cart(.mender) != nil) == (run.action == .fit))
        precondition(CartPage.pages(state, visible: []).isEmpty)
        let pages = CartPage.pages(state, visible: [panel])
        precondition(pages == (run.action == .fit ? [.wagon, .mender] : [.wagon]))
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        precondition(stage.update(state, moving: true, images: images) > 0 && !stage.stage.isHidden)
        let body = stage.stage.sublayers![0]
        precondition(abs(body.position.x - pose.foot.x) < 0.001)
        let artisan = stage.layers.first { $0.name == "Stillwick.Mender" }!
        if run.action == .fit {
            precondition(!artisan.isHidden && artisan.sublayers![0].animation(forKey: "contentsRect") != nil)
            precondition(pose.flare == 1 && pose.pinOpacity == 1)
        } else { precondition(artisan.isHidden) }
        if run.action == .forge || run.action == .breakdown { precondition(pose.broken == 1) }
        if run.action == .haul || run.action == .resume {
            let rolling = body.sublayers!.first { $0.name == "Stillwick.Cart.spoke" }!
            precondition(rolling.animation(forKey: "transform.rotation.z") != nil)
            let hub = rolling.sublayers![0]
            precondition(hub.position == CGPoint(x: rolling.bounds.midX, y: rolling.bounds.midY))
        }
        _ = stage.update(state, moving: false, images: images)
        for layer in stage.layers { checkQuiet(layer) }
        if run.action == .fit {
            let held = artisan.sublayers![0].contents as! CGImage
            precondition(held.width == 222 && held.height == 324)
        }
        precondition(stage.update(state, moving: true, images: images) > 0)
        precondition(abs(body.position.x - pose.foot.x) < 0.001)
        library.suspend()
        precondition(library.idle)
        _ = stage.update(state, moving: false, images: images)
        for layer in stage.layers { checkQuiet(layer) }
        var night = state
        night.advance(16*hour-state.elapsed, streets: state.neighbourhood.district)
        precondition(CartPage.pages(night, visible: Set(panels)).isEmpty)
        _ = stage.update(night, moving: false, images: images)
        precondition(stage.layers.allSatisfy(\.isHidden) && stage.stage.sublayers?.isEmpty != false)
    }

    static func checkQuiet(_ layer: CALayer) {
        precondition((layer.animationKeys() ?? []).isEmpty)
        for child in layer.sublayers ?? [] { checkQuiet(child) }
    }

    static func render(_ state: VillageState, images: CastArt, panel: StreetPanel, file: URL) {
        let url = images.bundle.url(forResource: panel.poster, withExtension: "jpg")!
        let poster = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL, nil)!, 0, nil)!
        let width = 1050, height = 560
        let camera = ReviewTarget(panel: panel, width: width, height: height)
        let scale = CGFloat(poster.width) / StreetJourney.size(for: panel).width
        let run = state.neighbourhood.cartRun!
        let road = CartRoad(run, district: state.neighbourhood.district, panel: panel)!
        let mark = road.ground(at: state.elapsed - run.start)
        let x = Int(mark.x*scale), y = Int((mark.y-0.55*mark.height)*scale)
        camera.crop(left: min(poster.width-width,max(0,x-width/2)),
                    top: min(poster.height-height,max(0,y-height/2)), in: poster)
        let stage = VillageStage(panel: panel, images: images)
        let pixels = camera.draw(tick: state.elapsed, background: camera.still!, stage: stage, state: state)
        camera.save(pixels, at: file)
    }
}
