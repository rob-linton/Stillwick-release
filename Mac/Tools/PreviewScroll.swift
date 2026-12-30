import AppKit
import ImageIO
import UniformTypeIdentifiers

/// Compare the real scroll with the saver's aspect-filled poster offscreen.
/// The output dimensions are pixels. No window, village clock or player runs.
@main @MainActor
enum PreviewScroll {
    static func main() {
        let args = CommandLine.arguments
        guard args.count == 6, let width = Int(args[3]), let height = Int(args[4]),
              (1...16384).contains(width), (1...16384).contains(height),
              args[2].lowercased().hasSuffix(".png") else {
            fail("Usage: PreviewScroll poster.jpg result.png width height Stillwick.saver")
        }
        let input = URL(fileURLWithPath: args[1])
        let output = URL(fileURLWithPath: args[2])
        guard let source = CGImageSourceCreateWithURL(input as CFURL, nil),
              let poster = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            fail("Cannot load \(input.path)")
        }
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let canvas = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: space,
                                     bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            fail("Cannot allocate a \(width) × \(height) canvas")
        }
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        let scale = max(bounds.width / CGFloat(poster.width), bounds.height / CGFloat(poster.height))
        let w = CGFloat(poster.width) * scale, h = CGFloat(poster.height) * scale
        canvas.interpolationQuality = .high
        canvas.draw(poster, in: CGRect(x: bounds.midX - w / 2, y: bounds.midY - h / 2, width: w, height: h))
        guard let bundle = Bundle(path: args[5]), let scroll = VillageScroll.image(in: bundle) else {
            fail("Cannot load the scroll from \(args[5])")
        }
        canvas.draw(scroll, in: VillageScroll.frame(in: bounds))

        guard let image = canvas.makeImage(),
              let file = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil)
        else { fail("Cannot create \(output.path)") }
        CGImageDestinationAddImage(file, image, nil)
        guard CGImageDestinationFinalize(file) else { fail("Cannot write \(output.path)") }
    }

    private static func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(1)
    }
}
