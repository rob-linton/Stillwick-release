import CoreGraphics

/// A garment belongs to the scene. A ribbon belongs to the person.
/// Keep the familiar counter drawings for ordinary outings, even after
/// a change of trade. Ceremonies have their own silhouettes and actions.
enum FamilyPage: Hashable {
    case road(Neighbour)
    case outfit(String)

    var name: String {
        switch self {
        case let .road(role): return NeighbourPage.road(role).name
        case let .outfit(key): return "Family-" + key
        }
    }

    static let clips: Set<String> = ["stand", "walk", "turn", "wave", "give", "bow", "mourn", "teach"]
    static let storyClips: Set<String> = ["stand", "walk", "linked", "unlink", "turn", "wave", "give",
                                          "bow", "hug", "lean", "sit", "listen", "sip", "rise"]

    /// Only the two principals use the new off-duty clothes. A festival's
    /// onlookers share the existing family and work books.
    var offDuty: Self {
        switch self {
        case let .road(role): return .outfit("story-" + role.rawValue)
        case let .outfit(key): return .outfit("story-" + key)
        }
    }

    init(_ person: Villager, on day: Int, occasion: FamilyOccasion, index: Int) {
        if occasion == .wedding && index < 2 {
            self = .outfit(person.feminine ? "bride" : "groom")
            return
        }
        if occasion == .birth && index == 0 {
            self = .outfit(person.feminine ? "parent" : "father")
            return
        }
        switch person.stage(on: day) {
        case .child, .infant: self = .outfit(person.feminine ? "girl" : "child")
        case .adolescent: self = .outfit(person.feminine ? "maiden" : "youth")
        case .elder: self = .outfit(person.id == 2 ? "retired" : person.feminine ? "elder" : "grandad")
        case .adult:
            if person.id == 7 || (person.trade == .baker && person.id != 2) {
                self = .outfit("successor")
            } else if let trade = person.trade, let role = Neighbour(rawValue: trade.rawValue) {
                self = occasion == .funeral ? .outfit(person.feminine ? "woman" : "adult") : .road(role)
            } else if let trade = person.trade, trade != .apprentice && trade != .smith {
                self = .outfit(trade.rawValue)
            } else {
                self = .outfit(person.feminine ? "woman" : "adult")
            }
        }
    }

    /// The road sheets have the same stride, hand contact and turn length
    /// as a family book. Use their own greeting and passing sequences.
    func clip(_ gesture: String) -> String {
        guard case .road = self else { return gesture }
        switch gesture {
        case "give": return "pass"
        case "wave", "bow", "teach": return "greet"
        case "mourn": return "stand"
        default: return gesture
        }
    }

    static func scale(_ person: Villager, on day: Int) -> CGFloat {
        switch person.stage(on: day) {
        case .infant: return 0.5
        case .child: return 0.59 + 0.015 * CGFloat(person.age(on: day)-3)
        case .adolescent: return 0.79 + 0.026 * CGFloat(person.age(on: day)-12)
        case .adult: return 1
        case .elder: return 0.91
        }
    }
}

extension FamilyAppearance {
    func costumes(on day: Int) -> [FamilyPage] {
        people.prefix(FamilyMarch.capacity).enumerated().map { index, person in
            let page = FamilyPage(person, on: day, occasion: occasion, index: index)
            // Keep a speaking pose and accurate wrist marks for the plan.
            // The traders' road books lack palm anchors.
            if gathering != nil || assembly != nil, case .road = page { return page.offDuty }
            if let place { return PlaceWorkerPage(place).outfit(page) }
            if let post { return PostPage.outfit(page, post, index) }
            return story != nil && index < 2 ? page.offDuty : page
        }
    }
}
