extension Lineage {
    static let training = 8

    /// Seeing the work counts once on a date. Working the tools still
    /// requires both qualification and adulthood.
    mutating func lesson(_ pupil: Int, from mentor: Int) {
        guard let i = index(pupil), let teacher = person(mentor),
              let subject = teacher.trade, subject.isWork, pupil != mentor,
              people[i].trade == nil || people[i].trade == .child, people[i].age(on: day) >= 8,
              subject != .teacher || people[i].studying == .teacher,
              people[i].studying == nil || people[i].studying == subject,
              people[i].lessons < Self.training, people[i].lastLesson < day else { return }
        people[i].studying = subject
        people[i].mentor = mentor
        people[i].lessons += 1
        people[i].lastLesson = day
        if people[i].lessons == 1 || people[i].lessons == Self.training {
            people[i].pendingLesson = people[i].lessons
        }
        meet(pupil, mentor, helped: pupil)
    }

    /// A witnessed lesson can qualify a pupil between seasons. Only a
    /// calendar crossing publishes the milestone to the durable journal.
    mutating func publishLessons() {
        for i in people.indices {
            guard let count = people[i].pendingLesson, let mentor = people[i].mentor else { continue }
            record(.lesson, people[i], mentor, trade: people[i].studying, amount: count)
            people[i].pendingLesson = nil
        }
    }

    mutating func workshopLessons() {
        let artisans = people.filter { $0.trade?.isWork == true }.sorted { $0.birth < $1.birth }
        for pupil in people where (pupil.trade == .child || pupil.trade == nil)
                && (8...63).contains(pupil.age(on: day)) && pupil.lessons < Self.training {
            let teacher: Villager?
            if let field = pupil.studying {
                teacher = holder(field)
            } else if day.isMultiple(of: 90) {
                teacher = artisans.first { worker in
                    worker.age(on: day) >= 50 && !people.contains(where: { $0.studying == worker.trade })
                }
            } else {
                teacher = nil
            }
            guard let teacher, let i = index(pupil.id) else { continue }
            people[i].studying = teacher.trade
            lesson(pupil.id, from: teacher.id)
        }
        publishLessons()
    }

    mutating func comeOfAge() {
        for i in people.indices where people[i].guardian != nil && people[i].stage(on: day).grown {
            people[i].guardian = nil
            people[i].home = people[i].id
            if people[i].trade == .child { people[i].trade = nil }
        }
    }

    private func graduate(for trade: LifeTrade) -> Int? {
        people.firstIndex {
            $0.trade == nil && $0.studying == trade && $0.lessons >= Self.training && $0.stage(on: day).grown
        }
    }

    /// A workshop cannot retire its keeper on a promise. Invite a pupil
    /// ahead of time if no local candidate has started studying.
    mutating func passShops() {
        guard day.isMultiple(of: 90) else { return }
        let workers = people.filter { $0.trade?.isWork == true }.sorted { $0.birth < $1.birth }
        for outgoing in workers where outgoing.age(on: day) >= 65 {
            guard let role = outgoing.trade, let i = index(outgoing.id),
                  let j = graduate(for: role) else { continue }
            let cause = record(.retirement, outgoing, people[j].id)
            people[i].trade = nil
            replace(outgoing, cause: cause)
            break
        }
        if people.count < 21, let mentor = workers.first(where: { worker in
            worker.age(on: day) >= 62 && person(worker.id)?.trade == worker.trade
                && !people.contains { $0.studying == worker.trade }
        }) {
            newcomer(nil, age: 18+draw(6))
            people[people.count-1].studying = mentor.trade
        }
    }

    mutating func replace(_ outgoing: Villager, cause: Int) {
        guard let role = outgoing.trade else { return }
        let i: Int
        if let successor = graduate(for: role) {
            i = successor
            people[i].trade = role
            people[i].studying = nil
            people[i].mentor = nil
        } else {
            // A death without a qualified pupil frees a home for an
            // experienced itinerant artisan. The arrival has a public record.
            newcomer(role, age: 24+draw(15))
            i = people.count-1
        }
        for pupil in people.indices where people[pupil].mentor == outgoing.id {
            people[pupil].mentor = nil
        }
        record(.succession, people[i], outgoing.id, trade: role, cause: cause, amount: people[i].lessons)
    }
}
