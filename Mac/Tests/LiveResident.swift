import AppKit
import AVFoundation

extension LivePlayback {
    static func walkStage(_ video: AVPlayerLayer) -> CALayer? {
        video.superlayer?.sublayers?.first { $0.name == "Stillwick.MarketWalk" }
    }

    static func resident(_ video: AVPlayerLayer) -> CALayer? {
        walkStage(video)?.sublayers?.first { $0.name == "Stillwick.Apprentice" }
    }

    static func checkResident(_ video: AVPlayerLayer, panel: StreetPanel) async throws {
        guard panel == .market else {
            guard walkStage(video) == nil else { throw Failure("Extra apprentice on a side display") }
            return
        }
        try await wait("No walking apprentice over the market") {
            resident(video)?.animation(forKey: "walk") != nil
        }
        guard let stage = walkStage(video), let figure = resident(video),
              stage.mask?.contents != nil, figure.contents != nil,
              stage.frame.width >= video.bounds.width - 0.01,
              stage.frame.height >= video.bounds.height - 0.01 else {
            throw Failure("Missing artwork, mask or aspect-fill coverage")
        }
        // This checks actual presentation progress independently of AVPlayer.
        guard let start = figure.presentation() else { throw Failure("Missing resident presentation") }
        let x = start.position.x, cel = start.contentsRect
        try await wait("Resident failed to move through different poses") {
            guard let now = figure.presentation() else { return false }
            return abs(now.position.x - x) > 10 && now.contentsRect != cel
        }
        print("Moving apprentice and changing poses verified on market")
    }

    static func checkRest(_ video: AVPlayerLayer) throws {
        if let stage = walkStage(video) {
            guard let figure = resident(video), figure.contents != nil,
                  stage.sublayers?.allSatisfy({ $0.animationKeys()?.isEmpty ?? true }) == true else {
                throw Failure("Resident did not settle into a stationary pose")
            }
        }
    }
}
