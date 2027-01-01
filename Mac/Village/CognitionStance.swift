/// Stable labels make an inferred preference replayable and keep every
/// scheduling, consent and payment check with the existing village rules.
enum CognitionKind: String, Codable, Sendable, CaseIterable {
    case council, civic, negotiation, initiative, response, exchange, reply, household, setback, loss, purpose, consolidation, tomorrow

    var isPublicDecision: Bool { self == .civic || self == .council }

    var title: String {
        switch self {
        case .council: return "Council deliberation"
        case .civic: return "Planning public work"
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
        case .council: return CouncilChoice.allCases.map(\.stance)
        case .civic: return CollectiveChoice.allCases.map(\.stance)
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
    case councilNominate, councilAccept, councilDecline, councilElect
    case councilReject, councilChallenge, councilRecall, councilRetain
    case councilReserve, councilMaintenance, councilEmergency, councilRotation, councilFairness
    case councilThrift, councilWinter, councilFestival, councilTeaching
    case councilSupport, councilOppose, councilRepeal, councilWait
    case councilAmendEmergency, councilAmendMeals, councilAmendWinter, councilAmendReview
    case councilAcceptTerms, councilRefuseTerms, councilAskEvidence, councilAskCost, councilAskDissent, councilAbstain
    case councilExtendInquiry, councilOpenInquiry, councilEndorseInquiry, councilDeclineInquiry, councilRecommendRemedy, councilClearRecord
    case civicPostpone, civicAgree, civicDecline
    case civicPropose, civicBack, civicObject, civicFund, civicSupply, civicWork, civicWithdraw, civicWait
    case invite, offer, distance, welcome, returnHelp, postpone, decline
    case supply, company, learn, support, create
    case retain, release
    case reschedule, relocate, shorten, delegate, acceptTask, requestFee, payFee
    case agree, withdraw, apologise, forgive, wait

    var phrase: String {
        switch self {
        case .councilNominate: return CouncilChoice.nominate.label
        case .councilAccept: return CouncilChoice.accept.label
        case .councilDecline: return CouncilChoice.decline.label
        case .councilElect: return CouncilChoice.elect.label
        case .councilReject: return CouncilChoice.reject.label
        case .councilChallenge: return CouncilChoice.challenge.label
        case .councilRecall: return CouncilChoice.recall.label
        case .councilRetain: return CouncilChoice.retain.label
        case .councilReserve: return CouncilChoice.reserve.label
        case .councilMaintenance: return CouncilChoice.maintenance.label
        case .councilEmergency: return CouncilChoice.emergency.label
        case .councilRotation: return CouncilChoice.rotation.label
        case .councilFairness: return CouncilChoice.fairness.label
        case .councilThrift: return CouncilChoice.thrift.label
        case .councilWinter: return CouncilChoice.winter.label
        case .councilFestival: return CouncilChoice.festival.label
        case .councilTeaching: return CouncilChoice.teaching.label
        case .councilSupport: return CouncilChoice.support.label
        case .councilOppose: return CouncilChoice.oppose.label
        case .councilRepeal: return CouncilChoice.repeal.label
        case .councilAmendEmergency: return CouncilChoice.amendEmergency.label
        case .councilAmendMeals: return CouncilChoice.amendMeals.label
        case .councilAmendWinter: return CouncilChoice.amendWinter.label
        case .councilAmendReview: return CouncilChoice.amendReview.label
        case .councilAcceptTerms: return CouncilChoice.acceptTerms.label
        case .councilRefuseTerms: return CouncilChoice.refuseTerms.label
        case .councilAskEvidence: return CouncilChoice.askEvidence.label
        case .councilAskCost: return CouncilChoice.askCost.label
        case .councilAskDissent: return CouncilChoice.askDissent.label
        case .councilAbstain: return CouncilChoice.abstain.label
        case .councilExtendInquiry: return CouncilChoice.extendInquiry.label
        case .councilOpenInquiry: return CouncilChoice.openInquiry.label
        case .councilEndorseInquiry: return CouncilChoice.endorseInquiry.label
        case .councilDeclineInquiry: return CouncilChoice.declineInquiry.label
        case .councilRecommendRemedy: return CouncilChoice.recommendRemedy.label
        case .councilClearRecord: return CouncilChoice.clearRecord.label
        case .councilWait: return CouncilChoice.wait.label
        case .civicPostpone: return "ask to delay the order by one day"
        case .civicAgree: return "accept a later order and keep the pledge"
        case .civicDecline: return "decline the delay and release the pledge"
        case .civicPropose: return "open this proposal for discussion"
        case .civicBack: return "support the proposal without a pledge"
        case .civicObject: return "oppose the proposal"
        case .civicFund: return "pledge one coin to fund the work"
        case .civicSupply: return "pledge one coin for materials"
        case .civicWork: return "volunteer to do the skilled work"
        case .civicWithdraw: return "withdraw support and pledges"
        case .civicWait: return "wait without making a new commitment"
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
        case .council:
            return "\(name) considered the council question and chose “\(stance.phrase)”."
        case .civic:
            guard let agreement else { return nil }
            return "On proposal #\(agreement), \(name) chose to \(stance.phrase)."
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
