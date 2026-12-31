/// Keep saved legacy speech readable. A newly generated line additionally
/// has to fit the *specific* public choice the other person will see.
extension DialogueCue {
    func grounded(_ line: String, for stance: CognitionStance, choice: Int, aim: MindAim) -> Bool {
        guard Self.accepts(line, for: stance), asks.indices.contains(choice),
              let instruction = asks[choice][aim.rawValue] ?? asks[choice]["any"] else { return false }
        return Self.consistent(line, with: stance, instruction: instruction)
    }

    // A bare acceptance must not add a task of its own. Keep a limited
    // vocabulary for this one turn, whose topic can be any revised plan.
    private static let assent: Set<String> = [
        "yes", "gladly", "absolutely", "agreed", "sure", "of", "course", "happy", "perfect", "lovely",
        "i", "you", "we", "me", "my", "your", "us", "it", "that", "this", "ll", "s", "d", "a", "the",
        "to", "with", "for", "on", "as", "in", "and", "let", "try", "accept", "agree", "do", "go",
        "can", "works", "sounds", "suits", "will", "is", "be", "fine", "well", "great", "good", "better",
        "new", "revised", "change", "arrangement", "plan", "idea", "suggestion", "instead", "then",
        "thanks", "thank", "very", "much", "kindly", "indeed"
    ]

    static func consistent(_ line: String, with stance: CognitionStance, instruction: String = "") -> Bool {
        let words = Set(line.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init))
        func mentions(_ options: String...) -> Bool { !words.isDisjoint(with: options) }
        let question = line.last == "?"
        if [.reschedule, .relocate, .shorten, .wait, .agree].contains(stance),
           mentions("tomorrow", "today", "tonight", "morning", "afternoon", "evening", "yesterday") { return false }
        if instruction.contains("Ask a question") || [.reschedule, .relocate, .shorten, .delegate].contains(stance) {
            guard question else { return false }
        }
        if stance != .requestFee && stance != .payFee && mentions("coin", "price", "payment") { return false }
        if ![.withdraw, .decline, .apologise].contains(stance) &&
            mentions("no", "never", "cannot", "refuse", "decline", "not") { return false }
        switch stance {
        case .invite, .offer:
            if instruction.contains("tea") { return mentions("tea", "teapot", "cuppa") }
            if instruction.contains("walk") { return mentions("walk", "stroll", "wander", "walking") }
            return mentions("food", "meal", "portion", "bread", "lunch", "supper", "dinner")
        case .reschedule: return mentions("time", "later", "earlier", "tomorrow", "reschedule", "when")
        case .relocate: return mentions("street", "lane", "somewhere", "elsewhere", "place")
        case .shorten: return mentions("hi", "hello", "wave", "greeting", "brief", "quick", "short")
        case .delegate: return mentions("neighbour", "neighbor", "someone", "another", "else")
        case .requestFee, .payFee:
            let lower = line.lowercased()
            return (lower.contains("one coin") || lower.contains("a coin")) &&
                !mentions("two", "three", "more", "extra", "now", "advance", "upfront",
                          "loan", "lend", "borrow", "interest", "repay", "lending", "debt") &&
                (stance == .requestFee ? question : !question)
        case .acceptTask:
            // The interlocutor is the sponsor. The recipient lives in a third household.
            return !question && !mentions("you", "your", "yours") &&
                mentions("bring", "share", "food", "portion", "help", "deliver")
        case .agree:
            return !question && mentions("yes", "gladly", "sure", "agreed", "absolutely") && words.isSubset(of: assent)
        case .welcome: return !question && mentions("yes", "gladly", "sure", "agreed", "love", "delighted")
        case .apologise: return mentions("sorry", "apologise", "apologize", "forgive", "apologies")
        case .forgive: return mentions("forgive", "forgiven", "alright", "fine", "okay", "accepted", "worries")
        case .withdraw, .decline: return mentions("cancel", "off", "decline", "sorry", "cannot", "pass", "no") ||
            line.lowercased().replacingOccurrences(of: "’", with: "'").contains("can't")
        case .wait: return mentions("original", "keep", "same", "planned", "stick")
        case .returnHelp: return mentions("help", "return", "repay", "favour", "favor")
        case .postpone: return true
        default: return false
        }
    }
}
