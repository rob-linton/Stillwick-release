struct FamilyPlan: Codable, Equatable {
    let a, b, cause, due: Int
    let adoption: Bool
}

extension Lineage {
    mutating func considerChild() {
        guard arrival == nil && people.count < 22 else { return }
        for resident in people {
            guard let id = resident.partner, resident.id < id, let second = person(id),
                  let wedding = resident.marriedAt else { continue }
            planFamily(resident, second, cause: wedding)
            if arrival != nil { break }
        }
    }

    mutating func planFamily(_ a: Villager, _ b: Villager, cause: Int) {
        guard arrival == nil, people.count < 22, a.familyEvent == nil, b.familyEvent == nil,
              max(a.age(on: day), b.age(on: day)) <= 50,
              max(a.grievingUntil, b.grievingUntil) <= day,
              !people.contains(where: { $0.guardian == a.id || $0.guardian == b.id ||
                  $0.parents.contains(a.id) || $0.parents.contains(b.id) }) else { return }
        let adoption = a.feminine == b.feminine || max(a.age(on: day), b.age(on: day)) > 43 || draw(4) == 0
        arrival = FamilyPlan(a: a.id, b: b.id, cause: cause, due: freeDate(from: day + (adoption ? 135 : 270)),
                             adoption: adoption)
    }

    mutating func receiveChild() {
        guard let plan = arrival, plan.due == day else { return }
        arrival = nil
        guard let a = index(plan.a), let b = index(plan.b), people[a].partner == plan.b else { return }
        welcome(age: plan.adoption ? 3+draw(5) : 0, parents: [people[a],people[b]], cause: plan.cause)
        // Remember this wedding's arrival even after the child moves away.
        people[a].familyEvent = lastEvent
        people[b].familyEvent = lastEvent
    }

    mutating func welcome(age: Int, parents: [Villager], cause: Int? = nil) {
        func ancestors(_ path: KeyPath<Villager, [Int]>) -> [Int] {
            Set(parents.flatMap { $0[keyPath: path] }).sorted()
        }
        // The high nibble carries the trim, the low nibble the silhouette.
        // Adoptive families share their colours through clothing too.
        let first = parents[0]
        let appearance = first.accent * 16 + draw(16)
        var child = Villager(id: nextID, birth: day-age*360, appearance: appearance,
            sociability: (first.sociability+draw(11))/2, generosity: 2+draw(9), curiosity: 2+draw(9),
            lifespan: 76+draw(16), parents: parents.map(\.id), grandparents: ancestors(\.parents),
            greatGrandparents: ancestors(\.grandparents), home: first.home)
        child.guardian = first.id
        child.carers = child.parents
        admit(child)
        record(age == 0 ? .birth : .adoption, child, first.id,
               witnesses: Array(child.parents.dropFirst()), cause: cause)
        for parent in parents { meet(parent.id, child.id, helped: child.id) }
    }

    func carer() -> Villager? {
        let adults = people.filter { $0.stage(on: day) == .adult && $0.id != arrival?.a && $0.id != arrival?.b }
        let guardians = Set(people.compactMap(\.guardian))
        return adults.first { !guardians.contains($0.id) && $0.age(on: day) < 50 } ?? adults.first
            ?? people.first { $0.stage(on: day).grown }
    }

    mutating func secureCare() {
        for i in people.indices where !people[i].stage(on: day).grown && people[i].guardian == nil {
            let kin = people[i].parents.compactMap { person($0) }.first
            guard let adult = kin ?? carer() else { continue }
            people[i].guardian = adult.id
            people[i].home = adult.home
            for adultID in [adult.id, adult.partner].compactMap({ $0 }) where !people[i].carers.contains(adultID) {
                people[i].carers.append(adultID)
            }
            meet(people[i].id, adult.id, helped: people[i].id)
        }
    }
}
