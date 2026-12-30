import AppKit

/// Render with the shipping motion pages and clocks, in a private village.
/// The optional pipe consumes and emits raw BGRA at 30 fps.
@main @MainActor
struct NeighbourReview {
    static func main() async throws {
        let args = CommandLine.arguments
        if args[1] == "--social-shots" { socialShots(District(rawValue: Int(args[2])!)); return }
        if args[1] == "--shots" { shots(District(rawValue: Int(args[2])!)); return }
        let bundle = Bundle(path: args[1])!
        let panel = StreetPanel(rawValue: args[2])!
        let first = Int(args[3])!, count = Int(args[4])!
        let still = count == 1
        let bank = args.contains("--bank")
        let job = args.firstIndex(of: "--job")
        let district = job.map { District(rawValue: Int(args[$0+1])!) }
            ?? (bank ? District([.market, panel]) : [.east, .west])
        var state = socialVillage(first, district, ranked: args.contains("--ranked"))
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let stage = VillageStage(panel: panel, images: images)
        let library = images.motion!
        let url = bundle.url(forResource: panel.poster, withExtension: "jpg")!
        let poster = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL, nil)!, 0, nil)!
        let w = still || bank ? poster.width : 1920, h = still || bank ? poster.height : 1080
        let target = ReviewTarget(panel: panel, width: job == nil ? w : 960, height: job == nil ? h : 540)
        if let job {
            target.crop(left: Int(args[job+2])!, top: Int(args[job+3])!, in: poster)
        }
        let sourceW = job != nil ? 960 : bank ? w : (panel == .market ? 1920 : 2580)
        let sourceH = job != nil ? 540 : bank ? h : (panel == .market ? 1202 : 1080)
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
                if still { frame = target.still ?? poster }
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
