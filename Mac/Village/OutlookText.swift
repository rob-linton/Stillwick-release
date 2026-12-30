extension SocialOutlook {
    func summary(for person: Int, lineage: Lineage) -> String? {
        var lines = [String]()
        if let index = contacts.firstIndex(where: { $0.person == person }) {
            let item = contacts[index]
            let label = item.other.flatMap { lineage.person($0)?.name } ?? "someone"
            let chance = predicted(index) ? "likely" : "unlikely"
            lines.append("Overnight forecast · Meeting \(label) today looked \(chance).")
            if settled { lines.append(item.met(in: lineage) ? "They met." : "No meeting was recorded.") }
        }
        if let record = history.first(where: { $0.person == person }) {
            lines.append("Correct on \(record.correct) of \(record.trials) watched days.")
        }
        return lines.isEmpty ? nil : lines.joined(separator: " ")
    }

    func headline(lineage: Lineage) -> String? {
        guard let index = contacts.indices.first(where: { contacts[$0].other != nil && !predicted($0) }),
              let other = contacts[index].other, let a = lineage.person(contacts[index].person),
              let b = lineage.person(other) else { return nil }
        let text = "\(a.name) expects little chance of meeting \(b.name) today."
        return text.utf8.count <= 96 ? text : nil
    }
}
