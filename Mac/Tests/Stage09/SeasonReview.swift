import AppKit

/// A private Generations village. Reach each appointment by advancing the
/// normal clock, so jobs, family dates, light and weather all agree.
@main @MainActor
struct SeasonReview {
    static func main() async throws {
        let args = CommandLine.arguments
        if args[1] == "--audio" || args[1] == "--night" {
            let folder = URL(fileURLWithPath: args[2], isDirectory: true)
            let dates = shots(on: .market, nightOnly: args[1] == "--night")
            try await SeasonReviewAudio.mix(dates, seconds: Int(args[3])!, folder: folder)
            return
        }
        let bundle = Bundle(path: args[1])!
        let panel = StreetPanel(rawValue: args[2])!
        let width = Int(args[3])!, height = Int(args[4])!
        let fps = Int(args[5])!, seconds = Int(args[6])!
        let directory = URL(fileURLWithPath: args[7])
        for start in shots(on: panel) {
            let date = start.date
            let night = date.hour == 23
            let visitors = NeighbourPlan(start).bookings.filter { $0.cue(at: start.elapsed).clip != "outside" }
            precondition(start.valid && (night ? visitors.isEmpty : visitors.count >= 2),
                         "Check the \(start.season.title) appointment")
            let name = night ? "night" : start.season.rawValue
            let clock = String(format: "%02d:%02d", date.hour, date.minute)
            let caption = "\(panel.rawValue) \(name) \(clock) • \(visitors.map(\.person.rawValue))\n"
            try FileHandle.standardError.write(contentsOf: Data(caption.utf8))
            let still = directory.appendingPathComponent("\(panel.rawValue)-\(name).jpg")
            try await render(start, panel: panel, bundle: bundle, width: width, height: height,
                             fps: fps, count: seconds * fps, still: still)
        }
    }

    private static func shots(on panel: StreetPanel, nightOnly: Bool = false) -> [VillageState] {
        let streets = District([panel])
        var state = VillageState(seed: 1, streets: streets)
        state.setPace(.generations)
        func visit(_ season: VillageSeason, _ hour: Int, _ minute: Int) -> VillageState {
            while state.season != season || state.date.hour != hour {
                precondition(state.lineage.day < 360, "Missed the first year")
                state.advance(NeighbourShift.duration, streets: streets)
            }
            var start = state
            start.advance(minute * NeighbourShift.duration / 60, streets: streets)
            return start
        }
        if nightOnly { return [visit(.summer, 21, 0)] }
        let cast = visit(.spring, 7, 12), tea = visit(.summer, 19, 20)
        let night = visit(.summer, 23, 0)
        let picking = visit(.autumn, 15, 21), catchFish = visit(.winter, 12, 26)
        return [cast, tea, picking, catchFish, night]
    }

    /// Start a new target for each time jump. Within a take, advance the
    /// frozen Core Animation clock and the village by exactly the same ticks.
    private static func render(_ start: VillageState, panel: StreetPanel, bundle: Bundle,
                               width: Int, height: Int, fps: Int, count: Int, still: URL) async throws {
        var state = start
        let streets = District([panel])
        let target = ReviewTarget(panel: panel, width: width, height: height)
        let cast = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let library = cast.motion!
        let stage = VillageStage(panel: panel, images: cast)
        precondition(VillageClock.rate.isMultiple(of: fps))
        for frame in 0..<count {
            library.update(state, panels: [panel]) {}
            for _ in 0..<3000 {
                if library.prepared { break }
                try await Task.sleep(for: .milliseconds(1))
            }
            precondition(library.prepared, "Motion pages did not arrive")
            try autoreleasepool {
                let film = try background(target)
                let pixels = target.draw(tick: state.elapsed, background: film, stage: stage, state: state)
                if frame == count / 2 { target.save(pixels, at: still) }
                try FileHandle.standardOutput.write(contentsOf: pixels)
            }
            state.advance(VillageClock.rate / fps, streets: streets)
        }
    }

    private static func background(_ target: ReviewTarget) throws -> CGImage {
        let bytes = target.width * target.height * 4
        var data = Data(capacity: bytes)
        while data.count < bytes {
            guard let chunk = try FileHandle.standardInput.read(upToCount: bytes - data.count),
                  !chunk.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
            data.append(chunk)
        }
        let flags = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        return CGImage(width: target.width, height: target.height, bitsPerComponent: 8, bitsPerPixel: 32,
                       bytesPerRow: target.width * 4, space: target.color, bitmapInfo: CGBitmapInfo(rawValue: flags),
                       provider: CGDataProvider(data: data as CFData)!, decode: nil, shouldInterpolate: false,
                       intent: .defaultIntent)!
    }
}
