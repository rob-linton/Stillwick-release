import AppKit

extension FamilyVisual {
    static let reel = [("child", 528, 216), ("baking", 652, 180), ("adolescent", 612, 201),
                       ("wedding", 420, 414), ("birth", 510, 240), ("newBaker", 580, 237),
                       ("oven", 540, 321), ("funeral", 510, 282)]

    /// Real painted backgrounds for the reel. Crop only the camera, never
    /// the coordinates used to walk or to test foreground occlusion.
    static func render(_ start: VillageState, name: String, bundle: Bundle, directory: URL?,
                       at first: Int = 342, count: Int = 558) async throws {
        let panel: StreetPanel, stop: Pavement, center: CGFloat, offset: Int
        if name == "oven" {
            let baker = oven(in: start)!
            panel = baker.site.lane.panel
            stop = baker.target
            center = stop.x - 0.19 * stop.height * baker.site.lane.approach
            offset = 900
        } else {
            let group = march(in: start)
            panel = group.scene.panel
            stop = group.lane.counter
            let marks = group.tracks.map { $0.stop.x }
            center = marks.count == 5 ? (marks.min()! + marks.max()!) / 2 : stop.x
            offset = group.scene.occasion == .work ? 726 : 900
        }
        var state = start
        let movie = directory == nil
        state.advance(movie ? first : offset, streets: streets)
        let url = bundle.url(forResource: panel.poster, withExtension: "jpg")!
        let poster = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithURL(url as CFURL, nil)!, 0, nil)!
        let width = 960, height = 540
        let camera = ReviewTarget(panel: panel, width: width, height: height)
        let scale = CGFloat(poster.width) / StreetJourney.size(for: panel).width
        let x = Int(center*scale), y = Int((stop.y-0.55*stop.height)*scale)
        let left = min(poster.width-width,max(0,x-width/2))
        let top = min(poster.height-height,max(0,y-height/2))
        camera.crop(left: left, top: top, in: poster)
        let cast = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let library = cast.motion!
        let stage = VillageStage(panel: panel, images: cast)
        let film = Process(), pipe = Pipe()
        if movie {
            let motion = bundle.url(forResource: panel.rawValue, withExtension: "mp4")!
            let phase = Double(state.elapsed % (panel == .market ? 2700 : 5400)) / 60
            film.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            film.arguments = ["ffmpeg", "-v", "error", "-stream_loop", "-1", "-ss", String(phase),
                              "-i", motion.path, "-an", "-vf", "fps=30,crop=960:540:\(left):\(top):exact=1",
                              "-frames:v", String(count), "-pix_fmt", "bgra", "-f", "rawvideo", "-"]
            film.standardOutput = pipe
            try film.run()
        }
        defer { if film.isRunning { film.terminate() } }
        for _ in 0..<(movie ? count : 1) {
            library.update(state, panels: [panel]) {}
            for _ in 0..<3000 {
                if library.prepared { break }
                try await Task.sleep(for: .milliseconds(1))
            }
            precondition(library.prepared)
            try autoreleasepool {
                let frame: CGImage
                if movie {
                    let flags = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
                    let bytes = width*height*4
                    var data = Data()
                    while data.count < bytes {
                        let chunk = pipe.fileHandleForReading.readData(ofLength: bytes-data.count)
                        precondition(!chunk.isEmpty)
                        data.append(chunk)
                    }
                    frame = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: width*4, space: camera.color, bitmapInfo: CGBitmapInfo(rawValue: flags),
                                    provider: CGDataProvider(data: data as CFData)!, decode: nil,
                                    shouldInterpolate: false, intent: .defaultIntent)!
                } else { frame = camera.still! }
                let pixels = camera.draw(tick: state.elapsed, background: frame, stage: stage, state: state)
                if let directory {
                    camera.save(pixels, at: directory.appendingPathComponent(name + ".jpg"))
                } else { try FileHandle.standardOutput.write(contentsOf: pixels) }
            }
            state.advance(2, streets: streets)
        }
        if movie {
            film.waitUntilExit()
            precondition(film.terminationStatus == 0)
        }
    }
}
