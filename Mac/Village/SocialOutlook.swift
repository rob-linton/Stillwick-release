/// Each resident compares yesterday's predictions with observed encounters.
/// Keep a bounded per-person correction across days and clear the specific
/// prediction when the date turns over. No fallback invents an expectation.
struct SocialOutlook: Codable, Equatable {
    struct Calibration: Codable, Equatable {
        let person: Int
        var bias = 0
        var correct = 0
        var trials = 0
    }
    private(set) var history: [Calibration] = []
    private(set) var contacts: [OutlookRequest.Contact] = []
    private(set) var signal: Int?
    private(set) var settled = false

    func predicted(_ index: Int) -> Bool {
        guard let signal, let result = OutlookRequest.read(signal) else { return false }
        return result.mask & (1 << index) != 0
    }

    func bonus(for actor: Int, meeting other: Int?, lineage: Lineage) -> Double {
        guard let other, !settled, let index = contacts.firstIndex(where: { $0.person == actor }),
              !predicted(index), !contacts[index].prior.contains(other), !contacts[index].met(in: lineage) else { return 0 }
        if let target = contacts[index].other { return target == other ? 0.45 : 0 }
        return 0.18
    }

    mutating func accept(_ request: OutlookRequest, mask: Int) {
        signal = OutlookRequest.signal(request.revision, mask: mask)
        contacts = request.contacts
    }

    mutating func settle(_ date: VillageDate, lineage: Lineage) {
        if date.hour == 0 && date.minute == 0 {
            contacts.removeAll()
            history.removeAll { lineage.person($0.person) == nil }
            settled = false
            signal = nil
        }
        guard date.hour == 23 && date.minute == 30, signal != nil, !settled else { return }
        for (i, contact) in contacts.enumerated() {
            let index = history.firstIndex { $0.person == contact.person } ?? history.count
            if index == history.count { history.append(Calibration(person: contact.person)) }
            let met = contact.met(in: lineage)
            let error = (met ? 1 : 0) - (predicted(i) ? 1 : 0)
            history[index].trials += 1
            if error == 0 { history[index].correct += 1 }
            history[index].bias = max(-25, min(25, history[index].bias * 9 / 10 + 6 * error))
        }
        settled = true
    }

    func valid(in state: VillageState) -> Bool {
        let line = state.lineage
        guard history.count <= line.people.count, Set(history.map(\.person)).count == history.count,
              history.allSatisfy({ line.person($0.person) != nil && (-25...25).contains($0.bias) &&
                  $0.trials > 0 && $0.trials <= state.date.day && (0...$0.trials).contains($0.correct) })
        else { return false }
        guard let signal else { return contacts.isEmpty && !settled }
        guard let reply = OutlookRequest.read(signal), reply.revision <= state.neighbourhood.revision,
              state.neighbourhood.revision - reply.revision <= 46,
              settled == (state.date.hour == 23 && state.date.minute >= 30),
              !settled || history.count == contacts.count,
              contacts.map(\.person) == line.people.map(\.id),
              reply.mask < (1 << contacts.count) else { return false }
        return contacts.allSatisfy { item in
            guard item.prior.count < line.people.count, Set(item.prior).count == item.prior.count,
                  item.prior.allSatisfy({ line.bond(item.person, $0)?.last == line.day }) else { return false }
            guard let target = item.other else { return true }
            return target != item.person && !item.prior.contains(target) && line.person(target) != nil
        }
    }
}
