struct InquiryOffer: Equatable {
    let id: Int
    let subject: InquirySubject
    let before: Int
    var appointee: PlacePerson?
}

extension CouncilChoice {
    var isInquiry: Bool {
        switch self {
        case .openInquiry, .endorseInquiry, .declineInquiry, .recommendRemedy, .clearRecord, .extendInquiry: return true
        default: return false
        }
    }
}

extension VillageCouncil {
    func inquiryMenu(_ resident: Villager, traits: MindTraits,
                     in state: VillageState, at tick: Int) -> CouncilIssue? {
        guard let ledger = inquiries, !seats.isEmpty,
              ledger.events.last?.tick != tick else { return nil }
        let person = PlacePerson(resident)
        func question(_ proposal: InquiryOffer, peer: PlacePerson, topic: String, facts: String,
                      choices: [CouncilChoice], preferred: CouncilChoice) -> CouncilIssue {
            let remedy = proposal.subject.remedy
            let detail = facts + " Proposed trial. " + remedy.effect + " " + remedy.cost
            var menu = issue(resident.id, slot: state.neighbourhood.revision, peer: peer, topic: topic,
                             detail: detail, choices: choices, priority: 114, preferred: preferred, policy: remedy)
            menu.inquiry = proposal
            return menu
        }
        if let file = ledger.active {
            let topic = "Inquiry #\(file.id) · \(file.subject.title)."
            var offer = InquiryOffer(id: file.id, subject: file.subject, before: file.before)
            switch file.phase {
            case .petition:
                guard person != file.reporter, seats.contains(where: { $0.person == person }),
                      let appointee = ledger.investigator(for: file, appointedBy: person, in: state) else { return nil }
                offer.appointee = appointee
                let confidence = traits.curiosity + traits.generosity + min(22, file.before / file.subject.threshold * 5)
                let detail = "Two dates with \(file.before) \(file.subject.unit). " +
                    "Appoint \(appointee.name) to investigate without promising a change?" + credentials(appointee, on: file.policy)
                return question(offer, peer: file.reporter, topic: topic, facts: detail,
                                choices: [.endorseInquiry, .declineInquiry],
                                preferred: confidence >= 68 ? .endorseInquiry : .declineInquiry)
            case .assessed:
                guard person == file.investigator, let after = file.after,
                      tick - file.updated >= 4 * NeighbourShift.duration else { return nil }
                let history = ledger.events.filter { $0.id == file.id }.suffix(4).map(\.note).joined(separator: " ")
                let evidence = "\(file.before) then \(after) \(file.subject.unit) over two dates per count. " +
                    "\(file.sources) sources. \(file.repeated) duplicate references. \(history) " +
                    "No person is presumed at fault. A recommendation still needs a vote."
                var menu: [CouncilChoice] = [.recommendRemedy, .clearRecord]
                let further = !file.extended && (traits.caution >= 66 || file.repeated > 0)
                if !file.extended { menu.append(.extendInquiry) }
                let need = after >= file.subject.threshold && after * 2 >= file.before
                let preference: CouncilChoice = further ? .extendInquiry : need ? .recommendRemedy : .clearRecord
                let witness = file.witness.flatMap { state.lineage.person($0.id) }.map(PlacePerson.init)
                return question(offer, peer: witness ?? file.reporter, topic: topic,
                                facts: evidence, choices: menu, preferred: preference)
            default: return nil
            }
        }
        guard ledger.closed.last.map({ VillageDate(ticks: $0.archived ?? 0).day < today.day }) ?? true,
              history.count >= 2, history.suffix(2).allSatisfy({ $0.samples == 48 }),
              !seats.contains(where: { $0.person == person }), let councillor = seats.map(\.person).first else { return nil }
        // Rotate through people and unresolved issues, including those with
        // few recorded votes. A resident can decide to wait.
        let adults = state.lineage.people.filter { SocialLedger.mobile($0, day: state.lineage.day) }
        guard let index = adults.firstIndex(where: { $0.id == person.id }),
              (index + today.day + state.neighbourhood.revision / 2).isMultiple(of: 4) else { return nil }
        let subjects = InquirySubject.allCases
        for offset in 0..<subjects.count {
            let subject = subjects[(offset + today.day + index) % subjects.count]
            let amount = subject.count(in: self)
            guard amount >= subject.threshold, subject.remedy != term?.policy,
                  subject != .distribution || state.neighbourhood.district.visible.count > 1 else { continue }
            let ask = traits.curiosity + traits.caution + min(30, amount / subject.threshold * 5) >= 65
            return question(InquiryOffer(id: next, subject: subject, before: amount), peer: councillor,
                            topic: "Investigate \(subject.title.lowercased())?",
                            facts: "The last two full dates show \(amount) \(subject.unit). Ask the council to examine causes?",
                            choices: [.openInquiry], preferred: ask ? .openInquiry : .wait)
        }
        return nil
    }
}

extension InquiryLedger {
    /// Exclude the interested parties. The best available track record
    /// earns consideration, with a rotating order for tied candidates.
    func investigator(for file: PublicInquiry, appointedBy member: PlacePerson,
                      in state: VillageState) -> PlacePerson? {
        let pool = state.lineage.people.filter {
            SocialLedger.mobile($0, day: state.lineage.day) && $0.id != file.reporter.id && $0.id != member.id
        }
        func rank(_ person: Villager) -> Int {
            skill(person.id, for: file.policy) * 100 + (person.id * 7 + file.id * 13) % 97
        }
        return pool.max { rank($0) < rank($1) }.map(PlacePerson.init)
    }
}
