/// Stable labels make an inferred preference replayable and keep every
/// scheduling, consent and payment check with the existing village rules.
enum CognitionKind: String, Codable, Sendable, CaseIterable {
    case negotiation, initiative, response, exchange, reply, household, setback, loss, purpose, consolidation, tomorrow

    var title: String {
        switch self {
        case .negotiation: return "Working out an agreement"
        case .initiative: return "Making a proposal"
        case .response: return "Considering an offer"
        case .exchange: return "A recent meeting"
        case .reply: return "Weighing a reply"
        case .household: return "Household needs"
        case .setback: return "Rethinking a plan"
        case .loss: return "Remembering family"
        case .purpose: return "Personal priorities"
        case .consolidation: return "Sorting memories"
        case .tomorrow: return "Tomorrow’s plans"
        }
    }

    var stances: [CognitionStance] {
        switch self {
        case .negotiation:
            return [.reschedule, .relocate, .shorten, .delegate, .acceptTask, .requestFee, .payFee, .agree,
                    .withdraw, .apologise, .forgive, .distance, .wait]
        case .initiative, .exchange: return [.invite, .offer, .distance]
        case .reply, .response: return [.welcome, .returnHelp, .postpone, .decline]
        case .household: return [.supply, .company, .learn]
        case .setback: return [.learn, .create, .company, .supply]
        case .loss: return [.company, .support, .create]
        case .purpose, .tomorrow: return [.supply, .company, .learn, .support, .create]
        case .consolidation: return [.retain, .release]
        }
    }
}

enum CognitionStance: String, Codable, Sendable {
    case invite, offer, distance, welcome, returnHelp, postpone, decline
    case supply, company, learn, support, create
    case retain, release
    case reschedule, relocate, shorten, delegate, acceptTask, requestFee, payFee
    case agree, withdraw, apologise, forgive, wait

    var phrase: String {
        switch self {
        case .reschedule: return "suggest a different time"
        case .relocate: return "suggest a different street"
        case .shorten: return "suggest a brief greeting instead"
        case .delegate: return "ask a neighbour to bring a spare portion"
        case .acceptTask: return "volunteer a portion of food"
        case .requestFee: return "ask for one coin to supply the food"
        case .payFee: return "agree to pay one coin"
        case .agree: return "accept the revised plan"
        case .withdraw: return "call off the arrangement"
        case .apologise: return "offer an apology"
        case .forgive: return "accept the apology"
        case .wait: return "keep the existing plan"
        case .invite: return "suggest another meeting"
        case .offer: return "offer help when possible"
        case .distance: return "leave some space"
        case .welcome: return "welcome another visit"
        case .returnHelp: return "offer help another day"
        case .postpone: return "agree to meet on a later day"
        case .decline: return "decline the invitation"
        case .supply: return "put household provisions first"
        case .company: return "seek company"
        case .learn: return "practise a skill"
        case .support: return "make time to help a neighbour"
        case .create: return "work on a village project"
        case .retain: return "give this memory more weight"
        case .release: return "give this memory less weight"
        }
    }
}

extension CognitionRecord {
    func text(in lineage: Lineage) -> String? {
        guard let name = lineage.person(actor)?.name else { return nil }
        switch kind {
        case .negotiation, .initiative, .response, .exchange, .reply:
            guard let other = partner.flatMap(lineage.person)?.name else { return nil }
            return "Thinking of \(other), \(name) would \(stance.phrase)."
        case .consolidation:
            guard let evidence else { return nil }
            let weight = stance == .retain ? "more" : "less"
            return "\(name) gives \(weight) weight to \(evidence.subject)."
        case .setback: return "After a setback, \(name) aims to \(stance.phrase)."
        case .loss: return "After a loss, \(name) aims to \(stance.phrase)."
        case .household: return "With supplies low, \(name) aims to \(stance.phrase)."
        case .tomorrow: return "Tomorrow, \(name) aims to \(stance.phrase)."
        case .purpose: return "\(name) now intends to \(stance.phrase)."
        }
    }
}

private extension CognitionEvidence {
    var subject: String {
        switch kind {
        case .gave: return "a favour they did"
        case .received: return "help they received"
        case .company: return "time spent together"
        case .rivalry: return "a disappointing exchange"
        case .promise: return "an earlier plan"
        case .fulfilled: return "a plan that worked out"
        case .setback: return "a plan that fell through"
        case .loss: return "a recent loss"
        case .lesson: return "a shared lesson"
        case .shortage: return "a shortage at home"
        case .place: return "a visit to a village project"
        }
    }
}
