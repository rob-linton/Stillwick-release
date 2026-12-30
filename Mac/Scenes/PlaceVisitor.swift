import AppKit

/// At most one cameo on a street, with quiet hours in between. A finished
/// habitat matters. No new animals are picked by repainting or reconnecting.
enum PlaceVisitor: Equatable {
    case ducks(young: Bool), dragonfly, butterflies, robin, drift(VillageSeason), fireflies

    init?(here: [PlaceRecord], panel: StreetPanel, date: VillageDate, season: VillageSeason, seed: UInt64) {
        func ready(_ kind: PlaceKind) -> Bool {
            here.contains { $0.kind == kind && $0.built }
        }
        let turn = date.day + Int(seed%11) + (panel == .market ? 0 : panel == .west ? 1 : 2)
        switch date.hour {
        case 6 + turn%2, 15 + turn%3:
            guard ready(.pier) else { return nil }
            self = .ducks(young:season == .spring || season == .summer)
        case 8 + turn%2 where ready(.bench): self = .robin
        case 10 + turn%2 where ready(.garden) && (season == .spring || season == .summer):
            self = .butterflies
        case 12 + turn%2 where ready(.pier) && season == .summer: self = .dragonfly
        case 14 where ready(.tree) && (season == .spring || season == .autumn): self = .drift(season)
        case 20 + turn%3 where ready(.garden) && season == .summer: self = .fireflies
        default: return nil
        }
    }

    var inWater: Bool {
        if case .ducks = self { return true }
        return false
    }

    @MainActor
    func paint(_ rig: PostalMotion, on panel: StreetPanel) {
        let main = rig.root
        main.name = "Stillwick.Wildlife"
        rig.move(main,"opacity",rate:2) { t in PostalPath.ease(t/3)*PostalPath.ease((30-t)/3) }
        let kind: PlaceKind
        switch self {
        case .ducks(let young): rig.waterfowl(panel,young:young); return
        case .dragonfly: kind = .pier
        case .butterflies, .fireflies: kind = .garden
        case .robin: kind = .bench
        case .drift: kind = .tree
        }
        let mark = PlaceSite.lane(kind,panel).counter
        let unit = mark.height/200
        main.setAffineTransform(.init(scaleX:unit,y:unit))
        main.position = CGPoint(x:mark.x,y:StreetJourney.size(for:panel).height-mark.y)
        switch self {
        case .ducks: break
        case .robin: rig.perching()
        case .dragonfly: rig.flitting(dragon:true)
        case .butterflies: rig.flitting(dragon:false)
        case .fireflies, .drift: rig.drifting(self)
        }
    }
}
