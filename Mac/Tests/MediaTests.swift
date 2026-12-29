import AVFoundation
import AppKit

/// Inspect the actual resources independently of window visibility and idle time.
@main
struct MediaTests {
    static func main() async throws {
        let bundle = Bundle(url: URL(fileURLWithPath: CommandLine.arguments[1]))!
        for panel in StreetPanel.allCases {
            guard let movie = bundle.url(forResource: panel.rawValue, withExtension: "mp4"),
                  let poster = bundle.url(forResource: panel.poster, withExtension: "jpg"),
                  let image = NSImage(contentsOf: poster) else {
                fatalError("Missing media for \(panel)")
            }
            let asset = AVURLAsset(url: movie)
            let duration = try await asset.load(.duration)
            let video = try await asset.loadTracks(withMediaType: .video)
            let audio = try await asset.loadTracks(withMediaType: .audio)
            precondition(video.count == 1 && duration.seconds == (panel == .east ? 90 : 45))
            precondition(audio.count == (panel == .market ? 1 : 0))
            let size = try await video[0].load(.naturalSize)
            let fps = try await video[0].load(.nominalFrameRate)
            let expectedSize = panel == .market ? CGSize(width: 3168, height: 1984)
                                                : CGSize(width: 3440, height: 1440)
            precondition(size == expectedSize, "Unexpected resolution for \(panel)")
            precondition(fps == (panel == .east ? 25 : 24) && size == image.size,
                         "Poster or frame rate mismatch for \(panel)")
        }
        print("Movie durations, frame rates, matching posters and a single market soundtrack passed")
    }
}
