/// An attachment belongs to a person, never to the next holder of a job.
/// Retain shared and childhood memories longer than incidental stops.
struct PlaceMemory: Codable, Equatable {
    let person, site: Int
    let childhood: Bool
    var count = 0, last = 0
    var companion: PlacePerson?
    var weight: Int { (childhood ? 4 : 0) + (companion == nil ? 0 : 3) + min(3, count) }
    private enum CodingKeys: String, CodingKey {
        case person = "p", site = "s", childhood = "c", count = "n", last = "d", companion = "w"
    }
}

extension VillagePlaces {
    static let capacity = 28

    mutating func remember(_ cast: [Int], at site: PlaceRecord, on day: Int, line: Lineage) {
        for id in cast {
            guard let person = line.person(id) else { continue }
            var entry = PlaceMemory(person: id, site: site.id, childhood: !person.stage(on: line.day).grown)
            if let i = memories.firstIndex(where: { $0.person == id && $0.site == site.id }) {
                entry = memories.remove(at: i)
            }
            if let other = cast.first(where: { $0 != id }), let guest = line.person(other) {
                entry.companion = PlacePerson(guest)
            }
            entry.count += 1
            entry.last = day
            if memories.count == Self.capacity {
                let victim = memories.indices.min { a, b in
                    memories[a].weight + (day - memories[a].last < 7 ? 4 : 0) <
                    memories[b].weight + (day - memories[b].last < 7 ? 4 : 0)
                }!
                memories.remove(at: victim)
            }
            memories.append(entry)
        }
    }
}
