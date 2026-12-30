import AppKit
import ImageIO

@main
@MainActor
struct DayTests {
    static func main() throws {
        let output = CommandLine.arguments.dropFirst().first.map { URL(fileURLWithPath: $0) }
        if let output {
            try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        }
        for panel in StreetPanel.allCases {
            autoreleasepool {
                let lighting = DayStage(panel: panel)
                let layers = lighting.stage.sublayers!
                let sky = layers.first as! CAGradientLayer
                precondition(sky.frame.size == StreetJourney.size(for: panel))
                precondition(layers.count < 150)
                func moving() -> Int {
                    layers.reduce(0) { $0 + ($1.animationKeys()?.count ?? 0) }
                }
                let night = (21 - 6) * 1800 + 23
                lighting.update(ticks: night, moving: true)
                precondition(moving() > 0 && !sky.isHidden)
                lighting.update(ticks: night, moving: false)
                precondition(moving() == 0)
                let still = layers.map { ($0.isHidden, $0.position, $0.opacity) }
                let resumed = DayStage(panel: panel)
                resumed.update(ticks: night, moving: true)
                resumed.update(ticks: night, moving: false)
                for (layer, pose) in zip(resumed.stage.sublayers!, still) {
                    precondition(layer.isHidden == pose.0)
                    if !layer.isHidden { precondition(pose == (false, layer.position, layer.opacity)) }
                }

                var bytes = 0, images = Set<ObjectIdentifier>()
                for minute in stride(from: 0, to: 1440, by: 10) {
                    lighting.update(ticks: minute * 30, moving: false)
                    for layer in layers.dropFirst() {
                        if layer.isHidden {
                            precondition(layer.contents == nil)
                        } else {
                            let image = layer.contents as! CGImage
                            if images.insert(ObjectIdentifier(image)).inserted {
                                bytes += image.height * image.bytesPerRow
                            }
                        }
                    }
                    precondition(moving() == 0)
                }
                precondition((1...1024 * 1024).contains(bytes))
                lighting.update(ticks: 0, moving: true)
                precondition(moving() > 0 && !sky.isHidden)
                lighting.update(ticks: 60, moving: true)
                precondition(sky.animation(forKey: "colors") != nil)
                lighting.update(ticks: 60, moving: false)
                precondition(moving() == 0)
                lighting.update(ticks: night, moving: true)
                lighting.update(ticks: 6 * 1800, moving: true)
                precondition(lighting.stage.isHidden && sky.colors == nil)
                precondition(layers.allSatisfy { $0.isHidden && $0.contents == nil } && moving() == 0)
                let detached = autoreleasepool { () -> CALayer in
                    let dismissed = DayStage(panel: panel)
                    dismissed.update(ticks: night, moving: true)
                    return dismissed.stage
                }
                precondition(detached.sublayers!.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
                precondition(DayHours.room(1).light(at: 1065) > DayHours.room(4).light(at: 1065))
                print(panel.rawValue, "light and rest passed,", bytes, "bytes of shared light stamps")
                if let output { preview(panel, lighting: lighting, directory: output) }
            }
        }
    }

    /// Pass a destination folder to capture full-size stills from the same
    /// native layers used over the movies. No window, player or live village.
    private static func preview(_ panel: StreetPanel, lighting: DayStage, directory: URL) {
        let file = URL(fileURLWithPath: "Motion/\(panel.poster).jpg")
        let source = CGImageSourceCreateWithURL(file as CFURL, nil)!
        let poster = CGImageSourceCreateImageAtIndex(source, 0, nil)!
        let w = poster.width, h = poster.height
        let bounds = lighting.stage.bounds
        let scale = CGFloat(w) / bounds.width
        precondition(CGFloat(h) == bounds.height * scale)
        let samples = [("Dawn", 360), ("Noon", 720), ("Dusk", 1098), ("Night", 1221), ("Late", 80)]
        for (name, minute) in samples {
            autoreleasepool {
                let frame = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                frame.scaleBy(x: scale, y: scale)
                frame.draw(poster, in: bounds)
                lighting.update(ticks: ((minute + 1080) % 1440) * 30, moving: false)
                lighting.stage.render(in: frame)
                let url = directory.appendingPathComponent("\(panel.rawValue)-\(name).jpg")
                let export = CGImageDestinationCreateWithURL(url as CFURL, "public.jpeg" as CFString, 1, nil)!
                CGImageDestinationAddImage(export, frame.makeImage()!,
                                            [kCGImageDestinationLossyCompressionQuality: 0.94] as CFDictionary)
                precondition(CGImageDestinationFinalize(export))
            }
        }
    }
}
