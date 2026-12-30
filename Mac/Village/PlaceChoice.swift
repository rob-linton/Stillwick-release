import Foundation

struct PlaceChoice: Equatable, Codable {
    let revision, label, site: Int
    private static let base = 19_000_000_000
    var signal: Int { Self.base + revision * 8 + label }

    static func read(_ token: Int) -> (revision: Int, label: Int)? {
        guard (base...27_888_888_895).contains(token) else { return nil }
        let revision = (token - base) / 8
        guard revision % 48 == 47 else { return nil }
        return (revision, (token - base) % 8)
    }
}

struct PlaceDecision: Codable, Equatable {
    let visitor: PlacePerson
    let site, day: Int
    let learned: Bool
    let remembered: Bool
}

/// Include only places that are open on these displays. At dawn the
/// choice travels as a menu index, never as an arbitrary destination.
struct PlaceMenu {
    let visitor: Villager
    let options: [PlaceRecord]

    init?(_ places: VillagePlaces, line: Lineage, lanes: [Visit], date: VillageDate) {
        guard date.day % 3 == 1 else { return nil }
        let available = places.sites.filter {
            $0.built && $0.wear < 3 && $0.kind != .festival && lanes.contains($0.street)
        }
        guard available.count >= 2 else { return nil }
        let people = line.people.filter {
            $0.trade != .smith && $0.trade != .apprentice && $0.trade != .carpenter &&
                $0.trade.map { Neighbour(rawValue: $0.rawValue) == nil } != false && $0.stage(on: line.day) != .infant
        }
        guard !people.isEmpty else { return nil }
        visitor = people[(date.day / 3) % people.count]
        options = available
    }
}

struct PlaceRequest: Equatable {
    let village: UUID
    let revision, person: Int
    let sites: [Int]
    let options: [PlaceFeatures]

    init?(_ state: VillageState) {
        guard state.date.hour == 5, (30..<58).contains(state.date.minute), state.places.pending == nil,
              let menu = PlaceMenu(state.places, line: state.lineage, lanes: state.neighbourhood.district.visible,
                                   date: state.date) else { return nil }
        village = state.village
        revision = state.neighbourhood.revision
        person = menu.visitor.id
        sites = menu.options.map(\.id)
        options = menu.options.map {
            PlaceFeatures(menu.visitor, site: $0, places: state.places, day: state.date.day, line: state.lineage)
        }
    }
}
