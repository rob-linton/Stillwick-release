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
              let hair = stage.sublayers?.first(where: { $0.name == "Stillwick.Hair" }),
              let head = stage.sublayers?.first(where: { $0.name == "Stillwick.Head" }),
              let far = stage.sublayers?.first(where: { $0.name == "Stillwick.FarLeg" }),
              let near = stage.sublayers?.first(where: { $0.name == "Stillwick.NearLeg" }),
              stage.mask?.contents != nil, stage.mask?.animation(forKey: "crossing") != nil,
              [figure, hair, head, far, near].allSatisfy({ $0.contents != nil && $0.animation(forKey: "walk") != nil }),
              stage.frame.width >= video.bounds.width - 0.01,
              stage.frame.height >= video.bounds.height - 0.01 else {
            throw Failure("Missing artwork, mask or aspect-fill coverage")
        }
        // This checks actual presentation progress independently of AVPlayer.
        let sprites = [figure, hair, head, far, near]
        let first = try sprites.map { sprite -> (CGFloat, CGRect) in
            guard let start = sprite.presentation() else { throw Failure("Missing resident presentation") }
            return (start.position.x, start.contentsRect)
        }
        try await wait("Resident failed to move with both legs and flowing hair") {
            zip(sprites, first).allSatisfy { sprite, start in
                guard let now = sprite.presentation() else { return false }
                // The same head drawing can be held through an entire stride.
                return abs(now.position.x - start.0) > 10 && (sprite === head || now.contentsRect != start.1)
            }
        }
        print("Moving hair, head, torso and independent steps verified on market")
    }

    static func checkRest(_ video: AVPlayerLayer, offDuty: Bool = false) throws {
        if let stage = walkStage(video) {
            guard let figure = resident(video),
                  offDuty ? (figure.isHidden && figure.contents == nil) : figure.contents != nil,
                  stage.mask?.animationKeys()?.isEmpty ?? true,
                  stage.sublayers?.allSatisfy({ $0.animationKeys()?.isEmpty ?? true }) == true else {
                throw Failure("Resident did not settle into a stationary pose")
            }
        }
    }
}
