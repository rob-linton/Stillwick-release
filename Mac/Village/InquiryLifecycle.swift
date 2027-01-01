extension VillageCouncil {
    /// Called by the same boundary as the council. The projection guard in
    /// advance excludes speculative activity from public memory.
    mutating func advanceInquiries(_ tick: Int, in state: VillageState) {
        guard !projection, mode.usesInquiries || mode.usesExpertise else { return }
        var ledger = inquiries ?? InquiryLedger()
        let date = VillageDate(ticks: tick)
        if mode.usesExpertise {
            if date.hour == 0 && date.minute == 0 {
                ledger.expertise.removeAll { state.lineage.person($0.person.id) == nil }
            }
            if let recent = reviews.last, recent.tick > (ledger.lastReview ?? 0) {
                // On upgrade learn only from newly concluded trials.
                if ledger.lastReview == nil && recent.tick < tick - NeighbourShift.midpoint {
                    ledger.lastReview = recent.tick
                } else {
                    ledger.learn(recent, in: self, line: state.lineage.people)
                }
            }
        }
        if mode.usesInquiries, let file = ledger.active {
            ledger.advance(file, at: tick, date: date, in: self, state: state)
            if let event = ledger.events.last, event.tick == tick, event.kind == .lesson, let pupil = event.peer {
                let value = file.policy.values.0
                let effect = file.succeeded.map { $0 ? 2 : -2 } ?? 0
                if effect != 0 {
                    outlook?.shift(pupil.id, at: tick, value: value, by: effect,
                                   reason: "after \(event.actor.name) shared the result of inquiry #\(file.id)",
                                   policy: file.policy, teacher: event.actor, source: .social)
                }
            }
        }
        inquiries = ledger
    }
}

extension InquiryLedger {
    mutating func advance(_ current: PublicInquiry, at tick: Int, date: VillageDate,
                          in council: VillageCouncil, state: VillageState) {
        var file = current
        let day = SocialLedger.day
        let age = tick - file.updated
        let afterDate = date.day > VillageDate(ticks: file.updated).day
        let lead = file.investigator ?? file.reporter
        let available = state.lineage.people.filter { SocialLedger.mobile($0, day: state.lineage.day) }
        let others = available.filter { $0.id != lead.id && $0.id != file.reporter.id }
        let morning = date.hour == 7 && date.minute == 30
        let afternoon = date.hour == 12 && date.minute == 30
        let isSession = morning || afternoon
        // Leave a morning or afternoon in which residents can present
        // the finding before passing it on or revising the agenda.
        let heard = age >= (morning ? 19 : 5) * NeighbourShift.duration

        // Once a proposal has gone to a ballot the actual law and its
        // review remain authoritative, even if participants have left.
        if file.phase == .voting || file.phase == .trial {
            if let review = council.reviews.last(where: { $0.term.id == file.law }) {
                guard isSession else { return }
                let ended = VillageDate(ticks: review.tick).day < review.term.reviewDay
                file.result = review.outcome
                file.succeeded = ended ? nil : review.success
                let assessment = ended ? "Trial ended early." : review.success ? "Target met." : "Target missed."
                let sponsor = review.term.sponsor
                publish(&file, .outcome, .teaching, by: sponsor, peer: lead != sponsor ? lead : file.reporter,
                        note: assessment + " " + review.outcome, at: tick)
            } else if council.term?.id == file.law {
                file.phase = .trial
                active = file
            } else if council.motion?.id != file.law {
                dismiss(file, at: tick, note: "The proposed remedy did not become law.")
            }
            return
        }
        if file.phase == .teaching {
            guard isSession, file.law != nil || heard else { return }
            guard let teacher = available.first(where: { $0.id == lead.id }) ?? available.first,
                  let pupil = available.filter({ $0.birth > teacher.birth }).max(by: { $0.birth < $1.birth }) ??
                    available.first(where: { $0.id != teacher.id }) else {
                archive(file, at: tick)
                return
            }
            let note = "Shared the result of inquiry #\(file.id) with \(pupil.name). " + (file.result ?? "")
            publish(&file, .lesson, .teaching, by: PlacePerson(teacher), peer: PlacePerson(pupil), note: note, at: tick)
            archive(file, at: tick)
            return
        }
        guard state.lineage.person(file.reporter.id) != nil, available.contains(where: { $0.id == lead.id }) else {
            dismiss(file, at: tick, note: "An inquiry participant left before the findings could be settled.")
            return
        }
        if age > (file.phase == .listed ? 7 : 3) * day {
            let reason = file.phase == .listed ? "No representative proposed the remedy." : "The inquiry ran out of time."
            dismiss(file, at: tick, note: reason)
            return
        }
        guard isSession else { return }
        switch file.phase {
        case .commissioned where morning && afterDate:
            inspect(&file, at: tick, in: state, candidates: others)
        case .inspected where afternoon:
            consult(&file, at: tick, in: council)
        case .researched where morning && afterDate, .collecting where age >= day / 6:
            assess(&file, at: tick, in: council, state: state, candidates: others)
        case .recommended where heard:
            guard let member = council.seats.first(where: { $0.person != lead }) else { return }
            publish(&file, .correction, .listed, by: member.person, peer: lead,
                    note: "Added “\(file.policy.title)” to the agenda. A new vote is required.", at: tick)
        default: break
        }
    }

    mutating func publish(_ item: inout PublicInquiry, _ kind: InquiryEvent.Kind, _ phase: PublicInquiry.Phase,
                          by actor: PlacePerson, peer: PlacePerson?, note: String, at tick: Int, street: Visit? = nil) {
        item.phase = phase
        item.updated = tick
        append(InquiryEvent(id: item.id, tick: tick, actor: actor, peer: peer, policy: item.policy,
                            kind: kind, subject: item.subject, note: note, source: "Village", street: street))
        active = item
    }

    private mutating func dismiss(_ original: PublicInquiry, at tick: Int, note: String) {
        var file = original
        file.result = note
        publish(&file, .dismissal, .dismissed, by: file.reporter, peer: file.investigator, note: note, at: tick)
        archive(file, at: tick)
    }
}
