struct Memorial: Codable, Equatable {
    let deceased: Villager
    let heir, cause, due: Int
    let guests: [Int]
}

extension Lineage {
    /// Keep the square free for one gathering at a time. An artisan's
    /// final year is seeded once, regardless of how often the village sleeps.
    func freeDate(from date: Int) -> Int {
        var candidate = date
        while people.contains(where: { abs(candidate - $0.lastDay) < 2 }) ||
                candidate == proposal?.due || candidate == arrival?.due ||
                mourning.contains(where: { $0.due == candidate }) {
            candidate += 1
        }
        return candidate
    }

    mutating func admit(_ person: Villager) {
        var newcomer = person
        newcomer.lastDay = freeDate(from: person.birth + person.lifespan*360 + draw(300))
        people.append(newcomer)
        nextID += 1
    }

    private func mourners(for deceased: Villager) -> [Int] {
        people.filter { person in
            person.id != deceased.id && person.age(on: day) >= 3 &&
                (person.partner == deceased.id || person.related(to: deceased)
                    || affinity(person.id, toward: deceased.id) >= 12 || person.mentor == deceased.id)
        }.sorted { lhs, rhs in
            affinity(lhs.id, toward: deceased.id) > affinity(rhs.id, toward: deceased.id)
        }.map(\.id)
    }

    mutating func loss(of deceased: Villager) {
        let id = deceased.id
        if !people.contains(where: { $0.id != id && $0.stage(on: day).grown }) {
            newcomer(nil, age: 32)
        }
        let guests = mourners(for: deceased)
        let death = record(.death, deceased)
        let family = people.first { $0.parents.contains(id) && $0.stage(on: day).grown }
        let kin = people.first { $0.id != id && $0.related(to: deceased) && $0.stage(on: day).grown }
        let heir = deceased.partner ?? family?.id ?? kin?.id ?? friend(of: id)
        if let heir, let i = index(heir) {
            people[i].keepsakes += deceased.keepsakes
            record(.inheritance, deceased, heir, cause: death, amount: deceased.keepsakes)
            let group = [heir] + guests.filter { $0 != heir }.prefix(5)
            mourning.append(Memorial(deceased: deceased, heir: heir, cause: death, due: day+1, guests: group))
        }
        people.removeAll { $0.id == id }
        bonds.removeAll { $0.a == id || $0.b == id }
        for i in people.indices {
            if people[i].partner == id {
                people[i].partner = nil
                people[i].marriedAt = nil
                people[i].familyEvent = nil
            }
            if people[i].guardian == id { people[i].guardian = nil }
            if people[i].mentor == id { people[i].mentor = nil }
            if guests.contains(people[i].id) || people[i].id == heir {
                people[i].grievingUntil = day + 180
            }
        }
        if let plan = proposal, plan.witnesses.contains(id) || plan.a == id || plan.b == id { proposal = nil }
        secureCare()
        if let trade = deceased.trade, trade.isWork { replace(deceased, cause: death) }
    }

    mutating func attendFuneral() {
        guard let service = mourning.first, service.due == day else { return }
        mourning.removeFirst()
        record(.funeral, service.deceased, service.heir, witnesses: Array(service.guests.dropFirst()),
               cause: service.cause)
        for guest in service.guests.dropFirst() { meet(guest, service.heir, helped: service.heir) }
    }
}
