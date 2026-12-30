import AppKit
import Metal
import QuartzCore

/// Test-only compositor. Freeze the parent clock so decoding, copying
/// and encoding can take any amount of wall time between exact frames.
@MainActor final class ReviewTarget {
    private let texture: MTLTexture
    private let queue: MTLCommandQueue
    private let renderer: CARenderer
    let root = CALayer(), movie = CALayer()
    private var street: CALayer?
    private(set) var still: CGImage?
    let width, height: Int
    let color = CGColorSpace(name: CGColorSpace.sRGB)!
    private let bitmap = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue

    init(panel: StreetPanel, width: Int, height: Int) {
        self.width = width
        self.height = height
        let device = MTLCreateSystemDefaultDevice()!
        queue = device.makeCommandQueue()!
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm,
            width: width, height: height, mipmapped: false)
        descriptor.storageMode = .shared
        descriptor.usage = [.renderTarget, .shaderRead, .shaderWrite]
        texture = device.makeTexture(descriptor: descriptor)!
        renderer = CARenderer(mtlTexture: texture, options: [
            kCARendererMetalCommandQueue: queue, kCARendererColorSpace: color
        ])
        root.anchorPoint = .zero
        root.bounds = CGRect(x: 0, y: 0, width: width, height: height)
        root.masksToBounds = true
        root.speed = 0
        root.timeOffset = 50
        renderer.bounds = root.bounds
        renderer.layer = root
        movie.frame = StreetViewport.rect(panel, in: root.bounds)
        movie.contentsGravity = .resizeAspectFill
        root.addSublayer(movie)
    }

    /// FFmpeg supplies only the requested crop. Keep the native coordinate
    /// system of the whole street for all overlaid actors, masks and light.
    func crop(left: Int, top: Int, in poster: CGImage) {
        let guide = CALayer()
        guide.frame = CGRect(x: -left, y: height+top-poster.height, width: poster.width, height: poster.height)
        root.addSublayer(guide)
        street = guide
        movie.frame = root.bounds
        still = poster.cropping(to: CGRect(x: left, y: top, width: width, height: height))
    }

    func draw(tick: Int, background: CGImage, stage: VillageStage, state: VillageState) -> Data {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        root.timeOffset = 50 + Double(tick) / Double(VillageClock.rate)
        movie.contents = background
        stage.place(above: street ?? movie)
        _ = stage.update(state, moving: true)
        CATransaction.commit()
        CATransaction.flush()
        renderer.beginFrame(atTime: CACurrentMediaTime(), timeStamp: nil)
        renderer.addUpdate(root.bounds)
        renderer.render()
        renderer.endFrame()
        let fence = queue.makeCommandBuffer()!
        fence.commit()
        fence.waitUntilCompleted()
        precondition(fence.status == .completed)
        var pixels = Data(count: width * height * 4)
        pixels.withUnsafeMutableBytes {
            texture.getBytes($0.baseAddress!, bytesPerRow: width * 4,
                             from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        }
        // Metal rows start at the bottom of this unflipped CA scene.
        pixels.withUnsafeMutableBytes { bytes in
            let stride = width * 4
            var scratch = [UInt8](repeating: 0, count: stride)
            for i in 0..<(height/2) {
                let a = bytes.baseAddress! + i*stride, b = bytes.baseAddress! + (height-1-i)*stride
                memcpy(&scratch, a, stride)
                memcpy(a, b, stride)
                memcpy(b, scratch, stride)
            }
        }
        return pixels
    }

    func save(_ pixels: Data, at url: URL) {
        let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
            bytesPerRow: width * 4, space: color, bitmapInfo: CGBitmapInfo(rawValue: bitmap),
            provider: CGDataProvider(data: pixels as CFData)!, decode: nil, shouldInterpolate: false,
            intent: .defaultIntent)!
        let export = CGImageDestinationCreateWithURL(url as CFURL, "public.jpeg" as CFString, 1, nil)!
        CGImageDestinationAddImage(export, image, [kCGImageDestinationLossyCompressionQuality: 0.96] as CFDictionary)
        precondition(CGImageDestinationFinalize(export))
    }
}
