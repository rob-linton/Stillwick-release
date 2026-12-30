import AppKit

extension PassengerTests {
    /// Use the actual street posters and the resting layers at handover.
    static func preview(_ layer: CALayer, _ trip: PassengerFlight, in folder: URL) throws {
        let file = URL(fileURLWithPath: "Motion/\(trip.panel.poster).jpg")
        let size = StreetJourney.size(for: trip.panel)
        let target = trip.pose(hour / 2)
        let w = 860, h = 570
        guard let source = CGImageSourceCreateWithURL(file as CFURL,nil),
              let poster = CGImageSourceCreateImageAtIndex(source,0,nil),
              let c = CGContext(data: nil, width: w,height: h,bitsPerComponent: 8,bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(),bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { throw Failure.preview }
        let scale = CGFloat(poster.width) / size.width
        c.translateBy(x: (CGFloat(w)/2 - target.anchor.x*scale).rounded(),
                      y: (CGFloat(h)/2 - target.anchor.y*scale).rounded())
        c.scaleBy(x: scale, y: scale)
        c.draw(poster, in: CGRect(origin: .zero,size: size))
        layer.render(in: c)
        let url = folder.appendingPathComponent("Passenger-\(trip.panel.rawValue).png")
        guard let frame = c.makeImage(),
              let export = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString,1,nil)
            else { throw Failure.preview }
        CGImageDestinationAddImage(export,frame,nil)
        guard CGImageDestinationFinalize(export) else { throw Failure.preview }
    }

    /// A full village can trigger travel independently of the choices
    /// made on any particular 200-year replay.
    static func departure() throws {
        var village = Lineage(seed: 1)
        village.day = 14 * 360 - 1
        village.comeOfAge()
        village.fillRoles()
        while village.people.count < 24 { village.newcomer(nil, age: 25) }
        village.advance(to: village.day + 1)
        guard let traveller = village.events.first(where: { $0.kind == .departure }) else { throw Failure.booking }
        precondition(village.valid && village.person(traveller.subject) == nil)
        for panel in StreetPanel.allCases {
            func trip(_ h: Int) -> PassengerFlight? {
                PassengerFlight(story: nil, lineage: village, district: District([panel]), tick: (h - 6) * hour)
            }
            guard let flight = trip(16) else { throw Failure.booking }
            precondition(trip(15) == nil && trip(17) == nil)
            precondition(!flight.inbound && flight.panel == panel && flight.passenger == traveller.subject)
            check(flight)
        }
        print("One 16:00 service on the recorded departure date, tested on each street")
    }
}
