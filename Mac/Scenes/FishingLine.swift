import CoreGraphics

/// Each hand position travels with its drawing (including reused cells).
struct FishingGrip: Decodable {
    let x, y, angle: CGFloat

    /// A few degrees of wrist rotation can move the tip half a face
    /// between drawings. Interpolate just that rotation, keeping both
    /// hand positions locked to the actual cel.
    static func sample(_ cue: NeighbourCue, at tick: Int, cells: [Int], grips: [Self]) -> Self {
        let index = cue.frame(at: tick).index % cells.count
        let pose = grips[cells[index]]
        guard cue.clip != "watch", index+1 < cells.count else { return pose }
        let offset = tick - cue.start
        let phase = cue.clip == "haul" ? FishingTrip.haulPhase(offset) : CGFloat(offset)*24/CGFloat(VillageClock.rate)
        let next = grips[cells[index+1]]
        let angle = pose.angle + (next.angle - pose.angle) * (phase - CGFloat(index))
        return Self(x: pose.x, y: pose.y, angle: angle)
    }

    static func valid(_ grips: [Self]?, clips: [String: SpriteBook.Clip]) -> Bool {
        guard let grips else { return false }
        return clips.values.allSatisfy { clip in
            clip.cells.count == 48 && clip.fps == 24 && clip.cells.allSatisfy { grips.indices.contains($0) }
        } && grips.allSatisfy { abs($0.x) < 56 && (0...208).contains($0.y) && abs($0.angle) < .pi }
    }
}

private extension CGPoint {
    static func + (p: Self, q: Self) -> Self { .init(x: p.x + q.x, y: p.y + q.y) }
    static func * (p: Self, s: CGFloat) -> Self { .init(x: p.x * s, y: p.y * s) }
    func toward(_ p: Self, _ s: CGFloat) -> Self { self * (1-s) + p * s }
}

/// In sole-relative, y-up drawing units. The line hangs from the flexible
/// end of the pole. Only the place where it meets water belongs to a street.
struct FishingLine {
    let butt, control, tip: CGPoint
    let eye, sag, hook: CGPoint
    let water: CGPoint
    let lineAlpha, fishAlpha, swing, ring, tilt, wake: CGFloat

    init(_ cue: NeighbourCue, tick: Int, grip: FishingGrip) {
        func ease(_ n: CGFloat, _ start: CGFloat, _ end: CGFloat) -> CGFloat {
            let u = min(1, max(0, (n-start)/(end-start)))
            return u*u*(3-2*u)
        }
        let visit = cue.booking
        let bank = visit.target
        let unit = bank.height * visit.scale / 200
        let t = CGFloat(tick - visit.shift.start - NeighbourShift.midpoint)
        let c = cue.clip == "cast" ? CGFloat(tick-cue.start)*24/CGFloat(VillageClock.rate) : 48
        let landing = visit.fishing == .landing
        let extend = ease(c, 0, 12) * (1-ease(t, 125, 155))
        let point = CGPoint(x: grip.x, y: grip.y)
        let axis = CGPoint(x: cos(grip.angle), y: sin(grip.angle))
        let length = 52 + 196 * extend
        // The fine tip lags the wrist, rebounds after the throw, and
        // takes the weight of the catch until the line is wound in.
        let kick = 0.36 * ease(c, 21, 27) - 0.55 * ease(c, 27, 34) + 0.19 * ease(c, 34, 43)
        let load = ease(t, -18, 13) * (1-ease(t, 18, 83))
        let bend = grip.angle + kick - extend * (0.13 + (landing ? 0.56 : 0.22)*load)
        butt = point + axis * 14
        control = point + axis * (0.48 * length)
        tip = control + CGPoint(x: cos(bend), y: sin(bend)) * (0.52 * length)

        // Follow each painted reach's current. Hold the point of contact
        // after the strike so the rings stay behind as the fish swings up.
        let target, drift: CGPoint
        switch visit.site.lane.panel {
        case .east:   target = .init(x: 2005, y: 1170); drift = .init(x: 35, y: 2)
        case .west:   target = .init(x: 2610, y: 1155); drift = .init(x: -27, y: 5)
        case .market: target = .init(x: 1050, y: 779); drift = .init(x: 6, y: 12)
        }
        let current = min(0.5, max(-0.5, 0.5 + t / 360))
        let reach = target + drift * current
        water = CGPoint(x: (reach.x-bank.x)/unit, y: (bank.y-reach.y)/unit)
        let dip = landing ? ease(t, -29, -12) * (1-ease(t, -9, 4)) : 0
        let bob = 1.8*sin(t*0.091) + 0.9*sin(t*0.16) - 12*dip
        tilt = -0.48 * sin(.pi*ease(c, 20, 37)) + 0.08*sin(0.12*t) - 0.28*dip
        wake = ease(c, 40, 43) * (1-ease(t, 1, 14)) * (0.59 + 0.21*sin(t*0.16))
        let flying = ease(c, 28, 41)
        let trail = CGPoint(x: -70 * ease(c, 15, 27), y: -37 - 25*ease(c, 10, 20))
        let cast = (tip + trail).toward(water + CGPoint(x: 0, y: 18 + bob), flying)
                   + CGPoint(x: 52, y: 71) * (4*flying*(1-flying))

        // Lift out of the river, swing past the tip and draw in under
        // the free sleeve. The catch stays hidden on an exploratory cast.
        let lift = ease(t, 0, 34), reel = ease(t, 30, 115)
        let arc = CGPoint(x: 159 + 35*cos((t-24)*0.069), y: 193 + 16*sin(t*0.076))
        let landed = arc.toward(CGPoint(x: 17, y: 95), reel)
        eye = cast.toward(landed + CGPoint(x: 0, y: 33), lift)
        hook = eye + CGPoint(x: 0, y: -33 * ease(t, 1, 14))
        sag = tip.toward(eye, 0.5) + CGPoint(x: 9, y: -38) * (1-load)
        lineAlpha = ease(c, 3, 11) * (1-ease(t, 99, 124))
        fishAlpha = landing ? (1-ease(t, 93, 113)) * ease(t, 0, 12) : 0
        swing = 0.42*sin(t*0.33) + 0.35*sin(t*0.11)
        // Carry the cast ripple across the boundary to the watch clip.
        let entry = cue.clip == "cast" ? CGFloat(tick - cue.start) - 103 :
                    cue.clip == "watch" ? CGFloat(tick - cue.start) + 17 : 100
        ring = min(1, max(0, (t < -16 ? entry : t+16) / 74))
    }
}

extension FishingLine {
    var bamboo: CGPath {
        let path = CGMutablePath()
        path.move(to: butt)
        path.addQuadCurve(to: tip, control: control)
        return path
    }

    var silk: CGPath {
        let path = CGMutablePath()
        path.move(to: tip)
        path.addQuadCurve(to: eye, control: sag)
        path.addLine(to: hook)
        return path
    }
}
