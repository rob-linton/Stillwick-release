/// Private inputs for a small GPU stress test. Only one resident's estimates
/// and own reserves may leave the simulation. No other household's balance,
/// memory or reasons for declining appear here.
struct AgreementForecast: Equatable, Encodable, Sendable {
    struct Option: Equatable, Encodable, Sendable {
        let reliability, willingness: Int
        let portions, coins: Int
    }
    let spare, savings: Int
    let actions: [Option?]

    init?(_ issue: CognitionIssue, choices: [CognitionStance], actor: Int, in state: VillageState) {
        guard state.social.adaptive, issue.kind.isConversation,
              let partner = issue.partner, let account = state.homes.account(for: actor) else { return nil }
        let tick = state.neighbourhood.revision * NeighbourShift.midpoint
        let view = state.social.inference(actor, about: partner, at: tick)
        let offer = issue.negotiation.flatMap { key in state.social.commitments.last { $0.id == key.id } }
        let supplying = offer?.kind == .share && offer?.actor == actor && offer?.helper == nil
        spare = min(8, account.spare)
        savings = min(8, account.coins)
        actions = choices.map { stance -> Option? in
            var reliability = view.reliability, willingness = view.affinity
            var portions = 0, coins = 0
            switch stance {
            case .distance, .withdraw, .decline: return nil
            case .reschedule, .relocate, .shorten: portions = supplying ? 1 : 0
            case .delegate:
                guard let helper = issue.negotiation?.helper else { return nil }
                let carrier = state.social.inference(actor, about: helper, at: tick)
                reliability = min(reliability, carrier.reliability)
                willingness = min(willingness, carrier.affinity)
            case .acceptTask, .requestFee: portions = 1
            case .payFee: coins = 1
            case .offer: portions = state.homes.canGive(from: actor, to: partner) ? 1 : 0
            case .wait, .agree, .welcome, .returnHelp, .postpone:
                // We already have the other party's offer, or a standing agreement.
                willingness = 100
                portions = supplying ? 1 : 0
            case .invite: break
            default: return nil
            }
            return Option(reliability: reliability, willingness: willingness, portions: portions, coins: coins)
        }
        guard actions.contains(where: { $0 != nil }) else { return nil }
    }
}
