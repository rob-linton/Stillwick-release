/// Each appointment opens one book per participant. Keep the paired
/// encounters on a smaller page than the full set of solo outings.
enum PlaceWorkerPage: String, CaseIterable {
    case wood, garden, metal, signs, visit, stroll

    init(_ call: PlaceCall) {
        if call.action == .visit || call.action == .celebrate {
            switch call.kind {
            case .library, .garden, .bakery: self = .stroll
            default: self = .visit
            }
        } else {
            switch call.kind {
            case .bench, .pier: self = .wood
            case .garden, .tree: self = .garden
            case .clock: self = .metal
            case .bakery, .library, .festival: self = .signs
            }
        }
    }

    func outfit(_ page: FamilyPage) -> FamilyPage {
        let look: String
        switch page {
        case let .road(role): look = role.rawValue
        case let .outfit(key): look = key
        }
        return .outfit("place-" + rawValue + "-" + look)
    }

    private var actions: Set<String> {
        switch self {
        case .wood: return ["measure", "saw", "drive", "sand"]
        case .garden: return ["dig", "plant", "water"]
        case .metal: return ["measure", "gear", "wind", "polish"]
        case .signs: return ["measure", "tack", "paint", "polish"]
        case .visit: return ["rest", "chat", "listenIn", "look", "feed", "offerLight", "takeLight"]
        case .stroll: return ["read", "taste", "butterfly"]
        }
    }

    static func clips(_ name: String) -> Set<String> {
        let page = allCases.first { name.hasPrefix("Family-place-" + $0.rawValue + "-") }
        return (page?.actions ?? []).union(["stand", "walk", "turn"])
    }

    static func clip(_ call: PlaceCall, _ index: Int, count: Int) -> String {
        switch call.action {
        case .prepare:
            return call.kind == .garden || call.kind == .tree ? "dig" : "measure"
        case .build:
            switch call.kind {
            case .bench, .pier: return "saw"
            case .garden, .tree: return "plant"
            case .clock: return "gear"
            case .bakery, .library, .festival: return "tack"
            }
        case .finish:
            switch call.kind {
            case .bench, .pier: return "drive"
            case .garden, .tree: return "water"
            case .clock: return "wind"
            case .bakery, .library, .festival: return "paint"
            }
        case .repair: return call.kind == .bench || call.kind == .pier ? "sand" : "polish"
        case .tend: return "water"
        case .celebrate: return index == 0 ? "offerLight" : "takeLight"
        case .visit:
            switch call.kind {
            case .bench:
                if count == 1 { return "rest" }
                return index == 0 ? "listenIn" : "chat"
            case .garden: return "butterfly"
            case .library: return "read"
            case .pier: return "feed"
            case .bakery: return "taste"
            case .tree, .clock, .festival: return "look"
            }
        }
    }
}
