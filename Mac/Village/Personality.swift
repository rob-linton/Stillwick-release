/// Stable identities include the original two people, whose continuous
/// workshop route is independent of the shop appointments.
enum Person: Int, Codable, CaseIterable {
    case apprentice, smith, baker, fruit, post, fisher, elder, child, merchant, tea

    init(_ n: Neighbour) {
        switch n {
        case .baker: self = .baker
        case .fruit: self = .fruit
        case .post: self = .post
        case .fisher: self = .fisher
        case .elder: self = .elder
        case .child: self = .child
        case .merchant: self = .merchant
        case .tea: self = .tea
        }
    }

    /// Dispositions belong to the cast. An update must not roll a new
    /// personality just because the person moved to another street.
    var character: Personality {
        switch self {
        // Social, generous, curious, patient, ambitious, loyal, habitual.
        case .apprentice: return .init(6, 7, 9, 5, 8, 7, 3, .bridge, .explore)
        case .smith:      return .init(3, 8, 4, 9, 6, 9, 9, .forge, .teach)
        case .baker:      return .init(7, 9, 3, 7, 6, 8, 8, .oven, .share)
        case .fruit:      return .init(9, 7, 7, 4, 8, 5, 5, .garden, .grow)
        case .post:       return .init(8, 6, 9, 4, 5, 7, 3, .bridge, .explore)
        case .fisher:     return .init(3, 7, 5, 9, 4, 9, 8, .river, .watch)
        case .elder:      return .init(6, 8, 4, 9, 2, 9, 9, .river, .teach)
        case .child:      return .init(8, 5, 10, 2, 6, 7, 1, .river, .explore)
        case .merchant:   return .init(7, 4, 6, 3, 9, 5, 4, .square, .trade)
        case .tea:        return .init(8, 9, 7, 8, 4, 8, 6, .garden, .share)
        }
    }
}

struct Personality: Equatable {
    enum Place { case river, bridge, square, oven, forge, garden }
    enum Pleasure { case teach, watch, share, explore, grow, trade }
    let sociability, generosity, curiosity, patience, ambition, loyalty, routine: Int
    let place: Place, pastime: Pleasure

    init(_ social: Int, _ generous: Int, _ curious: Int, _ patient: Int, _ driven: Int,
         _ loyal: Int, _ habit: Int, _ place: Place, _ pastime: Pleasure) {
        sociability = social
        generosity = generous
        curiosity = curious
        patience = patient
        ambition = driven
        loyalty = loyal
        routine = habit
        self.place = place
        self.pastime = pastime
    }
}
