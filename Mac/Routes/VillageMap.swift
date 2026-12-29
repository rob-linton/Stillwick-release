import Foundation

/// Doors are the same physical landmark in two drawings. The route crosses
/// behind the building so no assumptions about matching screen edges are needed.
enum VillagePlace: String, CaseIterable {
    case bakery, steps, towpath, lookout, landing, bridge, forge
    case peaches, westQuay, postSteps, postOffice
    case eastForge, hydrangeas, canalSteps, river
}

enum VillageMap {
    struct Anchor {
        let panel: StreetPanel
        let x, y, height: CGFloat
        init(_ panel: StreetPanel, _ x: CGFloat, _ y: CGFloat, _ height: CGFloat) {
            self.panel = panel
            self.x = x
            self.y = y
            self.height = height
        }
    }

    /// Foot positions, in the local drawing grid for each street.
    static func anchor(_ place: VillagePlace) -> Anchor {
        switch place {
        case .bakery: return Anchor(.market, 350, 791, 156)
        case .steps: return Anchor(.market, 501, 779, 153)
        case .towpath: return Anchor(.market, 773, 881, 187)
        case .lookout: return Anchor(.market, 755, 797, 145)
        case .landing: return Anchor(.market, 680, 665, 104)
        case .bridge: return Anchor(.market, 1030, 569, 84)
        case .forge: return Anchor(.market, 1282, 927, 192)
        case .peaches: return Anchor(.west, 3340, 1452, 302)
        case .westQuay: return Anchor(.west, 2500, 1320, 274)
        case .postSteps: return Anchor(.west, 1986, 1198, 234)
        case .postOffice: return Anchor(.west, 1725, 855, 166)
        case .eastForge: return Anchor(.east, 306, 1380, 301)
        case .hydrangeas: return Anchor(.east, 752, 1310, 277)
        case .canalSteps: return Anchor(.east, 1052, 1248, 255)
        case .river: return Anchor(.east, 1260, 1223, 234)
        }
    }

    // Bidirectional links. A traveller can only cross the canal at a bridge.
    private static let roads: [(VillagePlace, VillagePlace)] = [
        (.bakery, .steps), (.steps, .towpath), (.steps, .lookout),
        (.towpath, .lookout), (.towpath, .forge), (.lookout, .landing), (.landing, .bridge),
        (.bakery, .peaches), (.peaches, .westQuay), (.westQuay, .postSteps), (.postSteps, .postOffice),
        (.forge, .eastForge), (.eastForge, .hydrangeas), (.hydrangeas, .canalSteps), (.canalSteps, .river),
    ]

    /// Fewest street stretches with stable tie-breaking. Restrict to the
    /// panels available for an outing when booking, never while drawing.
    static func path(
        from start: VillagePlace, to goal: VillagePlace,
        through panels: Set<StreetPanel> = Set(StreetPanel.allCases)
    ) -> [VillagePlace]? {
        guard panels.contains(anchor(start).panel) else { return nil }
        var visited: Set<VillagePlace> = [start]
        var queue = [[start]]
        var next = 0
        while next < queue.count {
            let route = queue[next]
            next += 1
            guard let here = route.last else { continue }
            if here == goal { return route }
            for (a, b) in roads where here == a || here == b {
                let exit = here == a ? b : a
                if panels.contains(anchor(exit).panel), visited.insert(exit).inserted {
                    queue.append(route + [exit])
                }
            }
        }
        return nil
    }
}
