struct Proposal: Codable, Equatable {
    let a, b, cause, due: Int
    let witnesses: [Int]
}

extension Lineage {
    private func available(_ resident: Villager) -> Bool {
        resident.partner == nil && resident.grievingUntil <= day && resident.stage(on: day) == .adult
    }

    private func eligible(_ a: Villager, _ b: Villager) -> Bool {
        available(a) && available(b) && a.home != b.home && !a.related(to: b)
            && abs(a.age(on: day) - b.age(on: day)) <= 16
    }

    mutating func introductions() {
        if day <= 3 {
            // The florist supplies the school, with help from two neighbours.
            meet(10, 13, helped: 13)
            meet(10, 11)
            meet(13, 15)
            return
        }
        let singles = people.filter { available($0) }.sorted { $0.birth < $1.birth }
        var seen = Set<Int>()
        for first in singles where !seen.contains(first.id) {
            guard let second = singles.first(where: {
                !seen.contains($0.id) && eligible(first, $0)
                    && (bond(first.id, $0.id)?.cooldown ?? 0) <= day
            }) else { continue }
            seen.insert(first.id)
            seen.insert(second.id)
            meet(first.id, second.id)
        }
    }

    mutating func considerCourtship() {
        guard proposal == nil else { return }
        for (i, tie) in bonds.enumerated() where tie.last == day && tie.cooldown <= day && tie.dates >= 3 {
            // Only the school delivery has an opening scene. Other pairs
            // may make their first invitation at the seasonal gathering.
            if day <= 3 && !(day == 3 && tie.a == 10 && tie.b == 13) { continue }
            guard min(tie.likedByA, tie.likedByB) >= 12, min(tie.knownByA, tie.knownByB) >= 20,
                  let a = person(tie.a), let b = person(tie.b), eligible(a,b) else { continue }
            let yesA = draw(100) < 65 + 2*a.sociability + tie.likedByA/2
            let yesB = draw(100) < 65 + 2*b.sociability + tie.likedByB/2
            guard yesA && yesB else {
                bonds[i].cooldown = day + 360
                return
            }
            guard let guestA = friend(of: a.id, excluding: [b.id]),
                  let guestB = friend(of: b.id, excluding: [a.id, guestA]) else { continue }
            let cause = record(.courtship, a, b.id)
            proposal = Proposal(a: a.id, b: b.id, cause: cause, due: freeDate(from: day + 30 + draw(30)),
                                witnesses: [guestA,guestB])
            break
        }
    }

    mutating func celebrateWedding() {
        guard let plan = proposal, plan.due == day else { return }
        proposal = nil
        guard let i = index(plan.a), let j = index(plan.b), eligible(people[i],people[j]),
              plan.witnesses.allSatisfy({ person($0) != nil }) else { return }
        people[i].partner = plan.b
        people[j].partner = plan.a
        for k in people.indices where people[k].id == plan.a || people[k].id == plan.b
                || people[k].guardian == plan.a || people[k].guardian == plan.b {
            people[k].home = plan.a
            if people[k].guardian != nil {
                for adult in [plan.a, plan.b] where !people[k].carers.contains(adult) {
                    people[k].carers.append(adult)
                }
            }
        }
        let wedding = record(.wedding, people[i], plan.b, witnesses: plan.witnesses, cause: plan.cause)
        people[i].marriedAt = wedding
        people[j].marriedAt = wedding
        meet(plan.a, plan.b)
        for guest in plan.witnesses {
            meet(plan.a, guest)
            meet(plan.b, guest)
        }
        planFamily(people[i], people[j], cause: wedding)
    }
}
