import AppKit

extension PostMotion {
    /// Two tosses, each followed by its own expanding ring. No particle
    /// emitter or physics loop. The arc starts on the open palm and ends
    /// on the water painted behind the bank, independent of screen size.
    func feed(_ street: StreetPanel) {
        let water: CGPoint
        switch street {
        case .market: water = CGPoint(x: 1050, y: 779)
        case .west: water = CGPoint(x: 2610, y: 1155)
        case .east: water = CGPoint(x: 2005, y: 1170)
        }
        let target = CGPoint(x: water.x, y: StreetJourney.size(for: street).height - water.y)
        let hand = point(43, 108)
        let crumbs = put(CGSize(width: 24, height: 21), x: 43, y: 108) { p in
            for (x,y) in [(3,10),(-7,6),(8,4),(-3,18)] {
                p.oval(CGFloat(x),CGFloat(y),2.4,2.4,0x9b4c22)
                p.oval(CGFloat(x),CGFloat(y)+0.6,1.9,1.9,p.cream)
            }
        }
        let ring = put(CGSize(width: 86, height: 32), x: 0, y: 0) { p in
            for r: CGFloat in [27,40] {
                p.c.setStrokeColor(DayPalette.color(0xfff9d2))
                p.c.setLineWidth(2.3)
                p.c.strokeEllipse(in: CGRect(x: -r, y: 16-r/3, width: 2*r, height: 2*r/3))
            }
            for (x,y) in [(-3,28),(-17,23),(15,26)] {
                p.oval(CGFloat(x),CGFloat(y),1.9,3,p.cream)
            }
        }
        ring.position = target
        // Relative to the furniture cue at 620. Release at drawing 45
        // and 135 of the 24 fps toss, splash a second later.
        func phase(_ t: Int) -> Int { t - (t < 365 ? 152 : 377) }
        animate(crumbs, "position") { t in
            let u = min(1, max(0, CGFloat(phase(t))/62))
            let arc = 260 * self.unit * u * (1-u)
            return NSValue(point: CGPoint(x: hand.x + u*(target.x-hand.x),
                                          y: hand.y + u*(target.y-hand.y) + arc))
        }
        animate(crumbs, "opacity") { t in
            let elapsed = phase(t)
            return min(1, max(0, Double(min(elapsed+5, 65-elapsed))/6))
        }
        animate(ring, "transform.scale") { t in min(1.3, max(0.2, Double(phase(t)-54)/75)) }
        animate(ring, "opacity") { t in
            let elapsed = phase(t) - 60
            return min(1, max(0, Double(elapsed)/7), max(0, 1-Double(elapsed)/94))
        }
    }
}
