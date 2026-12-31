import Foundation

extension CognitionKind {
    var isConversation: Bool {
        self == .initiative || self == .response || self == .exchange || self == .reply
    }
}

/// This is the entire input for a spoken turn. A new model cache sees a
/// shared event and the public intent, never the reasoning or the reply text.
struct DialogueCue: Equatable, Encodable, Sendable {
    let topic: String
    let tone: String
    let asks: [[String: String]]

    init?(issue: CognitionIssue, voice: MindTraits, choices: [CognitionStance],
          actor: Int, in state: VillageState) {
        guard issue.kind.isConversation, let partner = issue.partner else { return nil }
        if let signal = issue.signal {
            let invitation = state.social.commitments.last {
                $0.actor == partner && $0.partner == actor && $0.status == .proposed &&
                    $0.evidence == issue.evidence?.tick
            }
            switch invitation?.kind {
            case .tea: topic = "A neighbour invites you to tea."
            case .walk: topic = "A neighbour asks you to walk together."
            case .share: topic = "A neighbour offers you some food."
            default: topic = signal == .offer ? "A neighbour offers to help you." : "A neighbour asks to meet up."
            }
        } else {
            switch issue.evidence?.kind {
            case .received: topic = "This neighbour helped you."
            case .gave: topic = "You helped this neighbour."
            case .rivalry: topic = "You had a disagreement."
            case .lesson: topic = "You shared a lesson."
            case .place: topic = "You met while visiting a village project."
            case .fulfilled: topic = "Your plan together worked out."
            case .company: topic = "You spent time together."
            default: topic = "You are approaching a neighbour."
            }
        }
        tone = voice.caution > 68 ? "tentative" : voice.sociability > 65 ? "cheerful" :
               voice.generosity > 65 ? "warm" : "plain-spoken"
        let canGive = state.homes.canGive(from: actor, to: partner)
        asks = choices.map { stance in
            switch stance {
            case .invite, .offer:
                var prompts = [String: String]()
                for aim in MindAim.allCases {
                    let action = SocialLedger.activity(stance: stance, aim: aim, canGive: canGive)
                    switch action {
                    case .tea: prompts[aim.rawValue] = "Invite them to tea. Ask a question."
                    case .walk: prompts[aim.rawValue] = "Invite them for a walk. Ask a question."
                    case .share: prompts[aim.rawValue] = "Offer to share your food. Ask a question."
                    default: break
                    }
                }
                return prompts
            case .welcome: return ["any": "Say yes with pleasure. Start with Yes."]
            case .postpone: return ["any": "Accept but request another day."]
            case .decline: return ["any": "Politely decline their suggestion."]
            case .returnHelp: return ["any": "Accept and offer to help in return."]
            default: return [:]
            }
        }
    }

    /// Public dialogue is presentation only. Keep malformed text out of the
    /// UI, save and local acknowledgement. A missing line never creates one.
    static func accepts(_ text: String, for stance: CognitionStance) -> Bool {
        guard [.invite, .offer, .welcome, .returnHelp, .postpone, .decline].contains(stance),
              (4...180).contains(text.utf8.count), let last = text.last, ".!?".contains(last),
              text.first?.isLetter == true,
              text.allSatisfy({ $0.isLetter || " ,’'-–—.!?".contains($0) }),
              text.split(separator: " ").count <= 26 else { return false }
        let lower = text.lowercased()
        guard !["as an ai", "language model", "instruction", "http", "system prompt",
                "tokens", "rating", "confidence", "coins", "commitment id"].contains(where: lower.contains)
        else { return false }
        switch stance {
        case .invite, .offer: return last == "?"
        case .decline: return !lower.hasPrefix("yes") && !lower.contains("love to join")
        case .postpone: return ["later", "another", "tomorrow", "other day", "instead"].contains(where: lower.contains)
        case .welcome, .returnHelp:
            return !["no,", "decline", "not sure", "not ready", "can't", "can’t", "cannot", "sorry", "but "]
                .contains(where: lower.contains)
        default: return true
        }
    }
}
