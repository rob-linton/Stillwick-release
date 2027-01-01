extension VillageCouncil {
    func permitsInquiry(_ choice: CouncilChoice, for person: PlacePerson, issue: CouncilIssue, at tick: Int) -> Bool {
        guard mode.usesInquiries, let ledger = inquiries, let offer = issue.inquiry,
              issue.partner == issue.peer.id, ledger.events.last?.tick != tick else { return false }
        switch choice {
        case .openInquiry:
            return ledger.active == nil && !seats.contains { $0.person == person } &&
                seats.contains { $0.person == issue.peer } && history.count >= 2 &&
                history.suffix(2).allSatisfy { $0.samples == 48 } && offer.before == offer.subject.count(in: self) &&
                offer.subject.remedy != term?.policy
        case .endorseInquiry, .declineInquiry:
            return seats.contains { $0.person == person }
        case .recommendRemedy, .clearRecord, .extendInquiry:
            guard let file = ledger.active else { return false }
            return tick - file.updated >= 4 * NeighbourShift.duration &&
                (issue.peer == file.witness || issue.peer == file.reporter)
        default: return false
        }
    }
}

extension InquiryLedger {
    mutating func respond(_ choice: CouncilChoice, by person: PlacePerson, issue: CouncilIssue,
                          at tick: Int, source: String) -> InquiryEvent? {
        guard let offer = issue.inquiry, issue.policy == offer.subject.remedy,
              offer.id == (active?.id ?? issue.id), choice.isInquiry else { return nil }
        var file = active ?? PublicInquiry(id: offer.id, opened: tick, reporter: person,
                                          subject: offer.subject, policy: offer.subject.remedy,
                                          before: offer.before, updated: tick)
        guard file.subject == offer.subject, file.before == offer.before else { return nil }
        let kind: InquiryEvent.Kind, note: String
        switch choice {
        case .openInquiry:
            guard active == nil, file.before >= file.subject.threshold else { return nil }
            kind = .request
            note = "Requested a review of \(file.before) \(file.subject.unit) over two dates."
        case .endorseInquiry, .declineInquiry:
            guard active != nil, file.phase == .petition, person != file.reporter, issue.peer == file.reporter,
                  let lead = offer.appointee, lead != file.reporter && lead != person else { return nil }
            if choice == .declineInquiry {
                kind = .dismissal
                file.phase = .dismissed
                note = "Declined the request about \(file.subject.title.lowercased())."
                file.result = note
            } else {
                kind = .opening
                file.investigator = lead
                file.phase = .commissioned
                note = "Asked \(lead.name) to investigate \(file.subject.title.lowercased())."
            }
        case .recommendRemedy, .clearRecord, .extendInquiry:
            guard file.phase == .assessed, file.investigator == person, file.after != nil else { return nil }
            if choice == .extendInquiry {
                guard !file.extended else { return nil }
                kind = .request
                file.extended = true
                file.phase = .collecting
                note = "Requested another witness before drawing a conclusion."
            } else {
                kind = .finding
                if choice == .recommendRemedy {
                    file.phase = .recommended
                    note = "Recommended a trial of “\(file.policy.title)”."
                } else {
                    file.phase = .teaching
                    note = "Found no case for changing the rule."
                    file.result = "No change recommended. Nobody was assigned fault."
                }
                file.finding = note
            }
        default: return nil
        }
        file.updated = tick
        let event = InquiryEvent(id: file.id, tick: tick, actor: person, peer: issue.peer, policy: file.policy,
                                 kind: kind, subject: file.subject, note: note, source: source,
                                 before: kind == .finding ? file.before : nil, after: kind == .finding ? file.after : nil)
        append(event)
        if file.phase == .dismissed { archive(file, at: tick) }
        else { active = file }
        return event
    }
}

extension InquiryEvent {
    /// Council minutes always start with the speaker’s name.
    func action(for choice: CouncilChoice) -> String {
        switch kind {
        case .request: return choice == .extendInquiry ?
            "asked for another witness" : "asked about \(subject.title.lowercased())"
        case .opening: return "commissioned an inquiry into \(subject.title.lowercased())"
        case .dismissal: return "declined the inquiry"
        case .finding: return "reported on \(subject.title.lowercased())"
        default: return "updated inquiry #\(id)"
        }
    }
}
