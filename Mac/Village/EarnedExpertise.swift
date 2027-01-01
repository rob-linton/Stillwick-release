/// Evidence accumulates by individual and subject, never by occupation or
/// family. Two prior successes and two prior misses temper the first result.
struct EarnedExpertise: Codable, Equatable {
    let person: PlacePerson
    private var attempts = Array(repeating: 0, count: InquirySubject.allCases.count)
    private var hits = Array(repeating: 0, count: InquirySubject.allCases.count)
    private(set) var corrections = 0

    init(_ person: PlacePerson) { self.person = person }

    var total: Int { attempts.reduce(0, +) }
    var best: InquirySubject? {
        InquirySubject.allCases.filter { samples($0) > 0 }.max { score($0) < score($1) }
    }

    func samples(_ subject: InquirySubject) -> Int {
        let i = InquirySubject.allCases.firstIndex(of: subject)!
        return attempts.indices.contains(i) ? attempts[i] : 0
    }

    func score(_ subject: InquirySubject) -> Int {
        let i = InquirySubject.allCases.firstIndex(of: subject)!
        guard hits.indices.contains(i), valid else { return 50 }
        return (hits[i] + 2) * 100 / (attempts[i] + 4)
    }

    mutating func learn(_ subject: InquirySubject, correct: Bool, revised: Bool) {
        let i = InquirySubject.allCases.firstIndex(of: subject)!
        attempts[i] += 1
        if correct {
            hits[i] += 1
            if revised { corrections += 1 }
        }
    }

    var valid: Bool {
        attempts.count == InquirySubject.allCases.count && hits.count == attempts.count &&
            zip(attempts, hits).allSatisfy { (0...1_000_000_000).contains($0) && (0...$0).contains($1) } &&
            (0...hits.reduce(0, +)).contains(corrections)
    }
}

extension InquiryLedger {
    /// Score only a completed trial. A repeal supplies no measurement of
    /// whether the abandoned trial would have met its original target.
    mutating func learn(_ review: CouncilReview, in council: VillageCouncil, line: [Villager]) {
        let term = review.term
        guard review.tick > (lastReview ?? 0) else { return }
        lastReview = review.tick
        guard VillageDate(ticks: review.tick).day == term.reviewDay else { return }
        for person in term.supporters + term.opponents where line.contains(where: { $0.id == person.id }) {
            if !expertise.contains(where: { $0.person == person }) { expertise.append(EarnedExpertise(person)) }
            guard let i = expertise.firstIndex(where: { $0.person == person }) else { continue }
            let changed = council.events.contains {
                $0.id == term.id && $0.actor == person && $0.changed && $0.tick >= (term.amendment?.decided ?? 0)
            }
            expertise[i].learn(term.policy.subject, correct: term.supporters.contains(person) == review.success,
                               revised: changed)
        }
    }

    func skill(_ speaker: Int, for rule: CouncilPolicy) -> Int {
        expertise.first { $0.person.id == speaker }?.score(rule.subject) ?? 50
    }
}

extension VillageCouncil {
    /// A shared tally quoted by several residents is just one source.
    /// Bare agreement supplies no corroboration, even from a friend.
    func independentClaims(_ speakers: [PlacePerson], on item: CouncilMotion) -> Int {
        let start = item.amendment?.accepted == true ? item.amendment?.decided ?? 0 : 0
        return Set(speakers.compactMap { speaker in
            events.last { $0.id == item.id && $0.actor == speaker && $0.tick > start && $0.kind == .argument }?.argument
        }).count
    }

    func credentials(_ speaker: PlacePerson, on policy: CouncilPolicy) -> String {
        guard mode.usesExpertise, let track = inquiries?.expertise.first(where: { $0.person == speaker }),
              track.samples(policy.subject) > 0 else { return "" }
        return " \(speaker.name) on \(policy.subject.title.lowercased()) · \(track.score(policy.subject))/100 from \(track.samples(policy.subject)) reviewed votes."
    }
}
