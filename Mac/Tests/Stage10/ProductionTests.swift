import AppKit
import ImageIO

@main @MainActor
enum ProductionTests {
    static let hour = NeighbourShift.duration

    static func main() {
        let bundle = Bundle(path: CommandLine.arguments[1])!
        ProvisionVisual.check(bundle)
        for panel in StreetPanel.allCases {
            let streets = District([panel])
            var state = VillageState(seed: 71, streets: streets)
            state.setPace(.generations)
            state.advance(900, streets: streets)
            var seen = Set<ProductionShift.Kind>()
            for _ in 0..<(24*100) {
                if let shift = state.neighbourhood.production, seen.insert(shift.kind).inserted {
                    autoreleasepool { verify(shift, state, panel, bundle) }
                }
                if seen.count == 7 { break }
                state.advance(hour, streets: streets)
            }
            precondition(seen.count == 7, "Unseen shifts on \(panel): \(seen)")
            checkShutters(panel)
        }
        print("Production on every street, seven jobs, seek and pause, opening and closing shutters passed")
    }

    static func verify(_ job: ProductionShift, _ state: VillageState, _ panel: StreetPanel, _ bundle: Bundle) {
        precondition(job.street.panel == panel && state.valid)
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let library = images.motion!
        let book = library.costume(job.page)!
        precondition(book.clips["teach"]?.cells.count == 48 && book.clips["walk"]?.cells.count == 24)
        let bookings = NeighbourPlan(state).bookings
        let route = ProductionRoute(job, avoiding: Set(bookings.map(\.site)),
                                    family: state.familyScene.contains { $0.panel == panel })
        let production = ProductionStage(panel: panel)
        let sprite = production.stage.sublayers!.first!
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        var cursor = job.start, walking = 0, working = 0
        while cursor < job.start+hour {
            let cue = route.cue(at: cursor)
            precondition(cue.start == cursor && cue.end > cursor)
            if cue.clip == "walk" { walking += 1 }
            if cue.clip == "teach" { working += 1 }
            if cue.clip != "outside" {
                let cells = book.clips[cue.clip]!.cells
                for tick in cue.start..<cue.end {
                    precondition(cells.indices.contains(route.frame(cue, at: tick).index))
                }
            }
            cursor = cue.end
        }
        precondition(cursor == job.start+hour && walking == 2 && working == 3)
        let delay = production.update(state, avoiding: bookings, images: images, moving: true)
        precondition(delay == 60 && !production.stage.isHidden && sprite.animation(forKey: "contentsRect") != nil)
        let position = sprite.position
        let bed = production.bed.stage
        let box = bed.sublayers!.first!
        let cropShift = job.kind == .sow || job.kind == .harvest
        precondition(bed.isHidden != cropShift)
        if cropShift {
            precondition(box.animation(forKey: "opacity")?.timeOffset == 15)
        }
        library.suspend()
        _ = production.update(state, avoiding: bookings, images: images, moving: false)
        precondition(library.idle && sprite.position == position && sprite.animationKeys()?.isEmpty != false)
        let crop = sprite.contents as! CGImage
        precondition(crop.width <= 224 && crop.height <= 326)
        if cropShift {
            let ears = box.sublayers!
            precondition(([box] + ears).allSatisfy { $0.animationKeys()?.isEmpty ?? true })
            if job.kind == .harvest {
                precondition(ears[0].opacity == 0 && ears[1].opacity > 0 && ears[1].opacity < 1 && ears[2].opacity == 1)
            } else {
                precondition(ears.allSatisfy(\.isHidden))
            }
            production.bed.clear()
            precondition(bed.isHidden && ([box] + ears).allSatisfy { $0.contents == nil })
        }
        CATransaction.commit()
        CATransaction.flush()
        if CommandLine.arguments.count > 2 {
            let cast = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
            let file = URL(fileURLWithPath: CommandLine.arguments[2]).appendingPathComponent("\(panel.rawValue)-\(job.kind).jpg")
            let source = CGImageSourceCreateWithURL(bundle.url(forResource: panel.poster, withExtension: "jpg")! as CFURL, nil)!
            let photo = CGImageSourceCreateImageAtIndex(source, 0, nil)!
            let camera = ReviewTarget(panel: panel, width: 1056, height: 594)
            let scale = CGFloat(photo.width) / StreetJourney.size(for: panel).width
            let target = route.lane.stop
            camera.crop(left: min(photo.width-1056, max(0, Int(target.x*scale)-528)),
                        top: min(photo.height-594, max(0, Int((target.y-0.52*target.height)*scale)-297)), in: photo)
            let stage = VillageStage(panel: panel, images: cast)
            let pixels = camera.draw(tick: state.elapsed, background: camera.still!, stage: stage, state: state)
            precondition(Set(pixels.prefix(2048)).count > 20, "Empty proof")
            camera.save(pixels, at: file)
        }
    }

    static func checkShutters(_ panel: StreetPanel) {
        let streets = District([panel])
        var state = VillageState(seed: 71, streets: streets)
        let shutters = ShopShutters(panel: panel)
        let layer = shutters.stage.sublayers!.first!
        let door = layer.sublayers!.first!
        state.advance((panel == .market ? 0 : 2*hour) + 55, streets: streets)
        shutters.update(state, moving: true)
        let height = door.position.y
        precondition(height > 0 && height < door.bounds.height && door.animation(forKey: "position.y") != nil)
        shutters.update(state, moving: false)
        precondition(door.position.y == height && door.animationKeys()?.isEmpty != false)
        state.advance(hour, streets: streets)
        shutters.update(state, moving: true)
        precondition(layer.isHidden && door.contents == nil)
        state.advance((22 - state.date.hour)*hour, streets: streets)
        shutters.update(state, moving: true)
        precondition(!layer.isHidden && door.contents != nil && door.position.y == 0 && door.animationKeys()?.isEmpty != false)
    }
}
