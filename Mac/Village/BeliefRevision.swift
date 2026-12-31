extension VillageCouncil {
    /// Called once per settled boundary on the shared simulation clock.
    /// Read only settled facts. Never run inside a policy projection.
    mutating func observePolitics(_ tick: Int, in state: VillageState) {
        let date = VillageDate(ticks: tick)
        if outlook == nil || date.hour == 0 && date.minute == 0 {
            var record = outlook ?? PoliticalMemory()
            record.profiles = state.lineage.people.map {
                record.profile($0.id) ?? CivicProfile($0, seed: state.seed)
            }
            outlook = record
        }
        if mode.usesHistory { outlook?.followForecasts(tick, in: state) }
        if mode.usesHistory, let last = reviews.last, last.tick > (outlook?.archive.last?.tick ?? 0) {
            let previous = outlook?.archive.last?.tick ?? 0
            for report in reviews where report.tick > previous {
                outlook?.remember(report)
            }
        }
        guard date.minute == 30 else { return }
        switch date.hour {
        case 6, 17: outlook?.experience(tick, date, today: today, in: state)
        case 10 where mode.usesHistory: outlook?.consult(tick, date, in: state)
        case 14 where mode.usesHistory: outlook?.teach(tick, date, in: state)
        default: break
        }
    }
}

extension PoliticalMemory {
    /// A household can give two people different reasons to care about
    /// the same vote. Select one witness per sample on a rotating order.
    mutating func experience(_ tick: Int, _ date: VillageDate, today: CouncilDay, in state: VillageState) {
        let adults = state.lineage.people.filter { $0.stage(on: state.lineage.day).grown }
        guard !adults.isEmpty else { return }
        let index = (date.day + date.hour) % adults.count
        let order = Array(adults[index...] + adults[..<index])
        if date.hour == 6 {
            if let person = order.first(where: { (state.homes.account(for: $0.id)?.need ?? 0) > 0 }) {
                shift(person.id, at: tick, value: .security, by: 5, reason: "after a shortage at home", policy: .winter)
            } else if let person = order.first(where: { (state.homes.account(for: $0.id)?.spare ?? 0) > 0 }) {
                shift(person.id, at: tick, value: .community, by: 2, reason: "with a portion to spare at home", policy: .reserve)
            }
        } else if let payer = order.first(where: { today.payers.contains($0.home) }) {
            let repeated = state.council.history.suffix(3).contains { $0.payers.contains(payer.home) }
            shift(payer.id, at: tick, value: repeated ? .fairness : .responsibility, by: repeated ? 5 : 2,
                  reason: repeated ? "after another payment from home" : "after helping fund public work",
                  policy: repeated ? .fairness : .reserve)
        } else if today.closedHalfHours > 0 {
            shift(order[0].id, at: tick, value: .stewardship, by: 3,
                  reason: "after a public site closed today", policy: .maintenance)
        } else if today.completions > 0 {
            shift(order[0].id, at: tick, value: .prosperity, by: 2,
                  reason: "after public work finished today", policy: .rotation)
        }
    }
}
