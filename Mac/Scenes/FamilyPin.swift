import QuartzCore
import AppKit

/// Painted silk and enamel identify the same person as a pupil, in their
/// working clothes and at ceremonies. Never retain a texture book here.
@MainActor
final class FamilyPin {
    let layer = CALayer()
    private var color: Int?

    func clear() {
        guard color != nil else { return }
        layer.removeAllAnimations()
        layer.removeFromSuperlayer()
        layer.contents = nil
        color = nil
    }

    func show(_ appearance: Int?, on body: CALayer, at point: CGPoint, scale: CGFloat) {
        guard let appearance else { clear(); return }
        layer.removeAllAnimations()
        if color != appearance {
            color = appearance
            layer.name = "Stillwick.Ribbon.\(appearance)"
            layer.contents = Self.paint(appearance)
            layer.anchorPoint = CGPoint(x: 0.5, y: 0.7)
            body.addSublayer(layer)
        }
        layer.bounds = CGRect(x: 0, y: 0, width: 11 * scale, height: 17 * scale)
        layer.position = point
    }

    /// The apprentice and smith already animate the body's position and
    /// facing. Copy just its local size changes to follow the collar.
    func workshop(_ owner: Villager?, on body: CALayer, book: Delivery.Sheet,
                  motion: String, moving: Bool, smith: Bool) {
        guard let owner, !body.isHidden else { clear(); return }
        let offset = smith ? CGPoint(x: -4, y: 134) : CGPoint(x: 4, y: 27)
        let fraction = CGPoint(x: (book.pivot+offset.x)/book.width,
                               y: 1-(book.foot-offset.y)/book.height)
        func collar(_ rect: CGRect) -> CGPoint {
            CGPoint(x: fraction.x * rect.width, y: fraction.y * rect.height)
        }
        show(owner.accent, on: body, at: collar(body.bounds),
             scale: body.bounds.height / book.height * (smith ? 1 : 0.73))
        guard moving, let group = body.animation(forKey: motion)?.copy() as? CAAnimationGroup,
              let boxes = group.animations?.compactMap({ $0 as? CAKeyframeAnimation })
                .first(where: { $0.keyPath == "bounds" })?.values as? [NSValue] else { return }
        let positions = CAKeyframeAnimation(keyPath: "position")
        positions.values = boxes.map { NSValue(point: collar($0.rectValue)) }
        positions.duration = group.duration
        group.animations = [positions]
        layer.add(group, forKey: "collar")
    }

    static func paint(_ appearance: Int) -> CGImage? {
        guard let c = CGContext(data: nil, width: 48, height: 75, bitsPerComponent: 8,
              bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: 3, y: 3)
        let palette = [0xba2540, 0x32cbbe, 0xe38020, 0xeb4471, 0x6057b3, 0x3b94ed, 0xb25fcf,
                       0x049ab6, 0xb22657, 0x37a76d, 0xf6859a, 0x2d87c5, 0x536599, 0x9081df,
                       0xdd623e, 0xb83265]
        let dye = palette[appearance % palette.count]
        c.setStrokeColor(DayPalette.color(0x4d2d39))
        c.setFillColor(DayPalette.color(dye))
        c.setLineWidth(1.1)
        c.setLineJoin(.round)
        c.move(to: CGPoint(x: 6, y: 16))
        for p in [(1,3),(6,5),(8,2),(10,8),(14,4),(11,17)] {
            c.addLine(to: CGPoint(x: p.0, y: p.1))
        }
        c.closePath()
        c.drawPath(using: .fillStroke)
        for (d, rgb) in [(14,0x4d2d39),(12,0xffcc56),(9,dye)] {
            c.setFillColor(DayPalette.color(rgb))
            let r = CGFloat(d) / 2
            c.fillEllipse(in: CGRect(x: 8-r, y: 17-r, width: r*2, height: r*2))
        }
        c.setFillColor(DayPalette.color(0xfff8cd))
        c.fillEllipse(in: CGRect(x: 5, y: 18, width: 3, height: 2))
        return c.makeImage()
    }
}
