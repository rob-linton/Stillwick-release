import Foundation

/// One route in display widths. The screen cuts, rather than the edges
/// of the cropped paintings, are the joins between consecutive panels.
struct PostalPath: Equatable {
    let panel: StreetPanel
    let window: CGRect
    let heading, offset, count, unit: CGFloat
    let send, receive: CGPoint
    let cargo: Bool
    let start, letter: Int

    init?(_ mail: MailFlight, on panel: StreetPanel, window: CGRect) {
        guard let index = mail.route.firstIndex(where: { $0.panel == panel }),
              let first = mail.route.first, let last = mail.route.last,
              !window.isEmpty else { return nil }
        let right = first == last ? mail.letter.isMultiple(of: 2) : first == .west || last == .east
        self.panel = panel
        self.window = window
        heading = right ? 1 : -1
        count = CGFloat(mail.route.count)
        offset = CGFloat(index)
        start = mail.start
        letter = mail.letter
        cargo = mail.cargo
        let natural: CGFloat = (panel == .market ? 0.88 : 1.52) * (mail.cargo ? 1.12 : 1)
        // Artist coordinates on the paved landings, measured from the sky.
        let a,b: CGPoint
        let size = StreetJourney.size(for: panel)
        func landing(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x * size.width, y: (1-y) * size.height)
        }
        switch panel {
        case .west: (a,b) = (landing(0.330,0.655), landing(0.640,0.580))
        case .market: (a,b) = (landing(0.405,0.582), landing(0.690,0.588))
        case .east: (a,b) = (landing(0.266,0.618), landing(0.695,0.735))
        }
        send = right ? a : b
        receive = right ? b : a
        // On a letterboxed market the upper sky can be entirely above
        // the visible cut. Leave room for the gas bag at both docks.
        let clearance = window.maxY - max(a.y,b.y)
        let reach: CGFloat = mail.cargo ? 216 : 168
        let lift = min(clearance / (148 + reach),window.height*0.24/reach)
        unit = min(natural,max(0.48,lift))
    }

    var fromHere: Bool { offset == 0 }
    var toHere: Bool { offset == count - 1 }

    static func ease(_ x: CGFloat) -> CGFloat {
        let u = min(1,max(0,x))
        return u*u*(3-2*u)
    }

    /// Match both the departure and arrival cuts, regardless of how much
    /// art was cropped. The two berths stay attached to the painting.
    func anchor(_ t: CGFloat) -> CGPoint {
        let arriving = t < 7.5, leaving = t > 26.4
        let run = Self.ease((t - 12) / 11)
        let u: CGFloat
        if arriving { u = -0.21 + 0.56 * Self.ease(t / 7.5) }
        else if leaving { u = count - 0.35 + 0.56 * Self.ease((t-26.4)/3.6) }
        else { u = 0.35 + (count - 0.7) * run }
        let local = u - offset
        let left = heading > 0 ? window.minX : window.maxX
        let right = heading > 0 ? window.maxX : window.minX
        let startFix = fromHere ? send.x - left - heading * 0.35 * window.width : 0
        let endFix = toHere ? receive.x - right + heading * 0.35 * window.width : 0
        let a = Self.ease(local/0.35) * Self.ease((0.65-local)/0.3)
        let b = Self.ease((local-0.35)/0.3) * Self.ease((1-local)/0.35)
        // Either half of a vessel crossing the cut should travel the
        // same number of its own lengths, even on different aspect ratios.
        let seam = local < 0.5 ? local : local - 1
        let inner = local < 0.5 ? !fromHere : !toHere
        let blend = inner ? Self.ease((0.22-abs(seam))/0.14) : 0
        let span = min(window.width*1.25,max(window.width*0.75,1830*unit))
        let join = (span - window.width)*seam*blend
        let x = left + heading * (local * window.width + join) + a * startFix + b * endFix
        let sky = window.minY + window.height * 0.675
        let rise = 0.075 * window.height * max(0, 1 - a - b) * sin(.pi * run) * (1-blend)
        let y = sky + (fromHere ? a * (send.y+148*unit-sky) : 0)
            + (toHere ? b * (receive.y+148*unit-sky) : 0) + rise
        let bob = unit * (2.35 * sin(1.42*t) + 0.7 * sin(3.27*t))
        return CGPoint(x: x, y: y + bob)
    }
}
