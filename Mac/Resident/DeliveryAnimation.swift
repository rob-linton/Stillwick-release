import AppKit
import QuartzCore

/// The drawing starts at the top of the market. AppKit starts at the bottom.
extension Delivery.Pose {
    var position: CGPoint { CGPoint(x: x, y: Delivery.market.height - y) }
}

extension Delivery.Sheet {
    var anchor: CGPoint { CGPoint(x: pivot / width, y: 1 - foot / height) }

    func bounds(size: CGFloat) -> CGRect {
        CGRect(x: 0, y: 0, width: width * size / 160, height: height * size / 160)
    }

    func rect(_ index: Int) -> CGRect {
        let w = 1 / CGFloat(columns), h = 1 / CGFloat(rows)
        return CGRect(x: CGFloat(index % columns) * w, y: CGFloat(rows - 1 - index / columns) * h,
                      width: w, height: h)
    }
}

extension Delivery {
    static let market = CGSize(width: 1584, height: 992)

    // Track the same anatomical leg through a turn. Interpolating from a
    // near shoe to a far one would briefly pull both feet together.
    func track(_ part: KeyPath<Frame, Pose>, at frame: Frame) -> Pose {
        if frame.facing < 0 {
            if part == \.far { return frame.near }
            if part == \.near { return frame.far }
        }
        return frame[keyPath: part]
    }

    /// A planted shoe has identical position keys throughout the step. The
    /// torso can continue moving independently, with no Swift frame callbacks.
    func walking(_ part: KeyPath<Frame, Pose>, on sheet: Sheet,
                 segment: [Frame]? = nil, height: CGFloat = 992,
                 rectangles: [Int: CGRect]? = nil) -> CAAnimationGroup {
        let frames = segment ?? self.frames
        let duration = Double(frames.count) / Double(fps)
        let poses = frames.map { track(part, at: $0) }
        let loop = poses + [segment == nil ? poses[0] : poses[poses.count - 1]]
        func keys(_ property: String, _ values: [Any], discrete: Bool = false) -> CAKeyframeAnimation {
            let animation = CAKeyframeAnimation(keyPath: property)
            animation.duration = duration
            animation.values = values
            animation.calculationMode = discrete ? .discrete : .linear
            return animation
        }
        let group = CAAnimationGroup()
        group.duration = duration
        let left = NSValue(caTransform3D: CATransform3DMakeScale(-1, 1, 1))
        let right = NSValue(caTransform3D: CATransform3DIdentity)
        var keysToPlay = [
            keys("position", loop.map { NSValue(point: CGPoint(x: $0.x, y: height - $0.y)) }),
            keys("bounds", loop.map { NSValue(rect: sheet.bounds(size: $0.size)) }),
            keys("contentsRect", poses.map { NSValue(rect: rectangles?[$0.cell] ?? sheet.rect($0.cell)) }, discrete: true),
            keys("transform", poses.map { $0.facing < 0 ? left : right }, discrete: true)
        ]
        if part == \.far {
            keysToPlay.append(keys("zPosition", frames.map { $0.facing < 0 ? 0.5 : 0.0 }, discrete: true))
        }
        let alignedLeg = segment != nil && (part == \.near || part == \.far)
            && poses.contains { ($0.angle ?? 0) != 0 }
        if part == \.head || part == \.hair || alignedLeg {
            // Canvas rotates before mirroring in a downward Y axis. Hair
            // is authored in screen space so its facing stays positive.
            let pitch = keys("transform.rotation.z", loop.map { -$0.facing * ($0.angle ?? 0) })
            pitch.isAdditive = true
            keysToPlay.append(pitch)
        }
        group.animations = keysToPlay
        return group
    }

    func bread() -> CAKeyframeAnimation {
        let animation = CAKeyframeAnimation(keyPath: "opacity")
        animation.values = [0, 0, 1, 1, 0, 0]
        animation.keyTimes = [0, tray.arrives - 1 / Double(fps), tray.arrives,
                              tray.clears - 0.5, tray.clears, duration].map { NSNumber(value: $0 / duration) }
        return animation
    }

    /// The same rail passes behind the apprentice on the towpath, then in
    /// front when she reaches the bridge. Change depth only at the two turns.
    func occlusion(_ art: DeliveryArt) -> CAKeyframeAnimation {
        let animation = CAKeyframeAnimation(keyPath: "contents")
        animation.values = [art.mask, art.bridgeMask, art.mask]
        // Discrete timing needs both endpoints of every interval. Without the
        // last boundary AppKit keeps the bridge rail through the return trip.
        animation.keyTimes = [0, bridge.enter, bridge.leave, duration].map { NSNumber(value: $0 / duration) }
        animation.calculationMode = .discrete
        return animation
    }
}
