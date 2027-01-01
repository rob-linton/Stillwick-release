enum CouncilPolicy: String, Codable, CaseIterable {
    case maintenance, emergency, rotation, fairness, reserve, thrift, winter, festival, teaching

    var title: String {
        switch self {
        case .maintenance: return "Maintenance first"
        case .emergency: return "Reopen closed sites"
        case .rotation: return "Rotate between streets"
        case .fairness: return "Share the cost"
        case .reserve: return "Repair reserve"
        case .thrift: return "Protect household savings"
        case .winter: return "Winter stores"
        case .festival: return "Protect the lantern festival"
        case .teaching: return "Support young readers"
        }
    }

    var effect: String {
        switch self {
        case .maintenance: return "Give repairs a head start over new construction."
        case .emergency: return "Move closed sites to the front of the repair queue."
        case .rotation: return "Favour a different street from the last order."
        case .fairness: return "Give homes that paid for either of the last two orders a break."
        case .reserve: return "Set aside a coin per order to reimburse emergency repairs."
        case .thrift: return "Keep four coins after meals in each contributing home."
        case .winter: return "Favour the pier and bakery. Keep three coins after meals in autumn and winter."
        case .festival: return "Give work at the festival site priority."
        case .teaching: return "Give work on the lending library priority."
        }
    }
}

enum CouncilChoice: String, Codable, CaseIterable {
    case nominate, accept, decline, elect, reject, challenge, recall, retain
    case maintenance, emergency, rotation, fairness, reserve, thrift, winter, festival, teaching
    case support, oppose, repeal, wait
    case amendEmergency, amendMeals, amendWinter, amendReview, acceptTerms, refuseTerms
    case askEvidence, askCost, askDissent, abstain
    case openInquiry, endorseInquiry, declineInquiry, recommendRemedy, clearRecord, extendInquiry

    var policy: CouncilPolicy? { CouncilPolicy(rawValue: rawValue) }
    var label: String {
        switch self {
        case .nominate: return "Nominate this neighbour"
        case .accept: return "Stand for election"
        case .decline: return "Decline to stand"
        case .elect: return "Vote for this candidate"
        case .reject: return "Vote against this candidate"
        case .challenge: return "Seek a recall vote"
        case .recall: return "Remove this representative"
        case .retain: return "Keep this representative"
        case .support: return "Back the motion"
        case .oppose: return "Oppose the motion"
        case .repeal: return "Propose ending the rule"
        case .acceptTerms: return "Accept terms and reopen voting"
        case .refuseTerms: return "Keep the original terms"
        case .amendEmergency, .amendMeals, .amendWinter, .amendReview:
            return "Propose " + (condition?.title.lowercased() ?? "a change")
        case .askEvidence, .askCost, .askDissent: return question?.title ?? "Ask for evidence"
        case .abstain: return "Abstain from this ballot"
        case .openInquiry: return "Request a public inquiry"
        case .endorseInquiry: return "Commission a review"
        case .declineInquiry: return "Decline this inquiry"
        case .recommendRemedy: return "Recommend a new trial"
        case .extendInquiry: return "Consult one more witness"
        case .clearRecord: return "Report no case for change"
        case .wait: return "Wait"
        default: return policy?.title ?? ""
        }
    }
}

struct CouncilIssue: Equatable {
    let id, revision, partner, actor, slot: Int
    let choices: [CouncilChoice]
    let context, topic: String
    let priority: Int
    let policy: CouncilPolicy?
    let peer: PlacePerson
    let preferred: CouncilChoice
    let reason: String
    var condition: CouncilCondition?
    var alternative: CouncilCondition?
    var inquiry: InquiryOffer?
}
