import AppKit

@MainActor @main enum SkyTests {
    static let hour = NeighbourShift.duration
    static let all = District(StreetPanel.allCases)

    static func main() throws {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        var state = VillageState(seed:71,streets:all)
        var letter, cargo, garden, shoal, sail: VillageState?
        for _ in 0..<24*44 {
            if let air = state.post.flight {
                if !air.cargo && letter == nil { letter = state }
                if air.cargo && cargo == nil { cargo = state }
            } else {
                let sightings = StreetPanel.allCases.compactMap { PostalSight(state,panel:$0) }
                precondition(sightings.count <= 1)
                switch sightings.first {
                case .garden: garden = state
                case .shoal: shoal = state
                case .sail: sail = state
                case nil: break
                }
            }
            if letter != nil && cargo != nil && garden != nil && shoal != nil && sail != nil { break }
            state.advance(hour,streets:all)
        }
        guard let letter, let cargo, let garden, let shoal, let sail else { throw Failure.missing }
        let args = CommandLine.arguments
        if args.count > 1 {
            let samples = ["letter":letter,"cargo":cargo,"garden":garden,"shoal":shoal,"sail":sail]
            guard let sample = samples[args[1]] else { throw Failure.missing }
            try review(sample,still:args.count == 3 ? URL(fileURLWithPath:args[2]) : nil)
            return
        }
        for bits in [0,1,2,3,5,6,7] {
            let panels = [Visit.west,.market,.east].filter(District(rawValue:bits).visible.contains)
            for wide in [false,true] {
                for cargo in [false,true] {
                    geometry(panels,right:true,cargo:cargo,wide:wide)
                    geometry(panels.reversed(),right:false,cargo:cargo,wide:wide)
                }
            }
        }
        print("56 mail routes, contact with both piers and every display cut passed")
        for sample in [letter,cargo,garden,shoal,sail] {
            try autoreleasepool { try inspect(sample) }
        }
    }

    enum Failure: Error { case missing, preview }

    static func descendants(_ layer: CALayer) -> [CALayer] {
        [layer] + (layer.sublayers ?? []).flatMap(descendants)
    }

    static func inspect(_ saved: VillageState) throws {
        var sample = saved
        sample.advance(570,streets:all)
        let restored = try JSONDecoder().decode(VillageState.self,from:JSONEncoder().encode(sample))
        precondition(sample == restored && restored.valid)
        var peak = 0, count = 0
        for panel in StreetPanel.allCases {
            let stage = PostalStage(panel:panel)
            stage.update(saved,moving:true)
            if stage.stage.isHidden { precondition(stage.stage.sublayers == nil); continue }
            count += 1
            let parts = descendants(stage.stage)
            stage.update(saved,moving:true)
            precondition(parts == descendants(stage.stage))
            var seen = Set<ObjectIdentifier>()
            let images = parts.compactMap { $0.contents }.map { $0 as! CGImage }.filter {
                seen.insert(ObjectIdentifier($0)).inserted
            }
            let bytes = images.reduce(0) { $0+$1.bytesPerRow*$1.height }
            peak = max(peak,bytes)
            precondition((1...2_097_152).contains(bytes), String(bytes))
            stage.update(restored,moving:false)
            precondition(parts.allSatisfy { ($0.animationKeys() ?? []).isEmpty })
            if let air = sample.post.flight {
                let path = PostalPath(air,on:panel,window:stage.stage.bounds)!
                let keel = parts.first { $0.name == "Stillwick.PostKeel" }!
                precondition(keel.position == path.anchor(9.5))
            }
            stage.update(restored,moving:true)
            let effects = parts.flatMap { layer in
                (layer.animationKeys() ?? []).compactMap { layer.animation(forKey:$0) }
            }
            precondition(!effects.isEmpty && effects.allSatisfy {
                $0.duration == 30 && $0.timeOffset == 9.5 && $0.repeatCount == 0
            })
            var next = restored
            next.advance(hour-570,streets:all)
            stage.update(next,moving:true)
            precondition(parts[1].superlayer == nil)
        }
        let flight = saved.post.flight
        precondition(count == (flight?.route.count ?? 1))
        let sight = StreetPanel.allCases.compactMap { PostalSight(saved,panel:$0) }.first
        let label = sight.map { String(describing:$0) } ?? (flight?.cargo == true ? "cargo" : "letter")
        print(label,saved.elapsed,flight?.route.map { $0.panel.rawValue } ?? [],count,"visible, pause and release passed, largest sum of stamp bytes",peak)
    }
}
