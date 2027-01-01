import AppKit

/// Everything is in the table's coordinates. The same pose is sampled
/// for a held street, a resumed hand gesture or a short compositor track.
@MainActor final class EncounterInstrument {
    let stage = CALayer()
    private var beam: CALayer?, left: CALayer?, right: CALayer?, lens: CALayer?

    init(_ detail: AssemblyEncounter, policy: CouncilPolicy?) {
        func stamp(_ name: String, _ image: CGImage?, _ size: CGSize, anchor: CGFloat = 0) -> CALayer {
            let layer = CALayer()
            layer.name = "Stillwick." + name
            layer.anchorPoint = CGPoint(x: 0.5, y: anchor)
            layer.bounds = CGRect(origin: .zero, size: size)
            layer.contents = image
            stage.addSublayer(layer)
            return layer
        }
        switch detail.kind {
        case .debate:
            _ = stamp("Balance", EncounterBalance.column(), EncounterBalance.base)
            left = stamp("LeftPan", EncounterBalance.pan(left: true), EncounterBalance.tray, anchor: 1)
            right = stamp("RightPan", EncounterBalance.pan(left: false), EncounterBalance.tray, anchor: 1)
            beam = stamp("Beam", EncounterBalance.crossbar(), EncounterBalance.beam, anchor: 0.5)
            beam?.position = CGPoint(x: 0, y: EncounterBalance.pivot)
        case .evidence:
            _ = stamp("Records", EncounterRecords.volume(policy), EncounterRecords.book)
            lens = stamp("Glass", EncounterRecords.lens(), EncounterRecords.glass, anchor: 0.5)
        case .lesson, .amendment: break
        }
    }

    func clear() {
        stage.removeFromSuperlayer()
        for layer in stage.sublayers ?? [] {
            layer.removeAllAnimations()
            layer.contents = nil
        }
    }

    /// Ease into each hand at full reach and return to level. There is
    /// no vote tally in this motion. The beam follows the speakers.
    nonisolated static func pressure(_ tick: Int) -> CGFloat {
        func smooth(_ t: Int) -> CGFloat {
            let x = CGFloat(min(36, max(0,t))) / 36
            return x*x*(3 - 2*x)
        }
        return smooth(tick-774) - smooth(tick-868) - smooth(tick-895) + smooth(tick-993)
    }

    func show(at point: CGPoint, scale: CGFloat, facing: CGFloat, offset: Int, moving: Bool) {
        stage.position = point
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        stage.sublayers?.forEach { $0.removeAllAnimations() }
        let now = CACurrentMediaTime(), first = 774, end = 1029
        func play(_ layer: CALayer, key: String, sample: (Int) -> Any) {
            guard moving && offset < end else { return }
            let path = CAKeyframeAnimation(keyPath: key)
            path.values = stride(from: first, through: end, by: 3).map(sample)
            let rate = Double(VillageClock.rate)
            path.beginTime = layer.convertTime(now, from: nil) + Double(max(0, first-offset))/rate
            path.timeOffset = Double(max(0, offset-first))/rate
            path.duration = Double(end-first)/rate
            path.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
            path.isRemovedOnCompletion = false
            path.fillMode = .forwards
            layer.add(path, forKey: key)
        }
        if let lens {
            func position(_ t: Int) -> CGPoint {
                let u = Self.pressure(t)
                return CGPoint(x: 17 * facing * u, y: 34 - 3*u*u)
            }
            lens.position = position(offset)
            play(lens, key: "position") { NSValue(point: position($0)) }
        }
        if let beam, let left, let right {
            func angle(_ t: Int) -> CGFloat { -0.17 * facing * Self.pressure(t) }
            beam.setAffineTransform(CGAffineTransform(rotationAngle: angle(offset)))
            play(beam, key: "transform.rotation.z") { t in NSNumber(value: Double(angle(t))) }
            for tray in [left,right] {
                let x = tray === left ? -EncounterBalance.span : EncounterBalance.span
                func position(_ t: Int) -> CGPoint {
                    CGPoint(x: x*cos(angle(t)), y: EncounterBalance.pivot + x*sin(angle(t)))
                }
                tray.position = position(offset)
                play(tray, key: "position") { NSValue(point: position($0)) }
            }
        }
    }
}
