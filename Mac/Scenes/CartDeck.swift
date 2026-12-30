import QuartzCore

/// Boiler, suspended bed, loose cargo and running gear have distinct
/// centres of rotation. In particular neither wheel rides on the springs.
@MainActor
final class CartDeck {
    let road: CartRoad
    let rig = CALayer()
    private let body = CALayer(), cargo = CALayer(), back = CALayer(), vent = CALayer()
    private let wheel, tire, axle, key, pennant, flash: CALayer
    private let clouds: [CALayer]

    init?(_ road: CartRoad, book: SpriteBook) {
        self.road = road
        let run = road.run
        guard let engine = CartInk("engine", book: book), let rail = CartInk("bed", book: book),
              let spoke = CartInk("spoke", book: book), let pin = CartInk("collar", book: book),
              let flag = CartInk("marker", book: book), let cloud = CartInk("puff", book: book),
              let shine = CartInk("gleam", book: book), let goods = CartInk(run.load.rawValue, book: book)
        else { return nil }
        rig.name = "Stillwick.Cart.Chassis"
        body.name = "Stillwick.Cart.Spring"
        cargo.name = "Stillwick.Cart.Load"
        rig.addSublayer(body)
        body.addSublayer(vent)
        let plume = vent
        clouds = (0..<3).map { _ in cloud.place(in: plume) }
        _ = engine.place(in: body, x: 65, y: -35)
        body.addSublayer(cargo)
        if run.load == .iron {
            _ = goods.place(in: cargo, x: -45, y: -73)
        } else if run.quantity > 1 {
            for side: CGFloat in [-1, 1] {
                let sack = goods.place(in: cargo, x: 28*side, y: -2*side)
                sack.setAffineTransform(CGAffineTransform(rotationAngle: -0.086*side))
            }
        } else { _ = goods.place(in: cargo) }
        _ = rail.place(in: body, x: 65, y: -35)
        pennant = flag.place(in: body, x: 169, y: 57)
        wheel = spoke.place(in: rig, x: -65, y: 35)
        axle = pin.place(in: wheel, x: wheel.bounds.midX, y: wheel.bounds.midY)
        rig.addSublayer(back)
        tire = spoke.place(in: back)
        key = pin.place(in: rig)
        flash = shine.place(in: rig, x: 65, y: 35)
    }

    func show(_ track: CartTrack, tick: Int) {
        let h = StreetJourney.size(for: road.panel).height
        track.position(rig) { CGPoint(x: $0.foot.x, y: h - $0.foot.y) }
        track.scale(rig) { $0.foot.height / 200 }
        track.position(body) { CGPoint(x: -65, y: 35 + $0.bodyLift) }
        track.spin(body) { $0.tilt }
        track.position(cargo) { CGPoint(x: 110, y: 38 + $0.loadLift) }
        track.spin(cargo) { $0.sway }
        track.opacity(cargo) { $0.loadOpacity }
        track.opacity(vent) { $0.steam }
        for (i, cloud) in clouds.enumerated() { track.steam(cloud, ordinal: i, tick: tick) }
        track.spin(wheel) { $0.spin }
        track.position(back) { CGPoint(x: 65 + 13*$0.broken, y: 35*$0.skew) }
        track.flatten(back) { $0.skew }
        track.spin(tire) { $0.spin - 0.42*$0.broken }
        track.position(key) { $0.pin }
        track.spin(key) { $0.angle }
        track.opacity(key) { $0.pinOpacity }
        track.opacity(pennant) { $0.broken }
        track.opacity(flash) { $0.flare }
    }
}
