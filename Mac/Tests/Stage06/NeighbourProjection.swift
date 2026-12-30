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
        var parcels = 0
        for stage in stages {
            precondition(stage.update(state, moving: true) > 0)
            for layer in stage.layers where !layer.isHidden {
                if let key = layer.name, key.hasPrefix("Stillwick.Neighbour.") {
                    let sprite = layer.sublayers!.first!
                    precondition(sprite.contents != nil && layer.mask?.contents != nil && moving[key] == nil)
                    moving[key] = sprite.position
                } else if layer.name?.hasPrefix("Stillwick.Counter.") == true,
                          let prop = layer.sublayers?.last, !prop.isHidden {
                    precondition(prop.contents != nil && prop.animation(forKey: "position") != nil)
                    parcels += 1
                }
            }
        }
        precondition(moving.count == plan.bookings.filter { $0.cue(at: tick).clip != "outside" }.count)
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
                let parts = [layer] + (layer.sublayers ?? []) + [layer.mask].compactMap { $0 }
                precondition(parts.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
                guard !layer.isHidden, let key = layer.name, let position = moving[key] else { continue }
                precondition(held.insert(key).inserted)
                let sprite = layer.sublayers!.first!
                precondition(!layer.isHidden && position == sprite.position && sprite.contentsRect.width == 1)
                let mask = layer.mask!.contents as! CGImage
                precondition(mask.width < 260 && mask.height < 400)
                let cell = sprite.contents as! CGImage
                precondition(cell.width == 168 && cell.height == 324)
                bytes += cell.bytesPerRow * cell.height
            }
        }
        precondition(held == Set(moving.keys))
        precondition(bytes < 2 * 1024 * 1024)
    }
}
