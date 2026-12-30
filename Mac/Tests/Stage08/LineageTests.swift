import Foundation

@main
enum LineageTests {
    static func main() throws {
        encounters()
        familyHistory()
        recovery()
        capacity()
        damagedRecords()
        try cadence()
        seasonWindows()
        try LineageTrials().run()
    }

    private static func encounters() {
        var village = Lineage(seed: 1)
        precondition(village.valid && village.holder(.apprentice)?.id == 0 && village.holder(.smith)?.id == 1)
        precondition(!village.canVisit(6,7) && !village.canVisit(0,2) && village.canVisit(0,1))
        village.meet(0,1, helped: 0)
        let prior = village
        village.meet(1,0, helped: 0)
        precondition(village == prior && village.affinity(0, toward: 1) > village.affinity(1, toward: 0))
        village.lesson(7, from: 2)
        village.lesson(7, from: 2)
        precondition(village.person(7)?.lessons == 1 && village.valid && village.events.isEmpty)
        village.advance(to: 1)
        precondition(village.events.filter { $0.kind == .lesson && $0.subject == 7 }.count == 1)
        for date in 2...12 {
            village.lesson(7, from: 2)
            let saved = village
            village.advance(to: village.day)
            precondition(village == saved)
            village.advance(to: date)
            precondition(village.valid)
        }
        precondition(village.person(7)?.lessons == Lineage.training)

        var refusals = 0, agreements = 0
        for seed in 1...80 {
            var proposal = Lineage(seed: UInt64(seed))
            proposal.advance(to: 2)
            precondition(proposal.proposal == nil)
            proposal.advance(to: 3)
            if let plan = proposal.proposal {
                precondition(plan.a == 10 && plan.b == 13 && plan.witnesses == [11,15])
                precondition(proposal.person(10)?.partner == nil && proposal.person(13)?.partner == nil)
                proposal.advance(to: plan.due)
                precondition(proposal.person(10)?.partner == 13 && proposal.person(13)?.partner == 10)
                agreements += 1
            } else {
                precondition((proposal.bond(10,13)?.cooldown ?? 0) > proposal.day)
                refusals += 1
            }
        }
        precondition(refusals > 0 && agreements > 0)
    }

    private static func familyHistory() {
        var village = Lineage(seed: 1)
        let pupil = village.holder(.child)!
        precondition(pupil.id == 7 && pupil.related(to: village.person(6)!))
        village.advance(to: 1)
        let lesson = village.events.first!
        precondition(lesson.kind == .lesson && lesson.subject == pupil.id && lesson.other == 2)
        precondition(lesson.trade == .baker && lesson.amount == 1)
        while village.day < 12*360 {
            village.advance(to: village.nextMilestone)
            let student = village.person(7)!
            precondition(student.birth == pupil.birth && student.name == pupil.name)
            precondition(student.appearance == pupil.appearance && student.accent == pupil.accent)
            if village.day < 12*360 { precondition(village.holder(.baker)?.id == 2) }
        }
        let handover = village.events.first { $0.kind == .succession }!
        precondition(handover.subject == 7 && handover.other == 2 && handover.trade == .baker)
        precondition(village.holder(.baker)?.id == 7 && village.person(7)?.age(on: village.day) == 21)
        precondition(village.person(2)?.trade == nil && village.holder(.child)?.id != 7)
        precondition(handover.amount >= Lineage.training && village.valid)
    }

