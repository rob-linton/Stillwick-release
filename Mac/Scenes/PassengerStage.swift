import AppKit

/// A dated passenger service, independent of the postal flights in the
/// paintings. Only the booked street allocates the five small stamps.
@MainActor
final class PassengerStage {
    let stage = CALayer()
    private let panel: StreetPanel
    private var active: PassengerFlight?
    private var last: Int?
    private var rig: PassengerRig?

    init(panel: StreetPanel) {
        self.panel = panel
        stage.name = "Stillwick.Passenger"
        stage.bounds = CGRect(origin: .zero, size: StreetJourney.size(for: panel))
        stage.isHidden = true
        stage.zPosition = 0.35
    }

    func update(_ state: VillageState, moving: Bool) {
        guard let flight = PassengerFlight(state), flight.panel == panel else {
            if rig != nil {
                rig?.carrier.removeFromSuperlayer()
                rig = nil
                last = nil
                active = nil
                stage.isHidden = true
            }
            return
        }
        let tick = state.elapsed - flight.start
        if flight != active {
            rig?.carrier.removeFromSuperlayer()
            let skiff = PassengerRig(flight)
            stage.addSublayer(skiff.carrier)
            stage.isHidden = false
            rig = skiff
            active = flight
        } else if moving, let last, (0...2 * VillageClock.rate).contains(tick - last) {
            self.last = tick
            return
        }
        last = moving ? tick : nil
        rig?.show(flight, tick: tick, moving: moving)
    }
}

@MainActor
private final class PassengerRig {
    let carrier = CALayer()
    private let envelope = CALayer(), swing = CALayer(), dial = CALayer()
    private let pennant = CALayer(), lamp = CALayer()

    init(_ flight: PassengerFlight) {
        func fit(_ layer: CALayer, _ parent: CALayer, _ image: CGImage?, _ x: CGFloat, _ y: CGFloat,
                 pivot: CGPoint = CGPoint(x: 0.5,y: 0.5)) {
            guard let image else { return }
            layer.bounds = CGRect(x: 0, y: 0, width: image.width / 2, height: image.height / 2)
            layer.anchorPoint = pivot
            layer.position = CGPoint(x: x,y: y)
            layer.contents = image
            parent.addSublayer(layer)
        }
        let body = CALayer()
        body.setAffineTransform(CGAffineTransform(scaleX: flight.heading, y: 1))
        carrier.addSublayer(body)
        body.addSublayer(envelope)
        envelope.addSublayer(swing)
        // The silk covers the upper tips of the swaying lines.
        fit(CALayer(), swing, StoryInk.passengerCabin(accent: flight.accent), 0, -49)
        fit(CALayer(), envelope, StoryInk.passengerSilk(), 0, 42)
        let shaft = CALayer()
        shaft.position = CGPoint(x: -69,y: -75)
        shaft.setAffineTransform(CGAffineTransform(scaleX: 0.32, y: 1))
        swing.addSublayer(shaft)
        fit(dial, shaft, StoryInk.propeller(), 0, 0)
        dial.name = "Stillwick.Propeller"
        fit(pennant, swing, StoryInk.windSock(), -56,-42,pivot: CGPoint(x: 1,y: 0.5))
        fit(lamp, swing, StoryInk.pendant(), 28,-94,pivot: CGPoint(x: 0.5,y: 1))
    }

    /// The compositor interpolates between samples. No per-frame callback,
    /// repeated animation or observer is needed. Pause at the exact saved tick.
    func show(_ flight: PassengerFlight, tick: Int, moving: Bool) {
        let current = flight.pose(tick)
        let span = NeighbourShift.duration
        let samples = moving ? stride(from: 0, through: span, by: 5).map(flight.pose) : []
        let begin = carrier.convertTime(CACurrentMediaTime(), from: nil)
        func animate(_ layer: CALayer, _ key: String, _ value: (PassengerFlight.Pose) -> Any) {
            layer.removeAnimation(forKey: key)
            guard moving else { return }
            let animation = CAKeyframeAnimation(keyPath: key)
            animation.beginTime = begin
            animation.duration = Double(span) / Double(VillageClock.rate)
            animation.timeOffset = Double(tick) / Double(VillageClock.rate)
            animation.values = samples.map(value)
            animation.fillMode = .forwards
            animation.isRemovedOnCompletion = false
            animation.preferredFrameRateRange = .init(minimum: 12, maximum: 60, preferred: 30)
            layer.add(animation, forKey: key)
        }
        func turn(_ layer: CALayer, _ angle: KeyPath<PassengerFlight.Pose, CGFloat>) {
            layer.setAffineTransform(CGAffineTransform(rotationAngle: current[keyPath: angle]))
            animate(layer,"transform.rotation.z") { NSNumber(value: Double($0[keyPath: angle])) }
        }
        carrier.position = current.anchor
        carrier.setAffineTransform(CGAffineTransform(scaleX: current.scale, y: current.scale))
        animate(carrier, "position") { NSValue(point: $0.anchor) }
        animate(carrier, "transform.scale") { NSNumber(value: Double($0.scale)) }
        turn(envelope, \.pitch)
        turn(swing, \.sway)
        turn(pennant, \.pennant)
        turn(lamp, \.lamp)
        turn(dial, \.spin)
    }
}
