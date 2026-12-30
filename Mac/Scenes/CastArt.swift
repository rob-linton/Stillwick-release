import Foundation
import CoreGraphics

/// Decode once off the main thread, then confine mutable caches to the
/// presenter. A second screen shares the same drawings and route geometry.
final class CastArt {
    let art: DeliveryArt
    let bundle: Bundle
    let lapels: [String: [CGPoint]]
    let motion: MotionLibrary?
    let smith, cat: SpriteBook
    private var drawings = Data()
    private var holds: [ObjectIdentifier: PoseBook] = [:]
    private var neighbours: [String: PoseBook] = [:]
    private var masks: [StreetDepth: CGImage] = [:]
    private var trips: [StreetPanel: StreetJourney] = [:]
    private var preparedPlates: [StreetPanel: SeasonPlate] = [:]

    func takePlate(for panel: StreetPanel) -> SeasonPlate? {
        preparedPlates.removeValue(forKey: panel)
    }

    /// If the first page is unreadable, release it and decode the full
    /// sheets on the same utility task before showing any of the cast.
    static func prepared(bundle: Bundle, state: VillageState?, panels: Set<StreetPanel>) -> CastArt? {
        var cast = autoreleasepool { CastArt(bundle: bundle, state: state, panels: panels) }
        guard cast?.motion?.needsOriginals == true else { return cast }
        cast = nil
        return autoreleasepool { CastArt(bundle: bundle) }
    }

    init?(bundle: Bundle, state: VillageState? = nil, panels: Set<StreetPanel> = []) {
        let pages = state == nil ? nil : bundle.url(forResource: "MotionPages", withExtension: nil)
        let smithClips = Set(SmithPage.allCases.flatMap(\.clips))
        let catClips = Set(CalicoPage.allCases.flatMap(\.clips))
        // Older resource sets have movement pages for people only.
        let catRoot = pages == nil ? nil : bundle.url(forResource: "Calico", withExtension: nil,
                                                       subdirectory: "MotionPages")
        guard !Task.isCancelled, let art = DeliveryArt.load(from: bundle, lazySheets: pages != nil), art.route.fps == VillageClock.rate,
              art.route.frames.count == 4442, !Task.isCancelled,
              let smith = SpriteBook("Smith", in: bundle, requiring: smithClips, lazy: pages != nil),
              !Task.isCancelled,
              let cat = SpriteBook("Calico", in: bundle, requiring: catClips, lazy: catRoot != nil),
              !Task.isCancelled else { return nil }
        self.art = art
        self.bundle = bundle
        if let url = bundle.url(forResource: "Neck", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let points = try? JSONDecoder().decode([String: [CGPoint]].self, from: data) {
            lapels = points
        } else { lapels = [:] }
        if let pages, let state {
            let forge = GesturePages<SmithPage>(book: smith, root: pages.appendingPathComponent("Smith"))
            let wall = catRoot.map { GesturePages<CalicoPage>(book: cat, root: $0) }
            motion = MotionLibrary(root: pages, art: art, state: state, panels: panels, smith: forge, calico: wall, bundle: bundle)
            // Decode on the existing preparation task and transfer ownership
            // to the street. Never cache a full year's artwork in the cast.
            for panel in panels where !Task.isCancelled {
                preparedPlates[panel] = SeasonPlate(panel, state.season, bundle)
            }
        } else { motion = nil }
        guard !Task.isCancelled else { return nil }
        self.smith = smith
        self.cat = cat
        // Map the packed drawings once. Only the small index is decoded up
        // front. Never decode a deferred PNG just to hold an actor.
        if let url = bundle.url(forResource: "Resting", withExtension: "poses"),
           let cells = bundle.url(forResource: "Resting", withExtension: "cells"),
           let index = try? Data(contentsOf: url),
           let books = try? PropertyListDecoder().decode([String: PoseBook].self, from: index),
           let mapped = try? Data(contentsOf: cells, options: .mappedIfSafe) {
            drawings = mapped
            neighbours = books.filter {
                $0.key.hasPrefix("Neighbour-") || $0.key.hasPrefix("Family-") || $0.key.hasPrefix("Successor-")
            }
            let route = art.route
            for (name, image, sheet) in [("Apprentice", art.atlas, route.body), ("Steps", art.steps, route.legs),
                                         ("Hair", art.hair, route.hair), ("Head", art.head, route.heads),
                                         ("Smith", smith.image, smith.sheet), ("Calico", cat.image, cat.sheet)] {
                guard let book = books[name], book.fits(image, sheet: sheet) else { continue }
                holds[ObjectIdentifier(image)] = book
            }
        }
        if Task.isCancelled { return nil }
    }

    func restingCell(_ image: CGImage, rect: CGRect) -> CGImage? {
        guard let book = holds[ObjectIdentifier(image)], let space = image.colorSpace else { return nil }
        return book.drawing(rect, from: drawings, space: space)
    }

    // Neighbour textures are short-lived. Index holds by stable resource
    // name so allocator reuse cannot associate one actor with another.
    func restingCell(_ page: NeighbourPage, book: SpriteBook, rect: CGRect) -> CGImage? {
        restingCell(named: page.name, book: book, rect: rect)
    }

    func restingCell(named name: String, book: SpriteBook, rect: CGRect) -> CGImage? {
        guard let poses = neighbours[name], poses.fits(book.image, sheet: book.sheet),
              let space = book.image.colorSpace else { return nil }
        return poses.drawing(rect, from: drawings, space: space)
    }

    func mask(_ depth: WalkingPath.Depth) -> CGImage {
        switch depth {
        case .street: return art.mask
        case .bridge: return art.bridgeMask
        case .route(let edge):
            if let mask = masks[edge] { return mask }
            let mask = edge.mask(including: edge == .bridgeEnd ? art.bridgeMask : nil) ?? art.mask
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
