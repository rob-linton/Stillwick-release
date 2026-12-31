import AppKit
import ImageIO

/// Replay only measured packets, using the same dial layers as the saver.
/// A hidden window supplies a presentation tree. It never goes on screen.
@MainActor
enum GalleryDial {
    static func render(_ run: GalleryRecording, in folder: URL, movie: Bool) throws {
        let readings = run.gpuPackets.compactMap { AIReading(performanceFields: $0.split(separator: ".")[...]) }
        guard run.village.valid, readings.count == run.gpuPackets.count, (2...128).contains(readings.count),
              readings.last?.microseconds == run.microseconds, readings.last?.futures == run.futures,
              readings.contains(where: { $0.gpu != nil }) else { throw GalleryError("Missing or invalid GPU readings.") }
        let times: [Double]
        if let offsets = run.seconds {
            guard offsets.count == readings.count, offsets.first! >= 0, offsets.last! <= 15,
                  zip(offsets, offsets.dropFirst()).allSatisfy({ $0 <= $1 }) else {
                throw GalleryError("Invalid relay packet times.")
            }
            times = offsets.map { $0 - offsets[0] }
        } else {
            // The Stage 14 test records an initial idle reading and a
            // search start, but no timestamps for intervening packets.
            let intervals = max(1, readings.count - 2)
            let frames = max(1, (Double(run.microseconds ?? 0) * 30 / 1_000_000 / Double(intervals)).rounded())
            times = readings.indices.map { Double($0) * frames / 30 }
            print("Untimed recording. Replay uses", Int(frames), "frames per packet at 30 fps.")
        }

        NSApplication.shared.setActivationPolicy(.prohibited)
        let bounds = CGRect(x: 0, y: 0, width: 1024, height: 768)
        let window = NSWindow(contentRect: bounds, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        defer { window.close() }
        let view = NSView(frame: bounds)
        let parent = CALayer()
        parent.speed = 0
        parent.timeOffset = 1
        view.layer = parent
        view.wantsLayer = true
        window.contentView = view
        window.displayIfNeeded()
        let meter = FeedPerformance()
        defer { meter.remove() }
        func advance(_ seconds: Double) {
            parent.timeOffset = 1 + seconds
            CATransaction.flush()
        }
        var index = 0
        let end = Int(ceil(times.last! * 30)) + 42
        for frame in 0..<end {
            let seconds = Double(frame) / 30
            while index < readings.count, times[index] <= seconds {
                advance(times[index])
                meter.update(readings[index], besideScroll: false, on: parent)
                CATransaction.flush()
                index += 1
            }
            if frame == end - 1 || movie {
                advance(seconds)
                guard let layer = parent.presentation()?.sublayers?.first else {
                    throw GalleryError("The offscreen Core Animation surface was unavailable.")
                }
                if frame == end - 1 { try save(layer, folder.appendingPathComponent("Meter.png")) }
                if movie { try save(layer, folder.appendingPathComponent(String(format: "Frames/%04d.png", frame))) }
            }
        }
        print(readings.count, "measured packets. Reduce Motion", NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
    }

    private static func save(_ layer: CALayer, _ file: URL) throws {
        guard let canvas = CGContext(data: nil, width: 2 * Int(layer.bounds.width), height: 2 * Int(layer.bounds.height),
                  bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue),
              let writer = CGImageDestinationCreateWithURL(file as CFURL, "public.png" as CFString, 1, nil) else {
            throw GalleryError("Cannot create the meter preview.")
        }
        canvas.scaleBy(x: 2, y: 2)
        canvas.setFillColor(red: 0.015, green: 0.04, blue: 0.09, alpha: 1)
        canvas.fill(layer.bounds)
        layer.render(in: canvas)
        guard let image = canvas.makeImage() else { throw GalleryError("The dial did not render.") }
        CGImageDestinationAddImage(writer, image, nil)
        guard CGImageDestinationFinalize(writer) else { throw GalleryError("Cannot save the meter preview.") }
    }
}
