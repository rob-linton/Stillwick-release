extension Lineage {
    /// Reject a corrupt checkpoint before using any saved date for arithmetic
    /// or saved ID as an array index. The archive owns older references.
    var valid: Bool {
        guard (0...1_000_000_000_000).contains(day), (18...day*24+18).contains(nextID),
              (0...day*100).contains(lastEvent), (16...24).contains(people.count),
              people.allSatisfy(validIdentity), Set(people.map(\.id)).count == people.count,
              (0...nextID).contains(exported), people.reduce(exported, { $0 + $1.keepsakes }) == nextID,
              people.compactMap(\.trade).count == LifeTrade.allCases.count,
              Set(people.compactMap(\.trade)).count == LifeTrade.allCases.count,
              people.allSatisfy(validLinks), validEvents, validAppointments else { return false }
        var pairs = Set<[Int]>()
        return bonds.allSatisfy { tie in
            tie.a < tie.b && person(tie.a) != nil && person(tie.b) != nil &&
                pairs.insert([tie.a,tie.b]).inserted &&
                (0...day).contains(tie.last) && (1...tie.last+1).contains(tie.dates) &&
                (0...day+360).contains(tie.cooldown) &&
                [tie.knownByA,tie.knownByB,tie.likedByA,tie.likedByB].allSatisfy { (0...100).contains($0) }
        }
    }

    private func validIdentity(_ p: Villager) -> Bool {
        guard (0..<nextID).contains(p.id), (0..<nextID).contains(p.home),
              (-36_000...day).contains(p.birth), (76...91).contains(p.lifespan),
              p.lastDay > day, p.lastDay < day+36_000, (0..<360).contains(p.lastDay - p.birth - p.lifespan*360),
              (0...255).contains(p.appearance), (0...day+180).contains(p.grievingUntil),
              [p.sociability,p.generosity,p.curiosity].allSatisfy({ (0...10).contains($0) }),
              (1...nextID).contains(p.keepsakes), (0...min(Self.training,day+1)).contains(p.lessons),
              (-1...day).contains(p.lastLesson), p.studying?.isWork != false,
              p.parents.count <= 2, p.grandparents.count <= 4, p.greatGrandparents.count <= 8,
              p.carers.count <= 24 else { return false }
        let ancestors = p.parents + p.grandparents + p.greatGrandparents
        return ancestors.allSatisfy { ($0 < p.id && $0 >= 0) || (p.id == 0 && $0 == 2) } &&
            Set(ancestors).count == ancestors.count && Set(p.carers).count == p.carers.count &&
            p.carers.allSatisfy { (0..<nextID).contains($0) && $0 != p.id }
    }

    private func validLinks(_ p: Villager) -> Bool {
        let stage = p.stage(on: day)
        if p.trade?.isWork == true && !stage.grown { return false }
        if p.trade == .child && stage != .child && stage != .adolescent { return false }
        if p.trade == .elder && stage != .elder { return false }
        if let id = p.guardian {
            guard !stage.grown, p.carers.contains(id), let carer = person(id),
                  carer.stage(on: day).grown, carer.home == p.home else { return false }
        } else if !stage.grown { return false }
        if let id = p.partner {
            guard stage.grown, let spouse = person(id), spouse.partner == p.id, spouse.home == p.home,
                  !p.related(to: spouse), let key = p.marriedAt, key > 0 && key <= lastEvent,
                  key == spouse.marriedAt, p.familyEvent == spouse.familyEvent else { return false }
            if let event = p.familyEvent, event <= key || event > lastEvent { return false }
        } else if p.marriedAt != nil || p.familyEvent != nil { return false }
        if let id = p.mentor {
            guard id != p.id, let subject = p.studying, person(id)?.trade == subject else { return false }
        }
        if let count = p.pendingLesson {
            guard p.mentor != nil, count == p.lessons && (count == 1 || count == Self.training) else { return false }
        }
        return true
    }

    private var validEvents: Bool {
        var prior = lastEvent - events.count
        var date = 0
        for event in events {
            prior += 1
            guard event.id == prior && event.id > 0, (date...day).contains(event.day),
                  (0..<nextID).contains(event.subject), (0...255).contains(event.appearance),
                  event.witnesses.count <= 6, event.amount >= 0 && event.amount <= day+nextID,
                  event.cause.map({ $0 > 0 && $0 < event.id }) ?? true else { return false }
            let guests = event.witnesses + [event.subject] + [event.other].compactMap { $0 }
            guard Set(guests).count == guests.count, guests.allSatisfy({ (0..<nextID).contains($0) })
                else { return false }
            date = event.day
        }
        return true
    }

    private var validAppointments: Bool {
        func pending(_ due: Int, _ cause: Int) -> Bool {
            due > day && due <= day+360 && cause > 0 && cause <= lastEvent
        }
        if let plan = proposal {
            let guests = plan.witnesses + [plan.a,plan.b]
            guard pending(plan.due, plan.cause), plan.witnesses.count == 2, Set(guests).count == 4,
                  guests.allSatisfy({ person($0)?.stage(on: day).grown == true }),
                  let a = person(plan.a), let b = person(plan.b), !a.related(to: b),
                  a.partner == nil && b.partner == nil else { return false }
        }
        if let plan = arrival {
            guard pending(plan.due, plan.cause), person(plan.a)?.partner == plan.b,
                  person(plan.a)?.marriedAt == plan.cause, person(plan.a)?.familyEvent == nil,
                  people.count < 24 else { return false }
        }
        guard mourning.count <= 1 else { return false }
        for service in mourning {
            guard pending(service.due, service.cause), service.due == day+1,
                  person(service.deceased.id) == nil, service.deceased.lastDay == day,
                  (0..<nextID).contains(service.deceased.id), (0...255).contains(service.deceased.appearance),
                  service.guests.first == service.heir, service.guests.count <= 6,
                  Set(service.guests).count == service.guests.count,
                  service.guests.allSatisfy({ person($0) != nil }) else { return false }
        }
        return true
    }
}
