/// The apprentice and smith keep their continuous bread run. The rest of
/// the street books shorter calls by the village hour.
enum Neighbour: String, Codable, CaseIterable {
    case baker, fruit, post, fisher, elder, child, merchant, tea
}

enum NeighbourTask: String, Codable {
    case work, visit, deliver, shop, wait, home
}

/// A single booking produces both sides of an encounter. These timestamps
/// are absolute, in admitted village ticks, with an exclusive end.
struct NeighbourShift: Equatable {
    static let duration = 30 * VillageClock.rate
    static let midpoint = duration / 2

    let start: Int
    let task: NeighbourTask
    let partner: Neighbour?
    let friendly: Bool
    let host: Bool

    var end: Int { start + Self.duration }
}
