import AppKit

extension NeighbourTests {
    /// Compare all holdable drawing pixels with the baked source. Retain
    /// only the decoded sheet being tested and one small decompressed pose.
    static func verifyHolds(_ page: NeighbourPage, _ book: SpriteBook, _ cast: CastArt) {
        let atlas = book.image, sheet = book.sheet
        let reference = CGContext(data: nil, width: atlas.width, height: atlas.height, bitsPerComponent: 8,
            bytesPerRow: 0, space: atlas.colorSpace!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        reference.draw(atlas, in: CGRect(x: 0, y: 0, width: atlas.width, height: atlas.height))
        let w = atlas.width / sheet.columns, h = atlas.height / sheet.rows
        for index in Set(book.clips.values.flatMap(\.cells)) {
            autoreleasepool {
                let cell = cast.restingCell(page, book: book, rect: sheet.rect(index))!
                let offset = (index / sheet.columns) * h * reference.bytesPerRow + index % sheet.columns * w * 4
                let bytes = cell.dataProvider!.data!
                let start = CFDataGetBytePtr(bytes)!
                withExtendedLifetime(bytes) {
                    for row in 0..<h {
                        let original = reference.data!.advanced(by: offset + row * reference.bytesPerRow)
                        precondition(memcmp(original, start + row * cell.bytesPerRow, w * 4) == 0, page.name)
                    }
                }
            }
        }
    }

    private static func checkStation(_ sprite: CALayer, _ cue: NeighbourCue, at tick: Int, moving: Bool) {
        let visit = cue.booking, mark = visit.target
        let after = tick >= visit.shift.start + half
        precondition(sprite.position == CGPoint(x: mark.x, y: sprite.superlayer!.bounds.height-mark.y))
        precondition(sprite.affineTransform().a == -visit.site.lane.approach)
        precondition(abs(sprite.bounds.width - 176*mark.height*visit.scale/200) < 0.001)
        let fade = sprite.animation(forKey: "opacity") as? CABasicAnimation
        if cue.clip == "walk" {
            let left = after ? cue.end-tick : tick-cue.start
            precondition(abs(sprite.opacity - min(1, Float(left)/30)) < 0.0001)
            if moving && (after || left < 30) {
                precondition(fade?.duration == 0.5)
                precondition((fade?.fromValue as? NSNumber)?.intValue == (after ? 1 : 0))
                precondition((fade?.toValue as? NSNumber)?.intValue == (after ? 0 : 1))
            } else { precondition(fade == nil) }
        } else { precondition(sprite.opacity == 1 && fade == nil) }
        if moving {
            precondition(sprite.contentsRect == CGRect(x: after ? 0.5 : 0, y: 0, width: 0.5, height: 1))
            let image = sprite.contents as! CGImage
            precondition(image.width == 528 && image.height == 324)
        }
    }

    private static func checkGesture(_ sprite: CALayer, _ cue: NeighbourCue, at tick: Int) {
        let animation = sprite.animation(forKey: "contentsRect") as! CAKeyframeAnimation
        precondition(animation.calculationMode == .discrete && animation.duration == 2)
        precondition(animation.timeOffset == Double(tick-cue.start)/60)
        let cells = animation.values as! [NSValue]
        precondition(cells.count == 120 && sprite.contentsRect == cells[tick-cue.start].rectValue)
        for (offset, cell) in cells.enumerated() {
            let index = offset*24/60
            let rect = CGRect(x: CGFloat(index%8)/8, y: CGFloat(5-index/8)*(1/6),
                              width: 1/8, height: 1/6)
            precondition(cell.rectValue == rect)
        }
    }

    /// Exercise the real packed drawings and retirement order used by
    /// VillageSession. Every visible drawing must become a single small cell.
    static func projection(_ bundle: Bundle, _ tick: Int) async throws {
        let streets = District(all)
        var state = VillageState(seed: 71, streets: streets)
        state.advance(tick, streets: streets)
        let cast = CastArt.prepared(bundle: bundle, state: state, panels: Set(all))!
        let library = cast.motion!
        let stages = all.map { VillageStage(panel: $0, images: cast) }
        let plan = NeighbourPlan(state)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        var moving = [String: CGPoint]()
        var stations = [String: NeighbourCue](), gestures = [String: NeighbourCue]()
        for booking in plan.bookings {
            let cue = booking.cue(at: tick), name = booking.person.rawValue
            if cue.station != nil { stations["Stillwick.Station." + name] = cue }
            if case .job = cue.page { gestures["Stillwick.Neighbour." + name] = cue }
        }
        var float: CGPoint?
        var parcels = 0
        for stage in stages {
            precondition(stage.update(state, moving: true) > 0)
            for layer in stage.layers where !layer.isHidden {
                if layer.name == "Stillwick.Fishing" {
                    let parts = layer.sublayers!.first!.sublayers!
                    let cork = parts.first { $0.name == "Float" }!
                    precondition(float == nil && cork.contents != nil && cork.animation(forKey: "position") != nil)
                    float = cork.position
                }
                if let key = layer.name, key.hasPrefix("Stillwick.Station.") {
                    let sprite = layer.sublayers!.first!
                    precondition(moving[key] == nil)
                    checkStation(sprite, stations[key]!, at: tick, moving: true)
                    moving[key] = sprite.position
                } else if let key = layer.name, key.hasPrefix("Stillwick.Neighbour.") {
                    let sprite = layer.sublayers!.first!
                    precondition(sprite.contents != nil && layer.mask?.contents != nil && moving[key] == nil)
                    if let cue = gestures[key] { checkGesture(sprite, cue, at: tick) }
                    moving[key] = sprite.position
                } else if layer.name?.hasPrefix("Stillwick.Counter.") == true,
                          let prop = layer.sublayers?.last, !prop.isHidden {
                    precondition(prop.contents != nil && prop.animation(forKey: "position") != nil)
                    parcels += 1
                }
            }
        }
        precondition(moving.count == stations.count + plan.bookings.filter { $0.cue(at: tick).clip != "outside" }.count)
        precondition((float != nil) == plan.bookings.contains { $0.cue(at: tick).page == .river })
        if tick % hour == half {
            let expected = state.neighbourhood.bookings.filter { !$0.waiting && TradeInk($0.call) != nil }.count
            precondition(expected == parcels)
        }
        precondition(library.prepared)
        library.suspend()
        precondition(library.idle)
        var bytes = 0
        var held = Set<String>()
        for stage in stages {
            _ = stage.update(state, moving: false)
            for layer in RestingScene(stage).layers {
                if layer.name == "Stillwick.Fishing" && !layer.isHidden {
                    let gear = layer.sublayers!.first!.sublayers!
                    precondition(gear.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
                    precondition(gear.first { $0.name == "Float" }!.position == float)
                    float = nil
                }
                let parts = [layer] + (layer.sublayers ?? []) + [layer.mask].compactMap { $0 }
                precondition(parts.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
                guard !layer.isHidden, let key = layer.name, let position = moving[key] else { continue }
                precondition(held.insert(key).inserted)
                let sprite = layer.sublayers!.first!
                precondition(!layer.isHidden && position == sprite.position && sprite.contentsRect.width == 1)
                if let cue = stations[key] {
                    checkStation(sprite, cue, at: tick, moving: false)
                } else {
                    let mask = layer.mask!.contents as! CGImage
                    precondition(mask.width < 260 && mask.height < 400)
                    let crop = sprite.frame.insetBy(dx: -1, dy: -1).integral.intersection(layer.bounds)
                    precondition(layer.mask!.frame == crop)
                }
                let cell = sprite.contents as! CGImage
                let wide = stations[key] != nil || gestures[key] != nil
                precondition(cell.width == (wide ? 264 : 168) && cell.height == 324)
                bytes += cell.bytesPerRow * cell.height
            }
        }
        precondition(held == Set(moving.keys))
        precondition(float == nil)
        precondition(bytes < 2 * 1024 * 1024)
    }
}
