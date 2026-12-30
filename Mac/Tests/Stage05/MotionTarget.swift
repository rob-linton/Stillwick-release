import AppKit
import Metal
import QuartzCore

/// The test owns a small offscreen target. No desktop or saver window is
/// involved. Draw into a cleared target on every pass, including controls.
@MainActor final class MotionTarget {
    private static let size = 512
    private let texture: MTLTexture
    private let queue: MTLCommandQueue
    private let renderer: CARenderer
    private let root = CALayer()

    init?() {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else { return nil }
        let format = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: Self.size,
                                                             height: Self.size, mipmapped: false)
        format.storageMode = .shared
        format.usage = [.renderTarget, .shaderRead, .shaderWrite]
        guard let texture = device.makeTexture(descriptor: format),
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        self.texture = texture
        self.queue = queue
        renderer = CARenderer(mtlTexture: texture, options: [
            kCARendererMetalCommandQueue: queue, kCARendererColorSpace: space
        ])
        root.bounds = CGRect(x: 0, y: 0, width: Self.size, height: Self.size)
        root.anchorPoint = .zero
        root.masksToBounds = true
        renderer.bounds = root.bounds
        renderer.layer = root
        print("Offscreen GPU", device.name)
    }

    func capture(_ walker: ResidentLayer, frame: Delivery.Frame, scale: CGFloat,
                 _ apply: () -> Void) -> [UInt8] {
        let center = CGPoint(x: frame.x, y: walker.stage.bounds.height - frame.y + frame.size / 2)
        return capture(walker.stage, center: center, scale: scale, apply)
    }

    func capture(_ layer: CALayer, center: CGPoint, scale: CGFloat, _ apply: () -> Void) -> [UInt8] {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if layer.superlayer !== root {
            root.sublayers = nil
            root.addSublayer(layer)
        }
        apply()
        layer.anchorPoint = .zero
        layer.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        layer.position = CGPoint(x: root.bounds.midX - center.x * scale,
                                 y: root.bounds.midY - center.y * scale)
        CATransaction.commit()
        CATransaction.flush()

        // A transparent layer need not overwrite the previous actor. Leaving
        // the target uncleared makes the missing-actor control fail.
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0)
        pass.colorAttachments[0].storeAction = .store
        let reset = queue.makeCommandBuffer()!
        reset.makeRenderCommandEncoder(descriptor: pass)!.endEncoding()
        reset.commit()
        renderer.beginFrame(atTime: CACurrentMediaTime(), timeStamp: nil)
        renderer.addUpdate(root.bounds)
        renderer.render()
        renderer.endFrame()

        // CARenderer submits to this queue. Wait only in this opt-in test.
        let fence = queue.makeCommandBuffer()!
        fence.commit()
        fence.waitUntilCompleted()
        precondition(reset.status == .completed && fence.status == .completed)
        var pixels = [UInt8](repeating: 0, count: Self.size * Self.size * 4)
        pixels.withUnsafeMutableBytes {
            texture.getBytes($0.baseAddress!, bytesPerRow: Self.size * 4,
                             from: MTLRegionMake2D(0, 0, Self.size, Self.size), mipmapLevel: 0)
        }
        return pixels
    }
}
