import AppKit
import QuartzCore

extension ResidentProbe {
    // Freeze local time and sample each interval, including both sides of
    // every facing reversal, depth change, transfer and the loop boundary.
    static func checkFrames(_ layer: ResidentLayer, _ art: DeliveryArt) {
        let stage = layer.stage, route = art.route, frames = route.frames
        let rate = Double(route.fps), count = frames.count
        let sheets = [route.legs, route.legs, route.body, route.hair, route.heads]
        let textures = [art.steps, art.steps, art.atlas, art.hair, art.head]
        let parts = Array(stage.sublayers!.suffix(sheets.count))
        let start = parts[0].animation(forKey: "walk")!.beginTime
        let tray = stage.sublayers!.first { $0.name == "Stillwick.Loaves" }!
        let markers = [route.bridge.enter, route.bridge.leave, route.tray.arrives, route.tray.clears]
        var samples = 0

        func poses(_ frame: Delivery.Frame) -> [Delivery.Pose] {
            let legs = frame.facing > 0 ? [frame.far, frame.near] : [frame.near, frame.far]
            return legs + [frame.torso, frame.hair, frame.head]
        }

        func sample(_ tick: Int, at t: CGFloat) {
            let elapsed = (Double(tick) + t) / rate
            let offset = elapsed.truncatingRemainder(dividingBy: route.duration)
            let now = frames[tick % count], next = frames[(tick + 1) % count]
            let current = poses(now), future = poses(next)
            let order: [CGFloat] = [now.facing > 0 ? 0 : 0.5, 0, 1, 1.5, 2]
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            stage.speed = 0
            stage.timeOffset = start + elapsed
            CATransaction.commit()
            CATransaction.flush()
            let crossing = (route.bridge.enter..<route.bridge.leave).contains(offset)
            let expected = crossing ? art.bridgeMask : art.mask
            precondition(stage.mask?.presentation()?.contents as AnyObject? === expected)
            let opacity = max(0, min(1, 1 + (offset - route.tray.arrives) * rate, (route.tray.clears - offset) * 2))
            precondition(abs(Double(tray.presentation()!.opacity) - opacity) < 1.0 / 255)

            func mix(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + t * (b - a) }
            for i in parts.indices {
                let view = parts[i].presentation()!, a = current[i], b = future[i], sheet = sheets[i]
                func match(_ actual: CGFloat, _ wanted: CGFloat) {
                    precondition(abs(actual - wanted) < 0.00001, "Frame \(tick) part \(i) got \(actual), expected \(wanted)")
                }
                precondition(view.contents as AnyObject? === textures[i])
                match(view.zPosition, order[i])
                match(view.position.x, mix(a.x, b.x))
                match(view.position.y, 992 - mix(a.y, b.y))
                match(view.bounds.width, sheet.width * mix(a.size, b.size) / 160)
                match(view.bounds.height, sheet.height * mix(a.size, b.size) / 160)
                match(view.anchorPoint.x, sheet.pivot / sheet.width)
                match(view.anchorPoint.y, 1 - sheet.foot / sheet.height)
                let rect = view.contentsRect
                match(rect.minX * CGFloat(sheet.columns), CGFloat(a.cell % sheet.columns))
                match((1 - rect.maxY) * CGFloat(sheet.rows), CGFloat(a.cell / sheet.columns))
                match(rect.width * CGFloat(sheet.columns), 1)
                match(rect.height * CGFloat(sheet.rows), 1)
                // Interpolate pitch in screen space. Mirroring changes discretely.
                let angle = a.facing * mix(a.facing * (a.angle ?? 0), b.facing * (b.angle ?? 0))
                match(view.transform.m11, a.facing * cos(angle))
                match(view.transform.m12, -sin(angle))
                match(view.transform.m21, a.facing * sin(angle))
                match(view.transform.m22, cos(angle))
            }
            samples += 1
        }

        for i in frames.indices {
            autoreleasepool {
                sample(i, at: 0.5)
                let a = frames[i], b = frames[(i + 1) % count]
                if a.facing != b.facing || a.head.facing != b.head.facing || i + 1 == count ||
                    markers.contains(where: { Int(round($0 * rate)) == i + 1 }) {
                    sample(i, at: 63.0 / 64)
                    sample(i + 1, at: 1.0 / 64)
                }
            }
        }
        sample(count, at: 0.5)
        print("Verified", count, "frames at", samples, "times across", parts.count * samples, "sprite checks.")
    }
}
