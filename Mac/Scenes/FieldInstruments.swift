import AppKit

/// One mechanism per table. All stamps live in table coordinates with
/// an origin just above the map. The venue owns and releases this tray.
@MainActor final class FieldInstruments {
    let stage = CALayer()
    private var tracks: [(CALayer, String, (CALayer, Int) -> Void, (Int) -> NSValue)] = []
    private var facing: CGFloat = 1

    init(_ detail: AssemblyFieldwork, policy: CouncilPolicy?) {
        let subject = detail.subject
        switch detail.kind {
        case .opening:
            stamp("BellStand", HearingBell.stand(subject))
            let bell = stamp("HearingBell", HearingBell.bronze(), pivot: 0.935, y: 67)
            rotate(bell) { t in HearingBell.tilt(t) }
        case .inspection:
            stamp("Transit", FieldTransit.base())
            let tube = stamp("Scope", FieldTransit.tube(), pivot: 0.5, y: 49)
            rotate(tube) { t in FieldTransit.angle(t) }
            stamp("Bearing", FieldTransit.bearing(), pivot: 0.5, y: 49)
        case .archive:
            stamp("Archive", FieldAtlas.openBook(policy))
            let page = stamp("Leaf", FieldAtlas.leaf(subject), pivot: 0, y: 10)
            // Turn a loose page through half a circle around the binding.
            page.anchorPoint.x = 0
            track(page, key: "transform.rotation.y", sample: FieldAtlas.angle) { layer, a in
                layer.transform = CATransform3DMakeRotation(a, 0, 1, 0)
            }
        case .assessment:
            stamp("Assessments", FieldReports.pair(subject))
            let pin = stamp("Marker", FieldReports.marker(), pivot: 0, y: 5)
            slide(pin, from: 20, y: 5)
        case .finding:
            stamp("Finding", FieldChart.frame(subject))
            let a = detail.before ?? 0, b = detail.after ?? 0
            let high = max(a, b)
            for (name, value, x) in [("Earlier", a, -14), ("Later", b, 14)] where value > 0 {
                let bar = stamp(name, FieldChart.column(value, high: high, earlier: x < 0), x: CGFloat(x), y: 19)
                rise(bar, from: x < 0 ? 755 : 836)
            }
            let cursor = stamp("Pointer", FieldChart.pointer(), y: 3)
            slide(cursor, from: 14, y: 3)
        case .correction, .lesson: break
        }
    }

    @discardableResult
    private func stamp(_ name: String, _ image: CGImage?, pivot: CGFloat = 0,
                       x: CGFloat = 0, y: CGFloat = 0) -> CALayer {
        let layer = CALayer()
        layer.name = "Stillwick.Field." + name
        layer.anchorPoint = CGPoint(x: 0.5, y: pivot)
        layer.position = CGPoint(x: x, y: y)
        if let image {
            layer.bounds = CGRect(x: 0, y: 0, width: CGFloat(image.width)/2, height: CGFloat(image.height)/2)
            layer.contents = image
        }
        stage.addSublayer(layer)
        return layer
    }

    private func rotate(_ layer: CALayer, angle: @escaping (Int) -> CGFloat) {
        track(layer, key: "transform.rotation.z", sample: { [weak self] t in
            angle(t) * (self?.facing ?? 1)
        }) { $0.setAffineTransform(CGAffineTransform(rotationAngle: $1)) }
    }

    private func rise(_ layer: CALayer, from t: Int) {
        track(layer, key: "transform.scale.y", sample: { t0 in
            0.001 + 0.999 * FieldInstruments.ease(t0 - t, over: 55)
        }) { $0.setAffineTransform(CGAffineTransform(scaleX: 1, y: $1)) }
    }

    private func slide(_ layer: CALayer, from x: CGFloat, y: CGFloat) {
        track(layer, key: "position.x", sample: { [weak self] t in
            x * EncounterInstrument.pressure(t) * (self?.facing ?? 1)
        }) { $0.position = CGPoint(x: $1, y: y) }
    }

    private func track(_ layer: CALayer, key: String, sample: @escaping (Int) -> CGFloat,
                       apply: @escaping (CALayer, CGFloat) -> Void) {
        tracks.append((layer, key, { plane, t in apply(plane, sample(t)) },
                       { NSNumber(value: Double(sample($0))) }))
    }

    nonisolated static func ease(_ delay: Int, over span: Int) -> CGFloat {
        let t = min(1, max(0, CGFloat(delay) / CGFloat(span)))
        return t*t*(3 - 2*t)
    }

    func clear() {
        stage.removeFromSuperlayer()
        for layer in stage.sublayers ?? [] {
            layer.removeAllAnimations()
            layer.contents = nil
        }
        tracks.removeAll()
    }

    func show(at point: CGPoint, scale: CGFloat, facing: CGFloat, offset: Int, moving: Bool) {
        stage.position = point
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        self.facing = facing
        let now = CACurrentMediaTime(), lo = 747, hi = 1080, rate = Double(VillageClock.rate)
        for (layer, key, apply, sample) in tracks {
            layer.removeAllAnimations()
            apply(layer, offset)
            guard moving && offset < hi else { continue }
            let path = CAKeyframeAnimation(keyPath: key)
            path.values = stride(from: lo, through: hi, by: 3).map(sample)
            path.beginTime = layer.convertTime(now, from: nil) + Double(max(0, lo-offset))/rate
            path.timeOffset = Double(max(0, offset-lo))/rate
            path.duration = Double(hi-lo)/rate
            path.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
            path.fillMode = .forwards
            path.isRemovedOnCompletion = false
            layer.add(path, forKey: key)
        }
    }
}
