import Foundation
import CoreGraphics

/// Decode once off the main thread, then confine mutable caches to the
/// presenter. A second screen shares the same drawings and route geometry.
final class CastArt {
    let art: DeliveryArt
    let smith, cat: SpriteBook
    private var holds: [ObjectIdentifier: PoseBook] = [:]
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
        // Older development bundles predate the optional acceleration file.
        if let url = bundle.url(forResource: "Resting", withExtension: "poses") {
            guard !Task.isCancelled, let bytes = try? Data(contentsOf: url),
                  let books = try? PropertyListDecoder().decode([String: PoseBook].self, from: bytes)
            else { return nil }
            let route = art.route
            for (name, image, sheet) in [("Apprentice", art.atlas, route.body), ("Steps", art.steps, route.legs),
                                         ("Hair", art.hair, route.hair), ("Head", art.head, route.heads),
                                         ("Smith", smith.image, smith.sheet), ("Calico", cat.image, cat.sheet)] {
                guard let book = books[name], book.fits(image, sheet: sheet) else { return nil }
                holds[ObjectIdentifier(image)] = book
            }
        }
    }

    func restingCell(_ image: CGImage, rect: CGRect) -> CGImage? {
        guard let book = holds[ObjectIdentifier(image)], let space = image.colorSpace else { return nil }
        return book.drawing(rect, space: space)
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
