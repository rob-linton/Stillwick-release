import AppKit

/// Build one finite segment on the existing presentation deadline. Sample
/// the same curves at the saved tick when making a still. No timer, no
/// callbacks and no changes of drawing during the compositor's flight.
@MainActor
final class PostalMotion {
    let root = CALayer()
    private struct Track {
        let layer: CALayer
        let path: String
        let rate: Int
        let value: (CGFloat) -> Any
    }
    private var tracks = [Track]()

    func group(_ parent: CALayer, _ x: CGFloat = 0, _ y: CGFloat = 0) -> CALayer {
        let layer = CALayer()
        layer.position = CGPoint(x: x, y: y)
        parent.addSublayer(layer)
        return layer
    }

    @discardableResult
    func stamp(_ parent: CALayer, _ image: CGImage?, _ x: CGFloat, _ y: CGFloat,
               pivot: CGPoint = CGPoint(x: 0.5,y: 0.5), size: CGSize? = nil) -> CALayer {
        let layer = group(parent,x,y)
        guard let image else { return layer }
        layer.bounds = CGRect(origin: .zero, size: size ?? CGSize(width: image.width/2, height: image.height/2))
        layer.anchorPoint = pivot
        layer.contents = image
        return layer
    }

    func move(_ layer: CALayer, _ key: String, rate: Int = 12,
              _ curve: @escaping (CGFloat) -> CGFloat) {
        tracks.append(Track(layer:layer, path:key, rate:rate, value: { NSNumber(value: Double(curve($0))) }))
    }

    func travel(_ layer: CALayer, _ curve: @escaping (CGFloat) -> CGPoint) {
        tracks.append(Track(layer:layer, path:"position", rate:12, value: { NSValue(point: curve($0)) }))
    }

    func join(tick: Int, moving: Bool) {
        let now = root.convertTime(CACurrentMediaTime(), from:nil)
        let offset = CGFloat(tick) / CGFloat(VillageClock.rate)
        let duration = NeighbourShift.duration / VillageClock.rate
        for track in tracks {
            let layer = track.layer, path = track.path
            layer.removeAnimation(forKey:path)
            layer.setValue(track.value(offset), forKeyPath:path)
            guard moving else { continue }
            let effect = CAKeyframeAnimation(keyPath:path)
            effect.values = (0...duration*track.rate).map { track.value(CGFloat($0) / CGFloat(track.rate)) }
            effect.duration = Double(duration)
            effect.beginTime = now
            effect.timeOffset = Double(offset)
            effect.fillMode = .forwards
            effect.isRemovedOnCompletion = false
            effect.preferredFrameRateRange = .init(minimum:12,maximum:60,preferred:30)
            layer.add(effect,forKey:path)
        }
    }
}
