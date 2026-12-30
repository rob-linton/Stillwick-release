import AppKit

@main
@MainActor
struct SceneTests {
    static func main() async {
        guard let bundle = Bundle(path: CommandLine.arguments[1]) else { fatalError("Missing bundle") }
        await Task.detached {
            withUnsafeCurrentTask { $0?.cancel() }
            precondition(Task.isCancelled && DeliveryArt.load(from: bundle) == nil && CastArt(bundle: bundle) == nil)
        }.value
        independentCell()
        guard let images = autoreleasepool(invoking: { CastArt(bundle: bundle) })
        else { fatalError("Incomplete village art") }
        AtlasTests.compare(images)
        let panels = StreetPanel.allCases
        let stages = panels.map { VillageStage(panel: $0, images: images) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let parents = panels.map { _ in CALayer() }
        for (i,panel) in panels.enumerated() {
            let movie = CALayer()
            parents[i].addSublayer(movie)
            let screen = CGRect(x: 0, y: 0, width: 3440, height: 1440)
            movie.frame = StreetViewport.rect(panel, in: screen)
            stages[i].place(above: movie)
            precondition(stages[i].layers.allSatisfy { $0.frame.contains(screen) && abs($0.frame.minY) < 1 })
        }
        func root(_ name: String, _ i: Int) -> CALayer {
            stages[i].layers.first { $0.name == "Stillwick." + name }!
        }
        let market = panels.firstIndex(of: .market)!
        let apprentice = root("MarketWalk", market)
        let tray = apprentice.sublayers!.first { $0.name == "Stillwick.Loaves" }!
        let cat = root("Calico", market).sublayers!.first!
        let smith = root("Smith", market).sublayers!.first!
        let streets = District(panels)
        var state = VillageState(seed: 71, streets: streets)
        autoreleasepool { earlyPause(images, state: state) }
        var walkers = Set<StreetPanel>(), visitors = Set<StreetPanel>()
        var pickups = 0, visits = 0
        while state.round < 3 {
            // This accelerated test does not return to AppKit's run loop
            // between actions. Drain each burst of temporary keyframes.
            let step = autoreleasepool { stages.map { $0.update(state, moving: true) }.min()! }
            precondition(step > 0 && (tray.opacity == 1) == (state.goods.stool == 4))
            if state.phase == state.schedule.take { pickups += 1 }
            let work = Workshop.action(state)
            if work.clip == "vacant" { precondition(smith.animationKeys()?.isEmpty ?? true) }
            if state.phase == 0 {
                precondition(cat.animation(forKey: "gesture") != nil || state.round > 0)
                precondition(apprentice.mask?.animation(forKey: "crossing") != nil)
            }
            var seen = 0
            for (i,panel) in panels.enumerated() {
                let layer = root(i == market ? "MarketWalk" : "StreetWalk", i)
                let sprite = layer.sublayers!.first { $0.name == "Stillwick.Apprentice" }!
                if !sprite.isHidden {
                    seen += 1
                    walkers.insert(panel)
                    precondition(sprite.animation(forKey: "walk")?.repeatCount == 0)
                }
                if i != market {
                    let visitor = root("SmithVisit", i)
                    if !visitor.isHidden {
                        visits += 1
                        visitors.insert(panel)
                        precondition(work.clip == "vacant" && visitor.mask?.contents != nil)
                        precondition(visitor.sublayers!.first?.animation(forKey: "visit") != nil)
                    }
                }
            }
            precondition(seen <= 1)
            state.advance(step, streets: streets)
        }
        precondition(walkers == Set(panels) && visitors == [.west,.east] && pickups == 3 && visits > 0)
        for stage in stages {
            _ = stage.update(state, moving: false)
            for layer in RestingScene(stage).layers {
                precondition(layer.mask?.animationKeys()?.isEmpty ?? true)
                for child in layer.sublayers ?? [] {
                    precondition(child.animationKeys()?.isEmpty ?? true)
                    if layer.isHidden || child.isHidden { precondition(child.contents == nil) }
                    else { precondition(child.contentsRect.width == 1) }
                }
            }
        }
        print("Three rounds of layer timing, single traveller, handoff, market crop and resting cells passed")
    }

    /// Pausing an outer street before the smith's first visit should
    /// leave its hidden drawing empty.
    private static func earlyPause(_ images: CastArt, state: VillageState) {
        var retained = 0
        var props = 0
        var scenery = 0
        func inspectProp(_ layer: CALayer, scaled: Bool = false) {
            precondition(layer.animationKeys()?.isEmpty ?? true)
            if let contents = layer.contents {
                let image = contents as! CGImage
                precondition(layer.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1))
                if scaled {
                    scenery += image.bytesPerRow * image.height
                } else {
                    precondition(image.width == Int(layer.bounds.width * 2))
                    precondition(image.height == Int(layer.bounds.height * 2))
                    props += image.bytesPerRow * image.height
                }
            }
            if let mask = layer.mask { inspectProp(mask, scaled: scaled) }
            for child in layer.sublayers ?? [] { inspectProp(child, scaled: scaled) }
        }
        for panel in StreetPanel.allCases {
            let stage = VillageStage(panel: panel, images: images)
            _ = stage.update(state, moving: true)
            _ = stage.update(state, moving: false)
            if panel != .market {
                let visitor = stage.layers.first { $0.name == "Stillwick.SmithVisit" }!
                let drawing = visitor.sublayers!.first!
                precondition(visitor.isHidden && drawing.contentsRect.width == 1)
            }
            for layer in RestingScene(stage).layers where layer.name != "Stillwick.Day" {
                // The shutters and chassis are containers with several
                // independently positioned stamps. Inspect every level.
                if layer.name == "Stillwick.Shops" || layer.name == "Stillwick.Cart" {
                    inspectProp(layer)
                    continue
                }
                // A room or passenger rig groups full images under empty
                // positioning layers. Measure the actual leaves and masks.
                if ["Stillwick.Places", "Stillwick.Glimmers", "Stillwick.Homes", "Stillwick.AirMail", "Stillwick.Passenger", "Stillwick.Festival"].contains(layer.name ?? "") {
                    inspectProp(layer, scaled: true)
                    continue
                }
                for child in layer.sublayers ?? [] {
                    if layer.isHidden || child.isHidden {
                        precondition(child.contents == nil, "Hidden sprite still holds an atlas")
                    } else {
                        let image = child.contents as! CGImage
                        precondition(child.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1))
                        retained += image.bytesPerRow * image.height
                    }
                }
            }
        }
        precondition((1...4 * 1024 * 1024).contains(retained), "Oversized resting sprite storage")
        precondition((1...6 * 1024 * 1024).contains(props), "Oversized resting prop storage")
        precondition((1...4 * 1024 * 1024).contains(scenery), "Oversized resting scene storage")
        print("Early pause keeps", retained, "sprite bytes,", props, "prop bytes and", scenery, "scenery bytes across three panels")
    }

    /// Dimensions alone cannot distinguish a crop that keeps its source
    /// alive. Release a disposable source while keeping its copied cell.
    private static func independentCell() {
        weak var original: CGImage?
        let held: CGImage = autoreleasepool {
            let c = CGContext(data: nil, width: 32, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
            c.setFillColor(gray: 1, alpha: 1)
            c.fill(CGRect(x: 0, y: 32, width: 32, height: 32))
            let image = c.makeImage()!
            original = image
            precondition(RestingScene.copyCell(image, rect: .zero) == nil)
            let outside = CGRect(x: 0.5, y: 0.5, width: 1, height: 0.5)
            precondition(RestingScene.copyCell(image, rect: outside) == nil)
            let top = CGRect(x: 0, y: 0.5, width: 1, height: 0.5)
            return RestingScene.copyCell(image, rect: top)!
        }
        precondition(original == nil && held.width == 32 && held.height == 32)
        let pixels = held.dataProvider!.data!
        precondition(CFDataGetBytePtr(pixels)![0] > 250, "Copied the wrong row of the book")
    }
}
