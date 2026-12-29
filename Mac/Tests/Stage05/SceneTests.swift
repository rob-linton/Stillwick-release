import AppKit

@main
@MainActor
struct SceneTests {
    static func main() {
        guard let bundle = Bundle(path: CommandLine.arguments[1]), let images = CastArt(bundle: bundle)
        else { fatalError("Incomplete village art") }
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
        var walkers = Set<StreetPanel>(), visitors = Set<StreetPanel>()
        var pickups = 0, visits = 0
        while state.round < 3 {
            let step = stages.map { $0.update(state, moving: true) }.min()!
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
                    if !layer.isHidden && !child.isHidden { precondition(child.contentsRect.width == 1) }
                }
            }
        }
        print("Three rounds of layer timing, single traveller, handoff, market crop and resting cells passed")
    }
}
