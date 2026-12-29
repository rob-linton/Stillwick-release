import Foundation

enum Villager: String, Codable, CaseIterable {
    case apprentice, smith, calico
}

enum Activity: String, Codable {
    case deliver, waitAtForge, offer, thank, east, returnToRiver
    case watchWater, climb, observe, descend, shortcut, west, visitCounter, collect, leave
}

struct ActivitySpan: Equatable {
    let action: Activity
    let begin, length: Int
    let source: Range<Int>
    var end: Int { begin + length }
    func drawing(at tick: Int) -> Int {
        let phase = min(length - 1, max(0, tick - begin))
        return source.lowerBound + phase * source.count / length
    }
}

/// The same visitor can't occupy the two shops on the same trip.
enum Visit: String, Codable, CaseIterable {
    case market, east, west
    var panel: StreetPanel {
        switch self {
        case .market: return .market
        case .east: return .east
        case .west: return .west
        }
    }
}

struct District: OptionSet, Codable, Equatable {
    let rawValue: Int
    static let east = District(rawValue: 1)
    static let west = District(rawValue: 2)
    static let marketHidden = District(rawValue: 4)
    var visible: [Visit] {
        Visit.allCases.filter { visit in
            switch visit {
            case .market: return !contains(.marketHidden)
            case .west: return contains(.west)
            case .east: return contains(.east)
            }
        }
    }
    init(rawValue: Int) { self.rawValue = rawValue }
    init(_ panels: [StreetPanel]) {
        self = []
        if !panels.contains(.market) { insert(.marketHidden) }
        if panels.contains(.east) { insert(.east) }
        if panels.contains(.west) { insert(.west) }
    }
}

/// Seeded decisions survive a host switch. Animation sampling never draws lots.
struct VillageRandom {
    var seed: UInt64
    mutating func choose(_ count: Int) -> Int {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return Int(seed >> 32) % count
    }
}
