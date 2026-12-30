import AppKit

extension LandmarkTests {
    enum Problem: Error { case image }

    /// All eight on each street is the most crowded arrangement. Use
    /// the production layout and paused layers, including clock and birds.
    static func review(_ directory: URL) throws {
        for street in Visit.allCases {
            let panel = street.panel
            let source = URL(fileURLWithPath:"Motion/\(panel.poster).jpg")
            guard let file = CGImageSourceCreateWithURL(source as CFURL,nil),
                  let image = CGImageSourceCreateImageAtIndex(file,0,nil) else { throw Problem.image }
            let stage = PlaceStage(panel:panel)
            let size = StreetJourney.size(for:panel)
            let crop = panel == .market ? CGRect(x:221,y:0,width:1220,height:495)
                                        : CGRect(x:632,y:0,width:2330,height:704)
            let scale: CGFloat = panel == .market ? 2 : 1
            guard let c = CGContext(data:nil,width:Int(crop.width*scale),height:Int(crop.height*scale),
                                    bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,
                                    bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)
            else { throw Problem.image }
            c.scaleBy(x:scale,y:scale)
            c.translateBy(x:-crop.minX,y:-crop.minY)
            let hour = panel == .market ? 7 : panel == .west ? 6 : 7
            stage.update(records(street),season:.spring,ticks:(hour-6)*period+period/2,seed:0,moving:false)
            c.draw(image,in:CGRect(origin:.zero,size:size))
            for layer in stage.layers.sorted(by:{ $0.zPosition < $1.zPosition }) { layer.render(in:c) }
            let url = directory.appendingPathComponent("\(panel.poster)-landmarks.png")
            guard let result = c.makeImage(),
                  let writer = CGImageDestinationCreateWithURL(url as CFURL,"public.png" as CFString,1,nil)
            else { throw Problem.image }
            CGImageDestinationAddImage(writer,result,nil)
            if !CGImageDestinationFinalize(writer) { throw Problem.image }
        }
    }
}
