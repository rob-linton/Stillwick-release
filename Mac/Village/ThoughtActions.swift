extension VillageDecision {
    /// Reconstruct the menu at the boundary before exposing any personal
    /// information. A matching label count alone cannot establish identity.
    func thoughtCount(in state: VillageState) -> Int? {
        switch self {
        case .place(let r): return PlaceRequest(state) == r ? r.sites.count : nil
        case .morning(let r): return GoalRequest(state) == r ? r.offers.count : nil
        case .neighbours(let r): return StoryRequest(state) == r ? r.plan.options.count : nil
        case .lunch(let r): return HelpRequest(state) == r ? r.plan.options.count : nil
        case .tea(let r): return TeaRequest(state) == r ? r.options.count : nil
        }
    }

    var thoughtQuestion: String {
        switch self {
        case .place: return "Where should the visitor go this morning?"
        case .morning: return "Which plan should the writer start? Paid plans may have to wait for savings."
        case .neighbours: return "Which encounter should happen next?"
        case .lunch: return "How should the baker use the lunch hour? A delivery uses market bread."
        case .tea: return "Who should the host invite to tea?"
        }
    }

    /// Describe the proposal itself. Its eligibility criteria, such as
    /// another household's supplies or a loss, stay with the simulation.
    func thoughtAction(_ i: Int, _ action: MindChoice.Opportunity, names: [Int: String],
                       state: VillageState) -> String? {
        guard let a = names[action.actor] else { return nil }
        let proposal: ThoughtAction
        switch self {
        case .place:
            guard let site = state.places.sites.first(where: { $0.id == action.site }) else { return nil }
            proposal = .place(site.kind)
        case .morning(let r): proposal = .morning(r.offers[i].kind)
        case .neighbours(let r): proposal = .neighbours(r.plan.options[i].kind)
        case .lunch: proposal = .lunch
        case .tea: proposal = .tea
        }
        return proposal.text(a, action.other.flatMap { names[$0] })
    }
}

/// Use the same finite vocabulary for a live prompt and a restored plan.
enum ThoughtAction {
    case place(PlaceKind), morning(AmbitionKind), neighbours(StoryKind), lunch, tea

    static func candidates(hour: Int) -> [Self] {
        switch hour {
        case 5: return PlaceKind.allCases.filter { $0 != .festival }.map(Self.place)
        case 6: return AmbitionKind.allCases.map(Self.morning)
        case HelpRequest.hour: return [.lunch]
        case 18: return [.tea]
        default:
            guard StoryPlan.hours.contains(hour + 1) else { return [] }
            return StoryKind.allCases.filter { !$0.gathering && $0 != .traveller }.map(Self.neighbours)
        }
    }

    func text(_ a: String, _ b: String?) -> String? {
        switch self {
        case .place(let kind):
            guard b == nil else { return nil }
            return "\(a) visits the \(kind.title.lowercased())"
        case .morning(let kind):
            guard let b else { return nil }
            let plan: String
            switch kind {
            case .tackle: plan = "\(a) asks \(b) for fishing tackle"
            case .garden: plan = "\(a) asks \(b) for garden seeds"
            case .concert: plan = "\(a) plans a concert with \(b)"
            case .teach: plan = "\(a) offers \(b) a lesson"
            case .learn: plan = "\(a) asks \(b) for a lesson"
            case .reunion: plan = "\(a) plans a reunion with \(b)"
            case .bench: plan = "\(a) asks \(b) for bench supplies"
            case .care: plan = "\(a) plans to check in on \(b)"
            }
            guard kind.price > 0 else { return plan }
            return plan + (kind.price == 1 ? " (1 coin)" : " (\(kind.price) coins)")
        case .neighbours(let kind):
            guard let b else { return nil }
            switch kind {
            case .walk: return "\(a) takes a walk with \(b)"
            case .wave: return "\(a) waves to \(b)"
            case .tea: return "\(a) shares tea with \(b)"
            case .comfort: return "\(a) offers comfort to \(b)"
            case .escort: return "\(a) accompanies \(b) on a walk"
            case .flowers: return "\(a) brings flowers to \(b)"
            case .share: return "\(a) shares a portion with \(b)"
            case .repay: return "\(a) brings a food gift to \(b)"
            case .picnic: return "\(a) joins \(b) for a picnic"
            case .lanterns: return "\(a) and \(b) gather by the lanterns"
            case .feast: return "\(a) shares the harvest with \(b)"
            case .fireside: return "\(a) joins \(b) by the fire"
            case .traveller: return "\(a) welcomes \(b)"
            case .rivalry: return "\(a) gives \(b) a cool greeting"
            }
        case .lunch:
            guard let b else { return "\(a) works at the bakery counter" }
            return "\(a) delivers a loaf to \(b)"
        case .tea:
            guard let b else { return nil }
            return "\(a) invites \(b) to tea"
        }
    }
}
