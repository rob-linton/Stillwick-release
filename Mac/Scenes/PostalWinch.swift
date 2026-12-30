import Foundation

extension PostalPath {
    /// The hook hangs below the keel, which is the ship's pitch pivot.
    /// While docked, compensate for hull heave so the bag rests on the shelf.
    func cable(_ t: CGFloat) -> CGFloat {
        let near = Self.ease((t-8.5)/1.0) * (1-Self.ease((t-9.75)/2.15))
        let far = Self.ease((t-23.1)/1.9) * (1-Self.ease((t-25.25)/1.15))
        let heave = 2.35 * sin(1.42*t) + 0.7 * sin(3.27*t)
        return 18 + (73 + heave) * (near+far)
    }

    func swing(_ t: CGFloat) -> CGFloat {
        let cruise = Self.ease((t-10)/2) * (1-Self.ease((t-21.0)/2))
        let change = 0.145 * sin(0.57 * (t-12))
        return cruise * (0.045 * sin(2.17*t) + change)
    }

    func load(_ t: CGFloat) -> CGPoint {
        if t <= 9.5 && fromHere { return CGPoint(x:send.x,y:send.y+57*unit) }
        if t >= 25 && toHere { return CGPoint(x:receive.x,y:receive.y+57*unit) }
        let vessel = anchor(t), rope = cable(t) * unit
        return CGPoint(x:vessel.x + rope*sin(swing(t)), y:vessel.y - rope*cos(swing(t)))
    }

    func visibleLoad(_ t: CGFloat) -> CGFloat {
        if t < 9.5 { return fromHere ? Self.ease((t-2.0)/1.4) : 0 }
        if t > 25 { return toHere ? Self.ease((29.5-t)/1.4) : 0 }
        return 1
    }
}
