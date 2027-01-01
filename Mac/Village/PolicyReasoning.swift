/// The wire carries stable, typed actions. Policy labels are display text only.
extension CouncilChoice {
    var stance: CognitionStance {
        switch self {
        case .nominate: return .councilNominate
        case .accept: return .councilAccept
        case .decline: return .councilDecline
        case .elect: return .councilElect
        case .reject: return .councilReject
        case .challenge: return .councilChallenge
        case .recall: return .councilRecall
        case .retain: return .councilRetain
        case .reserve: return .councilReserve
        case .maintenance: return .councilMaintenance
        case .emergency: return .councilEmergency
        case .rotation: return .councilRotation
        case .fairness: return .councilFairness
        case .thrift: return .councilThrift
        case .winter: return .councilWinter
        case .festival: return .councilFestival
        case .teaching: return .councilTeaching
        case .support: return .councilSupport
        case .oppose: return .councilOppose
        case .repeal: return .councilRepeal
        case .amendEmergency: return .councilAmendEmergency
        case .amendMeals: return .councilAmendMeals
        case .amendWinter: return .councilAmendWinter
        case .amendReview: return .councilAmendReview
        case .acceptTerms: return .councilAcceptTerms
        case .refuseTerms: return .councilRefuseTerms
        case .askEvidence: return .councilAskEvidence
        case .askCost: return .councilAskCost
        case .askDissent: return .councilAskDissent
        case .abstain: return .councilAbstain
        case .extendInquiry: return .councilExtendInquiry
        case .openInquiry: return .councilOpenInquiry
        case .endorseInquiry: return .councilEndorseInquiry
        case .declineInquiry: return .councilDeclineInquiry
        case .recommendRemedy: return .councilRecommendRemedy
        case .clearRecord: return .councilClearRecord
        case .wait: return .councilWait
        }
    }
}

extension CognitionStance {
    var councilChoice: CouncilChoice? { CouncilChoice.allCases.first { $0.stance == self } }
}
