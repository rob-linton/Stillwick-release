import Foundation
import CoreGraphics

/// Decode once off the main thread, then confine mutable caches to the
/// presenter. A second screen shares the same drawings and route geometry.
final class CastArt {
    let art: DeliveryArt
    let smith, cat: SpriteBook
    private var masks: [StreetDepth: CGImage] = [:]
    private var trips: [StreetPanel: StreetJourney] = [:]

    init?(bundle: Bundle) {
        guard !Task.isCancelled, let art = DeliveryArt.load(from: bundle), art.route.fps == VillageClock.rate,
              art.route.frames.count == 4442, !Task.isCancelled,
              let smith = SpriteBook("Smith", in: bundle, requiring: ["rest","work","watch","greet","receive",
                      "walk","turn","stand","vacant","depart","arrive"]), !Task.isCancelled,
              let cat = SpriteBook("Calico", in: bundle, requiring: [
                  "watch","rest","startle","groom","rise","walk","sit","turn","lie","nap","wake"
              ]), !Task.isCancelled else { return nil }
        self.art = art
        self.smith = smith
        self.cat = cat
    }

    func mask(_ depth: WalkingPath.Depth) -> CGImage {
        switch depth {
        case .street: return art.mask
        case .bridge: return art.bridgeMask
        case .route(let edge):
            if let mask = masks[edge] { return mask }
            let mask = edge.mask() ?? art.mask
            masks[edge] = mask
            return mask
        }
    }

    func journey(for action: Activity) -> StreetJourney? {
        guard action == .west || action == .east else { return nil }
        let panel = action == .west ? StreetPanel.west : .east
        if let trip = trips[panel] { return trip }
        let trip = StreetJourney(to: panel, route: art.route)
        trips[panel] = trip
        return trip
    }
}
