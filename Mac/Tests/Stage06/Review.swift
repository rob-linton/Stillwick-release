import AppKit

/// Render with the shipping motion pages and clocks, in a private village.
/// The optional pipe consumes and emits raw BGRA at 30 fps.
@main @MainActor
struct NeighbourReview {
    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let panel = StreetPanel(rawValue: args[2])!
        let first = Int(args[3])!, count = Int(args[4])!
        let still = count == 1
        let district: District = [.east, .west]
        var state = VillageState(seed: 71, streets: district)
        state.advance(first, streets: district)
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let stage = VillageStage(panel: panel, images: images)
        let library = images.motion!
        let url = bundle.url(forResource: panel.poster, withExtension: "jpg")!
        let poster = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL, nil)!, 0, nil)!
        let w = still ? poster.width : 1920, h = still ? poster.height : 1080
        let target = ReviewTarget(panel: panel, width: w, height: h)
        let sourceW = panel == .market ? 1920 : 2580
        let sourceH = panel == .market ? 1202 : 1080
        let input = FileHandle.standardInput, output = FileHandle.standardOutput
        let flags = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        for _ in 0..<count {
            library.update(state, panels: [panel]) {}
            for _ in 0..<3000 {
                if library.prepared { break }
                try await Task.sleep(for: .milliseconds(1))
            }
            precondition(library.prepared)
            try autoreleasepool {
                let frame: CGImage
                if still { frame = poster }
                else {
                    let size = sourceW*sourceH*4
                    var data = Data()
                    while data.count < size {
                        let part = input.readData(ofLength: size-data.count)
                        precondition(!part.isEmpty)
                        data.append(part)
                    }
                    frame = CGImage(width: sourceW, height: sourceH, bitsPerComponent: 8, bitsPerPixel: 32,
                        bytesPerRow: sourceW*4, space: target.color, bitmapInfo: CGBitmapInfo(rawValue: flags),
                        provider: CGDataProvider(data: data as CFData)!, decode: nil,
                        shouldInterpolate: false, intent: .defaultIntent)!
                }
                let pixels = target.draw(tick: state.elapsed, background: frame, stage: stage, state: state)
                if still { target.save(pixels, at: URL(fileURLWithPath: args[5])) }
                else { try output.write(contentsOf: pixels) }
            }
            state.advance(2, streets: district)
        }
    }
}
