import AppKit

/// Test camera across the three streets. Each stamp, joint and landing
/// comes from the real saved pose. Never used by the saver or companion.
extension SkyTests {
    @MainActor private struct Screen {
        let layer: PostalStage
        let lighting: DayStage?
        let image: CGImage
        let path: PostalPath?
        let unit: CGFloat
        let frame: CGRect

        init?(_ state: VillageState, panel: StreetPanel, x: CGFloat) throws {
            let stage = PostalStage(panel:panel)
            stage.update(state,moving:false)
            guard !stage.stage.isHidden else { return nil }
            layer = stage
            lighting = state.post.flight == nil ? DayStage(panel:panel) : nil
            let box = stage.stage.bounds
            let url = URL(fileURLWithPath:"Motion/\(panel.poster).jpg")
            guard let source = CGImageSourceCreateWithURL(url as CFURL,nil),
                  let poster = CGImageSourceCreateImageAtIndex(source,0,
                      [kCGImageSourceShouldCacheImmediately:true] as CFDictionary) else { throw Failure.preview }
            image = poster
            path = state.post.flight.flatMap { PostalPath($0,on:panel,window:box) }
            unit = path?.unit ?? (panel == .market ? 0.67 : 1.08)
            frame = CGRect(x:x,y:-0.675*box.height/unit,width:box.width/unit,height:box.height/unit)
        }

        func focus(_ t: CGFloat) -> CGPoint? {
            if let path {
                let p = path.anchor(t)
                guard path.window.contains(p) || (path.fromHere && t < 7.5) || (path.toHere && t > 26.4)
                else { return nil }
                return CGPoint(x:frame.minX+p.x/unit,y:frame.minY+p.y/unit)
            }
            guard let p = descendants(layer.stage).first(where:{ $0.name == "Stillwick.Whim" })?.position
            else { return nil }
            return CGPoint(x:frame.minX+p.x/unit,y:frame.minY+p.y/unit)
        }

        func paint(_ c: CGContext) {
            c.saveGState()
            c.translateBy(x:frame.minX,y:frame.minY)
            c.scaleBy(x:1/unit,y:1/unit)
            let box = layer.stage.bounds
            c.clip(to:box)
            c.draw(image,in:box)
            let plates = [layer.stage, lighting?.stage].compactMap { $0 }
            for plate in plates.sorted(by:{ $0.zPosition < $1.zPosition }) { plate.render(in:c) }
            c.restoreGState()
        }
    }

    static func review(_ state: VillageState, still: URL?) throws {
        var screens = [Screen]()
        for panel in StreetPanel.allCases {
            if let next = try Screen(state,panel:panel,x:screens.last?.frame.maxX ?? 0) {
                screens.append(next)
            }
        }
        let width = 1280, height = 720, bytes = width * height * 4
        let bitmap = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        guard let ctx = CGContext(data:nil,width:width,height:height,bitsPerComponent:8,
            bytesPerRow:width*4,space:CGColorSpace(name: CGColorSpace.sRGB)!,bitmapInfo:bitmap)
        else { throw Failure.preview }
        let half: CGFloat = state.post.flight != nil ? 440 : 278
        let tall = half * CGFloat(height) / CGFloat(width)
        let limit = screens.last!.frame.maxX
        let base = screens.map { $0.frame.minY }.max()!
        let top = screens.map { $0.frame.maxY }.min()!
        let key = state.post.flight == nil ? [860] : [570,1030,1140,1500]
        let ticks = still == nil ? Array(stride(from:0,to:hour,by:2)) : key
        var sample = state
        for tick in ticks {
            try autoreleasepool {
                if sample.elapsed != state.elapsed+tick {
                    sample.advance(state.elapsed+tick-sample.elapsed,streets:all)
                }
                for screen in screens {
                    screen.layer.update(sample,moving:false)
                    screen.lighting?.update(sample,moving:false)
                }
                let now = CGFloat(tick) / CGFloat(VillageClock.rate)
                guard let p = screens.compactMap({ $0.focus(now) }).first else { throw Failure.preview }
                let midX = min(limit-half,max(half,p.x))
                let midY = min(top-tall,max(base+tall,p.y))
                let pane = CGRect(x:midX-half,y:midY-tall,width:half*2,height:tall*2)
                ctx.saveGState()
                ctx.scaleBy(x:CGFloat(width)/(2*half), y:CGFloat(width)/(2*half))
                ctx.translateBy(x:-pane.minX,y:-pane.minY)
                for screen in screens where screen.frame.intersects(pane) { screen.paint(ctx) }
                ctx.restoreGState()
                if let still {
                    let name = CommandLine.arguments[1] + "-\(tick).png"
                    let file = still.appendingPathComponent(name)
                    guard let image = ctx.makeImage(),
                          let writer = CGImageDestinationCreateWithURL(file as CFURL,"public.png" as CFString,1,nil)
                    else { throw Failure.preview }
                    CGImageDestinationAddImage(writer,image,nil)
                    if !CGImageDestinationFinalize(writer) { throw Failure.preview }
                } else {
                    let pixels = Data(bytesNoCopy:ctx.data!,count:bytes,deallocator:.none)
                    FileHandle.standardOutput.write(pixels)
                }
            }
        }
    }
}
