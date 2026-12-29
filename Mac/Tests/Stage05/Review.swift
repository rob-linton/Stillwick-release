import Foundation
import CoreGraphics
import ImageIO

/// Build a deterministic edit of the real village. No presenter, windows,
/// defaults, host clock or saved village are touched by an offline review.
@main
struct Review {
    struct Smith: Encodable {
        let cell: Int
        let x, y, size, facing: CGFloat
        init(_ sample: SpriteSample, y: CGFloat, scale: CGFloat = 1) {
            self.cell = sample.cell
            self.x = sample.x
            self.y = y
            self.size = 160 * scale
            self.facing = sample.facing
        }
    }

    struct Snapshot: Encodable {
        let panel: String
        let time: Double
        let apprentice: Delivery.Frame?
        let mask: String?
        let smith: Smith?
        let cat: SpriteSample?
        let tray: Bool
    }
    enum Failure: Error { case arguments, missingArt, missingTrip, missingMask, missingGesture }

    static let streets: District = [.east, .west]
    static let fps = 24
    let images: CastArt
    let output: URL
    var state = VillageState(seed: 71, streets: streets)
    var masks = [WalkingPath.Depth: String]()
    var movie = [Snapshot]()

    static func main() throws {
        let args = CommandLine.arguments
        guard args.count == 3 else { throw Failure.arguments }
        guard let bundle = Bundle(path: args[1]), let images = CastArt(bundle: bundle) else {
            throw Failure.missingArt
        }
        let folder = URL(fileURLWithPath: args[2], isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var review = Review(images: images, output: folder)
        try review.record(.market, seconds: 15)
        try review.visits(returnToForge: true)
        review.state.advance(review.state.schedule.end - review.state.phase, streets: streets)
        try review.visits(returnToForge: false)
        let encoder = JSONEncoder()
        try encoder.encode(review.movie).write(to: folder.appendingPathComponent("Village.json"))
        try encoder.encode(review.movie[9 * fps]).write(to: folder.appendingPathComponent("Exchange.json"))
        print("Sampled", review.movie.count, "village frames at", fps, "fps")
    }

    /// Show both halves of two consecutive rounds, including the stock
    /// transfers crossed during the cuts. The workers swap streets each round.
    mutating func visits(returnToForge: Bool) throws {
        let plan = state.schedule, rate = VillageClock.rate
        guard let span = plan.spans.first(where: { $0.action == .east || $0.action == .west })
        else { throw Failure.missingTrip }
        var cuts = [(span.begin + (span.action == .east ? 6 : 11) * rate, state.job.visit.panel, 3),
                    (plan.smithAway.lowerBound + 8 * rate, state.job.smith.panel, 5)]
        if returnToForge { cuts.append((plan.smithAway.upperBound, .market, 2)) }
        for (start, panel, length) in cuts.sorted(by: { $0.0 < $1.0 }) {
            guard start >= state.phase else { throw Failure.missingTrip }
            state.advance(start - state.phase, streets: Self.streets)
            try record(panel, seconds: length)
        }
    }

    mutating func record(_ panel: StreetPanel, seconds: Int) throws {
        let first = state.elapsed, market = panel == .market
        var previous: ActivitySpan?, path: WalkingPath?
        for i in 0..<(seconds * Self.fps) {
            let tick = first + (i * VillageClock.rate + Self.fps / 2) / Self.fps
            state.advance(tick - state.elapsed, streets: Self.streets)
            let span = state.schedule.activity(at: state.phase)
            if previous != span {
                path = WalkingPath(activity: span, panel: panel, route: images.art.route,
                                   trip: images.journey(for: span.action))
                previous = span
            }
            let local = state.phase - span.begin
            var frame: Delivery.Frame?, mask: String?, cat: SpriteSample?, smith: Smith?
            if let run = path?.run(at: local) {
                frame = run.frames[local - run.first]
                mask = try export(run.masks[local - run.first])
            }
            if market {
                let sample = images.smith.sample(Workshop.action(state), at: state.phase)
                smith = Smith(sample, y: images.smith.origin.y)
                let clock = tick % Calico.period
                let actions = Calico.actions(seed: state.seed, lap: tick / Calico.period)
                guard let gesture = actions.first(where: { $0.end > clock }) else { throw Failure.missingGesture }
                cat = images.cat.sample(gesture, at: clock)
            } else if state.job.smith.panel == panel && state.schedule.smithAway.contains(state.phase) {
                let offset = state.phase - state.schedule.smithAway.lowerBound
                guard frame == nil, let pose = SmithWalk.sample(on: panel, tick: offset)
                else { throw Failure.missingTrip }
                mask = try export(.route(pose.depth))
                let sample = images.smith.sample(pose.gesture, at: offset)
                smith = Smith(sample, y: pose.y, scale: pose.scale)
            } else if frame == nil {
                throw Failure.missingTrip
            }
            movie.append(Snapshot(panel: panel.rawValue, time: Double(tick) / Double(VillageClock.rate),
                                  apprentice: frame, mask: mask, smith: smith, cat: cat,
                                  tray: market && state.goods.stool > 0))
        }
    }

    /// Street masks are alpha-only CGImages. Preserve that alpha in an
    /// ordinary RGBA PNG so the canvas pass can use destination-in.
    mutating func export(_ depth: WalkingPath.Depth) throws -> String? {
        if depth == .street { return nil }
        if let file = masks[depth] { return file }
        let image = images.mask(depth)
        let url = output.appendingPathComponent("Depth-\(masks.count).png")
        guard let c = CGContext(data: nil, width: image.width, height: image.height,
                                bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let writer = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)
        else { throw Failure.missingMask }
        let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        c.clip(to: bounds, mask: image)
        c.fill(bounds)
        guard let png = c.makeImage() else { throw Failure.missingMask }
        CGImageDestinationAddImage(writer, png, nil)
        guard CGImageDestinationFinalize(writer) else { throw Failure.missingMask }
        masks[depth] = url.path
        return url.path
    }
}
