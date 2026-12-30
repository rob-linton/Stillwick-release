import Foundation

extension AmbitionKind {
    var topic: String {
        switch self {
        case .tackle: return "Fishing tackle"
        case .garden: return "A flower garden"
        case .concert: return "Festival music"
        case .teach: return "A pupil to teach"
        case .learn: return "A new skill"
        case .reunion: return "A reunion"
        case .bench: return "A village bench"
        case .care: return "Checking in"
        }
    }

    var emblem: String {
        switch self {
        case .tackle: return "fish"
        case .garden: return "leaf"
        case .concert: return "music.note"
        case .teach: return "book"
        case .learn: return "pencil"
        case .reunion: return "person.2"
        case .bench: return "hammer"
        case .care: return "heart"
        }
    }

    func wish(_ owner: String, _ partner: String) -> String {
        switch self {
        case .tackle: return "\(owner) wanted new fishing tackle and turned to \(partner)."
        case .garden: return "\(owner) hoped to get seeds from \(partner) for a flower garden."
        case .concert: return "\(owner) hoped to arrange music for the festival with \(partner)."
        case .teach: return "\(owner) planned to give \(partner) a lesson."
        case .learn: return "\(owner) wanted to learn from \(partner)."
        case .reunion: return "\(owner) hoped to see \(partner) again."
        case .bench: return "\(owner) planned to make a bench with help from \(partner)."
        case .care: return "\(owner) wanted to see how \(partner) was getting on."
        }
    }
}

extension Ambition {
    var choiceSource: String { learned ? "On-device model" : "Village rules" }
    var settlement: String {
        if cost == 0 { return "No charge" }
        let amount = "\(cost) \(cost == 1 ? "credit" : "credits")"
        switch status {
        case .fulfilled: return "Paid \(amount)"
        case .abandoned: return "No charge"
        default: return "Quoted \(amount)"
        }
    }
}

extension GoalStatus {
    var label: String {
        switch self {
        case .planned: return "Planned"
        case .waiting: return "Waiting"
        case .answered: return "Mail read"
        case .fulfilled: return "Fulfilled"
        case .abandoned: return "Set aside"
        }
    }
}

extension Letter {
    var mailStatus: String {
        if cargo && phase == .read { return "Opened" }
        if cargo && phase == .written { return "Packed" }
        return phase.label
    }
    var mailKind: String { cargo ? "Parcel" : replyTo == nil ? "Letter" : "Reply" }
}

extension MailPhase {
    var label: String {
        switch self {
        case .written: return "Written"
        case .posted: return "Posted"
        case .sorted: return "Sorted"
        case .flying: return "In flight"
        case .delivered: return "Delivered"
        case .read: return "Read"
        case .returned: return "Returned"
        }
    }
}
