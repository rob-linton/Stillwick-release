/// A frozen menu from the village owner. The same inputs serve the live
/// worker and its forecasts. Only apply(to:) can commit a real choice.
enum VillageDecision {
    case place(PlaceRequest)
    case morning(GoalRequest)
    case neighbours(StoryRequest)
    case lunch(HelpRequest)
    case tea(TeaRequest)

    init?(_ state: VillageState) {
        if let place = PlaceRequest(state) { self = .place(place) }
        else if let goal = GoalRequest(state) { self = .morning(goal) }
        else if let lunch = HelpRequest(state) { self = .lunch(lunch) }
        else if let story = StoryRequest(state) { self = .neighbours(story) }
        else if let tea = TeaRequest(state) { self = .tea(tea) }
        else { return nil }
    }

    func decide(_ judge: ([TeaFeatures]) -> Int?) -> (Int?, Int?) {
        guard !Task.isCancelled else { return (nil, nil) }
        switch self {
        case let .place(request): return (PlaceFeatures.rank(request.options), nil)
        case let .morning(request): return (GoalFeatures.rank(request.options), nil)
        case let .neighbours(request): return (PersonalGoals.rank(request.goals), nil)
        case let .lunch(request):
            return (HelpFeatures.rank(request.plan.options.map(\.features)), nil)
        case let .tea(request):
            let label = judge(request.options)
            let visit = label == nil ? nil : Self.teaRank(request.visits.map(\.input))
            return (label, visit)
        }
    }

    func apply(to agent: inout VillageAgent, label: Int, visit: Int?) -> Bool {
        switch self {
        case let .place(request): return agent.accept(request, label: label)
        case let .morning(request): return agent.accept(request, label: label)
        case let .neighbours(request): return agent.accept(request, label: label)
        case let .lunch(request): return agent.accept(request, label: label)
        case let .tea(request): return agent.accept(request, label: label, visit: visit)
        }
    }

    static func teaRank(_ inputs: [TeaFeatures]) -> Int? {
        guard inputs.count == Invitation.guests.count else { return nil }
        let scores = inputs.map(TeaRanker.score)
        guard !Task.isCancelled, let best = scores.max(), scores.allSatisfy(\.isFinite),
              scores.filter({ $0 == best }).count == 1 else { return nil }
        return scores.firstIndex(of: best)
    }
}
