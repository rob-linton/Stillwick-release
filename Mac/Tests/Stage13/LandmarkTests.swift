import AppKit

/// Isolated fixtures exercise the single-display fallback even when
/// development happens on a Mac with three active screens.
@main @MainActor
enum LandmarkTests {
    static let period = NeighbourShift.duration

    static func records(_ street: Visit) -> [PlaceRecord] {
        PlaceKind.allCases.enumerated().map { i, kind in
            PlaceRecord(id:i,kind:kind,street:street,progress:3,age:4,lit:kind == .festival,
                        founder:PlacePerson(id:1,look:0),day:1,start:0)
        }
    }

    static func layers(_ roots: [CALayer]) -> [CALayer] {
        roots + roots.flatMap { layers($0.sublayers ?? []) }
    }

    static func main() throws {
        if CommandLine.arguments.count == 2 {
            if CommandLine.arguments[1] == "--wildlife" { try wildlife(); return }
            try review(URL(fileURLWithPath:CommandLine.arguments[1]))
            return
        }
        for site in records(.market) {
            for season in VillageSeason.allCases {
                var copy = site
                let images = (0...3).map { step -> Data in
                    copy.progress = step
                    let stamp = PlaceInk(copy,season:season).stamp()!
                    return stamp.dataProvider!.data! as Data
                }
                precondition(Set(images).count == 4, "missing build step for \(site.kind)")
                if site.kind == .clock || site.kind == .festival {
                    let art = PlaceInk(copy,season:season)
                    let still = art.still(hour:7,minute:38,lit:true)!
                    let later = art.still(hour:8,minute:43,lit:false)!
                    precondition(still.dataProvider!.data! as Data != later.dataProvider!.data! as Data)
                }
                copy.wear = 3
                let worn = PlaceInk(copy,season:season).stamp()!
                precondition(worn.dataProvider!.data! as Data != images[3], "wear for \(site.kind)")
            }
        }
        for street in Visit.allCases { projection(street) }
        appointments()
        print("Landmarks • 8 builds, wear, 4 seasons, 3 streets, 6 wildlife cameos, finite motion and held time")
    }

    private static func appointments() {
        let district = District(StreetPanel.allCases)
        var village = VillageState(seed:71,streets:district)
        village.setPace(.generations)
        let panels = StreetPanel.allCases.map { PlaceStage(panel:$0) }
        var jobs = Set<PlaceAction>()
        for _ in 0..<(24*180) {
            village.advance(period,streets:district)
            if let call = village.places.call { jobs.insert(call.action) }
            guard village.places.call != nil || village.places.sites.count == 8 else { continue }
            for panel in panels { panel.update(village,moving:false) }
            let fixtures = panels.flatMap { $0.layers[0].sublayers ?? [] }
            precondition(fixtures.count == village.places.sites.count)
            if jobs.isSuperset(of:[.prepare,.build,.finish,.visit]) && fixtures.count == 8 { return }
        }
        preconditionFailure("Expected a complete building cycle and a visit, saw \(jobs)")
    }

    private static func projection(_ street: Visit) {
        let stage = PlaceStage(panel:street.panel)
        let sites = records(street)
        var sightings = Set<String>()
        for season in VillageSeason.allCases {
            for i in 0..<24 {
                let date = VillageDate(ticks:i*period)
                if let visit = PlaceVisitor(here:sites,panel:street.panel,date:date,season:season,seed:0) {
                    sightings.insert(String(describing:visit).components(separatedBy:"(")[0])
                }
            }
        }
        precondition(sightings.count == 6)
        // At a quarter past six, check the hands against the same
        // presentation tick a newly attached street would receive.
        let tick = period / 4
        func show(_ now: Int, _ moving: Bool) {
            stage.update(sites,season:.spring,ticks:now,seed:0,moving:moving)
        }
        show(tick,true)
        let before = layers(stage.layers)
        let clock = before.first { $0.name == "Stillwick.Minute" }!
        let keys = before.flatMap { item in (item.animationKeys() ?? []).compactMap { item.animation(forKey:$0) } }
        precondition(!keys.isEmpty && keys.allSatisfy { $0.duration <= 30 && $0.repeatCount == 0 })
        let fixtures = stage.layers[0].sublayers!
        precondition(fixtures.count == 8)
        for item in fixtures {
            let stamp = item.sublayers!.first!
            let rect = stage.layers[0].convert(stamp.bounds,from:stamp)
            precondition(stage.layers[0].bounds.contains(rect))
        }
        show(tick+30,true)
        precondition(before == layers(stage.layers), "ordinary sample rebuilt the artwork")
        show(tick,false)
        precondition(abs(clock.transform.m12 + 1) < 0.001, "minute hand")
        precondition(layers(stage.layers).allSatisfy { $0.animationKeys() == nil })
        show(tick,true)
        precondition(clock.animationKeys()?.count == 1)
        show(period,true)
        let after = layers(stage.layers)
        let hand = after.first { $0.name == "Stillwick.Hour" }!
        precondition(abs(hand.transform.m12-0.5) < 0.001)
        show(14*period,true)
        precondition(!stage.layers[1].isHidden && stage.layers[1].zPosition > 20)
        show(14*period,false)
        precondition(layers(stage.layers).allSatisfy { $0.animationKeys() == nil })
        stage.update([],season:.spring,ticks:period,seed:0,moving:false)
        precondition(stage.layers.allSatisfy { $0.isHidden && ($0.sublayers ?? []).isEmpty })
        show(period,true)
        stage.clear()
        precondition(layers(stage.layers).count == 2)
    }
}
