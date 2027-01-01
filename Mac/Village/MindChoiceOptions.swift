extension MindChoice {
    /// Convert menu indices into personal opportunities. Resolve occupations
    /// against today's living holders. Nobody inherits a predecessor's mind.
    struct Opportunity {
        let actor: Int
        let other: Int?
        let aim: MindAim
        var privateNeed: Double?
        var price = 0
        var portion = false
        var place: PlaceFeatures?
        var site: Int?
        var rivalry = false
        var project: AmbitionKind?
    }

    static func opportunities(_ menu: VillageDecision, _ choice: ForecastChoice,
                              in state: VillageState) -> [Opportunity] {
        let i = choice.label, line = state.lineage
        switch menu {
        case .place(let request):
            guard request.sites.indices.contains(i), request.options.indices.contains(i),
                  let site = state.places.sites.first(where: { $0.id == request.sites[i] }) else { return [] }
            let aim: MindAim
            switch site.kind {
            case .library, .clock: aim = .learn
            case .bench, .tree, .festival: aim = .connect
            case .pier, .bakery: aim = .provide
            case .garden: aim = .create
            }
            // A remembered companion is evidence of a prior shared visit.
            // Do not predict that the same person will be there again.
            return [Opportunity(actor: request.person, other: nil, aim: aim, place: request.options[i], site: site.id)]
        case .morning(let request):
            guard request.offers.indices.contains(i), request.options.indices.contains(i) else { return [] }
            let offer = request.offers[i]
            return [Opportunity(actor: offer.owner, other: offer.partner, aim: offer.kind.mindAim,
                                privateNeed: offer.kind == .care ? request.options[i].inputs[2] : nil,
                                price: offer.kind.price, project: offer.kind)]
        case .neighbours(let request):
            guard let story = request.choice(at: i)?.proposal, story.cast.count >= 2 else { return [] }
            let care = story.kind.transfers || story.kind == .comfort
            return [Opportunity(actor: story.cast[0], other: story.cast[1], aim: care ? .support : .connect,
                                privateNeed: story.kind.transfers ? request.goals[i].need : nil,
                                portion: story.kind.transfers, rivalry: story.kind == .rivalry)]
        case .lunch(let request):
            guard let baker = line.holder(.baker), request.plan.options.indices.contains(i) else { return [] }
            guard let role = request.plan.options[i].recipient else {
                return [Opportunity(actor: baker.id, other: nil, aim: .provide)]
            }
            guard let recipient = line.holder(role.role) else { return [] }
            // Market stock has already been checked. This loaf does not
            // reduce the baker's private family stores.
            return [Opportunity(actor: baker.id, other: recipient.id, aim: .support)]
        case .tea(let request):
            guard let tea = line.holder(.tea), Invitation.guests.indices.contains(i),
                  let guest = line.holder(Invitation.guests[i].role) else { return [] }
            var options = [Opportunity(actor: tea.id, other: guest.id, aim: .connect)]
            if let j = choice.visit {
                guard request.visits.indices.contains(j) else { return [] }
                let visit = request.visits[j]
                let aim: MindAim = visit.activity == .help ? .support : visit.activity == .lesson ? .learn : .connect
                options.append(Opportunity(actor: visit.host, other: visit.guest, aim: aim))
            }
            return options
        }
    }
}
