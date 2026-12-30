import CoreGraphics

/// A frame is a pure function of the booked movement and the admitted
/// tick. Resuming halfway through a repair never replays an impact.
struct CartMotion {
    let foot: Pavement
    let spin, skew, bodyLift, tilt, loadLift, sway, loadOpacity: CGFloat
    let broken, pinOpacity, flare, steam: CGFloat
    let pin: CGPoint
    let angle: CGFloat

    static let strikes = [750, 820, 900]

    init(_ road: CartRoad, at tick: Int) {
        func ramp(_ a: Int, _ b: Int) -> CGFloat {
            let u = min(1, max(0, CGFloat(tick - a) / CGFloat(b - a)))
            return u*u*(3 - 2*u)
        }
        let run = road.run, receiving = road.leg == .counter
        let unloading = receiving && (run.action == .haul || run.action == .resume)
        let gate = road.ground(at: tick), spin = road.spin(at: gate)
        foot = gate
        self.spin = spin
        let progress: CGFloat
        switch run.action {
        case .breakdown:
            progress = ramp(884, 924)
            steam = 1 - ramp(865, 918)
        case .forge, .wait:
            progress = 1
            steam = 0
        case .fit:
            progress = 1 - ramp(629, 706)
            steam = 0
        case .resume:
            progress = 0
            steam = ramp(743, 882)
        case .haul:
            progress = 0
            steam = 1
        }
        broken = progress
        let rattle = run.action == .breakdown ? sin(CGFloat(tick-886)*0.14) * (ramp(657, 835)-ramp(884, 933)) : 0
        let impact = run.action == .breakdown ?
            sin(CGFloat(tick-896)*0.14) * (ramp(876, 896)-ramp(918, 999)) : 0
        skew = (1 - 0.22*progress) + 0.081*rattle
        // A leaf spring takes the initial bump. The loose load follows
        // a few ticks later, oscillating at a lower frequency.
        let velocity = min(1, abs(spin)*0.88)
        bodyLift = (sin(spin*3.4) + sin(spin*5.9)*0.35)*velocity*0.93 - impact*2.5
        tilt = -progress*0.091 + 0.011*velocity*sin(spin*2.7) - 0.028*impact
        let lift = unloading ? ramp(844, 909) : 0
        loadLift = 17*lift + sin(spin*3.4+1.2)*velocity*1.19 - impact*3
        sway = 0.025*velocity*sin(spin*2.2+1.5) + 0.041*impact
        loadOpacity = road.leg == .departure ? 0 : unloading ? 1 - ramp(885, 916) : 1

        switch run.action {
        case .breakdown:
            // A short hop, one bounce and a final roll on the paving.
            let u = min(1, max(0, CGFloat(tick-876)/48))
            let v = min(1, max(0, CGFloat(tick-924)/23))
            pin = CGPoint(x: 65 + 53*u + 17*v, y: 35 - 28*u + 77*u*(1-u) + 26*v*(1-v))
            angle = spin - (u*6.5 + v*1.4)
            pinOpacity = 1
        case .forge, .wait:
            pin = CGPoint(x: 135, y: 7)
            angle = -7.9
            pinOpacity = 1
        case .fit:
            let park = ramp(625, 703)
            pin = CGPoint(x: 135 - 70*park, y: 7 + 28*park)
            angle = -7.9 * (1-park)
            pinOpacity = 1-ramp(583, 625)+ramp(710, 742)
        case .haul, .resume:
            pin = CGPoint(x: 65, y: 35)
            angle = spin
            pinOpacity = 1
        }
        flare = run.action == .fit ? Self.strikes.reduce(CGFloat(0)) { value, strike in
            value + ramp(strike-3, strike) - ramp(strike, strike+11)
        } : 0
    }
}