    private static func recovery() {
        var home = Lineage(seed: 1)
        // Bring a carer's death forward to exercise foster care and a
        // travelling artisan on the same date as a broken witness booking.
        home.advance(to: 3)
        precondition(home.proposal?.witnesses.contains(11) == true && home.person(16)?.guardian == 11)
        home.people[11].lastDay = 4
        home.advance(to: 4)
        let child = home.person(16)!
        precondition(home.valid && child.guardian != nil && child.guardian != 11)
        precondition(child.grievingUntil > 4 && home.proposal == nil)
        precondition(home.holder(.carpenter)?.id != 11 && home.events.contains { $0.kind == .arrival })
        let death = home.events.first { $0.kind == .death }!
        precondition(home.events.contains { $0.kind == .inheritance && $0.cause == death.id })
        home.advance(to: 5)
        precondition(home.events.contains { $0.kind == .funeral && $0.cause == death.id })

        var last = Lineage(seed: 13)
        var only = last.person(6)!
        only.keepsakes = last.nextID
        last.day = only.lastDay-1
        last.people = [only]
        last.advance(to: only.lastDay)
        precondition(last.valid && last.people.count >= 16 && last.person(6) == nil)
        precondition(last.events.contains { $0.kind == .inheritance && $0.amount == 18 })
    }

    private static func capacity() {
        var village = Lineage(seed: 1)
        village.day = 14*360 - 1
        village.comeOfAge()
        village.fillRoles()
        precondition(village.holder(.child)?.id == 16)
        while village.people.count < 24 { village.newcomer(nil, age: 25) }
        precondition(village.valid)
        village.advance(to: 14*360)
        let departure = village.events.first { $0.kind == .departure }!
        precondition(village.exported == departure.amount && village.person(departure.subject) == nil)
        precondition(village.holder(.child)?.guardian != nil && village.valid && village.people.count == 24)
        precondition(village.events.contains { $0.kind == .adoption })
    }

    private static func damagedRecords() {
        var village = Lineage(seed: 1)
        village.advance(to: 3)
        precondition(village.valid)
        func reject(_ edit: (inout Lineage) -> Void) {
            var damaged = village
            edit(&damaged)
            precondition(!damaged.valid)
        }
        reject { $0.day = Int.max }
        reject { $0.people[0].lastDay = Int.max }
        reject { $0.people[7].guardian = nil }
        reject { $0.people[0].partner = 2 }
        reject { $0.people[7].trade = .smith }
        reject { $0.people[0].keepsakes = -1 }
        reject { $0.bonds.append($0.bonds[0]) }
        reject { $0.events.append($0.events[0]) }
        reject { $0.people[1] = $0.people[0] }
    }

    private static func cadence() throws {
        var slow = Lineage(seed: 81)
        var fast = slow
        let encoder = JSONEncoder(), decoder = JSONDecoder()
        while fast.day < 200*360 {
            let next = fast.nextMilestone
            let checkpoint = fast
            fast.advance(to: next)
            var events = [LifeEvent]()
            while slow.day < next {
                slow.advance(to: slow.day+1)
                events += slow.events
            }
            slow.events = events
            precondition(fast == slow && slow.valid)
            if !events.isEmpty {
                var before = try decoder.decode(Lineage.self, from: encoder.encode(checkpoint))
                before.advance(to: next)
                var after = try decoder.decode(Lineage.self, from: encoder.encode(fast))
                after.advance(to: next)
                precondition(before == fast && after == fast)
            }
        }
        print("Directed ties, consent, care, migration, first lesson, handover and 200-year crossing replay passed")
    }

    /// A caller collecting a whole quarter must get every intervening fact,
    /// even if a wedding or the funeral after a death fell within it.
    private static func seasonWindows() {
        var bulk = Lineage(seed: 81)
        var shown = bulk
        var ceremonies = Set<LifeKind>()
        while bulk.day < 200*360 {
            let end = bulk.day + 90
            bulk.advance(to: end)
            var combined = [LifeEvent]()
            while shown.day < end {
                shown.advance(to: min(end, shown.nextMilestone))
                combined += shown.events
            }
            ceremonies.formUnion(combined.map(\.kind))
            shown.events = combined
            precondition(shown == bulk && bulk.valid)
        }
        precondition([LifeKind.birth, .wedding, .death, .funeral].allSatisfy(ceremonies.contains))
    }
}
