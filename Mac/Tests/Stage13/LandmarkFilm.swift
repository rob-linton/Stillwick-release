import AppKit

/// A sequence of four-second close-ups from an isolated Generations run.
/// Only the landscape is visible, so one can inspect the small moving
/// parts without a market stall or visitor passing in front of the camera.
extension LandmarkTests {
    private struct Moment {
        let state: VillageState
        let panel: StreetPanel
    }

    static func wildlife() throws {
        let district = District(StreetPanel.allCases)
        var village = VillageState(seed:71,streets:district)
        village.setPace(.generations)
        var scenes = [String:Moment]()
        let order: [(String,PlaceKind)] = [
            ("ducks",.pier), ("bird",.bench), ("butterflies",.garden), ("clock",.clock),
            ("dragonfly",.pier), ("petals",.tree), ("dusk",.festival), ("night",.garden)
        ]
        for _ in 0..<(180*24) {
            village.advance(period,streets:district)
            if scenes.count == order.count { break }
            for panel in StreetPanel.allCases {
                let here = village.places.sites.filter { $0.street.panel == panel && $0.built }
                guard !here.isEmpty else { continue }
                func save(_ name: String) {
                    if scenes[name] == nil { scenes[name] = Moment(state:village,panel:panel) }
                }
                if village.date.hour == 19 && here.contains(where: { $0.kind == .festival && $0.lit }) {
                    save("dusk")
                }
                if village.date.hour == 11 && here.contains(where: { $0.kind == .clock }) { save("clock") }
                guard let sight = PlaceVisitor(here:here,panel:panel,date:village.date,
                                               season:village.season,seed:village.seed) else { continue }
                switch sight {
                case .robin: save("bird")
                case .ducks(true): save("ducks")
                case .butterflies: save("butterflies")
                case .dragonfly: save("dragonfly")
                case .fireflies: save("night")
                case .drift(.spring): save("petals")
                default: break
                }
            }
        }
        for (name,kind) in order {
            guard let moment = scenes[name] else { continue }
            try autoreleasepool { try clip(moment.state,moment.panel,kind,ducks:name == "ducks") }
        }
    }

    private static func clip(_ state: VillageState, _ panel: StreetPanel, _ kind: PlaceKind,
                             ducks: Bool) throws {
        let stage = PlaceStage(panel:panel), light = DayStage(panel:panel)
        let mark = PlaceSite.lane(kind,panel).counter, size = StreetJourney.size(for:panel)
        stage.update(state,moving:false)
        let layers = (stage.layers+[light.stage]).sorted { $0.zPosition < $1.zPosition }
        let width = 1280, height = 720
        let space = CGColorSpace(name:CGColorSpace.sRGB)!
        let bitmap = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        let c = CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:width*4,
                          space:space,bitmapInfo:bitmap)!
        let center = mark.x + (ducks && panel == .east ? 168 : 0)
        let scale = CGFloat(width) / (mark.height*3.55)
        let top = max(size.height-mark.y+mark.height*0.56,CGFloat(height)/scale*0.5)
        c.scaleBy(x:scale,y:scale)
        c.translateBy(x:CGFloat(width)/(2*scale)-center,y:CGFloat(height)/(2*scale)-top)
        let box = CGRect(origin:.zero,size:size)
        let season = state.season.rawValue
        for path in ["Motion/\(panel.poster).jpg","Motion/seasons/plates/Season-\(panel.rawValue)-\(season).png"] {
            let file = URL(fileURLWithPath:path)
            guard let source = CGImageSourceCreateWithURL(file as CFURL,nil),
                  let photo = CGImageSourceCreateImageAtIndex(source,0,nil) else { throw Problem.image }
            c.draw(photo,in:box)
        }
        let backdrop = c.makeImage()!
        for i in 0..<120 {
            autoreleasepool {
                let time = state.elapsed + 6*VillageClock.rate + i*2
                stage.update(state.places.sites,season:state.season,ticks:time,seed:state.seed,moving:false)
                light.update(ticks:time,moving:false,season:state.season)
                c.saveGState()
                c.concatenate(c.ctm.inverted())
                c.draw(backdrop,in:CGRect(x:0,y:0,width:width,height:height))
                c.restoreGState()
                for layer in layers where !layer.isHidden { layer.render(in:c) }
                let pixels = Data(bytesNoCopy:c.data!,count:width*height*4,deallocator:.none)
                FileHandle.standardOutput.write(pixels)
            }
        }
    }
}
