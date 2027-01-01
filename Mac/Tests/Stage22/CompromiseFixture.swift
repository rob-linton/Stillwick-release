import Foundation

/// Independently steer an elected ledger using only its posted menus.
/// The other village clock supplies dates, people and economic facts.
struct CompromiseFixture {
    var town: VillageState
    var council = VillageCouncil(mode: .compromise)

    init(seed: UInt64 = 71) {
        town = VillageState(seed: seed, streets: CompromiseTests.all)
        town.useStage20Policy()
        step(2)
        for choice in [CouncilChoice.nominate, .accept, .elect, .elect, .elect, .reject] {
            decide(choice)
            step()
        }
        precondition(council.seats.count == 1 && council.motion == nil)
    }

    mutating func step(_ count: Int = 1) {
        for _ in 0..<count {
            town.advance(CompromiseTests.half, streets: CompromiseTests.all)
            council.advance(town.elapsed, in: town)
            precondition(council.valid(in: town))
        }
    }

    func menus(_ choice: CouncilChoice? = nil) -> [(Villager, CouncilIssue)] {
        town.lineage.people.compactMap { person in
            guard let menu = council.issue(for: person.id, in: town),
                  choice.map({ menu.choices.contains($0) }) != false else { return nil }
            precondition(menu.choices.count <= 7 && menu.choices.last == .wait && menu.partner != person.id)
            return (person, menu)
        }
    }

    @discardableResult
    mutating func decide(_ choice: CouncilChoice, by id: Int? = nil, model: Bool = false) -> PlacePerson {
        guard let (person, issue) = menus(choice).first(where: { id == nil || id == $0.0.id }) else {
            preconditionFailure("No voter \(String(describing: id)) for \(choice) at \(town.elapsed)")
        }
        let source = model ? LanguageReading.models[1] : "Neighbours"
        let evidence = model ? study(issue) : nil
        let original = council
        council.record(choice, for: person, issue: issue, at: town.elapsed + CompromiseTests.half, source: source)
        precondition(council == original)
        council.record(choice, for: person, issue: issue, at: town.elapsed, source: source, evidence: evidence)
        precondition(council.valid(in: town) && council.revision == original.revision + 1)
        let once = council
        council.record(choice, for: person, issue: issue, at: town.elapsed, source: source, evidence: evidence)
        precondition(council == once)
        return PlacePerson(person)
    }

    mutating func restore() throws {
        let data = try JSONEncoder().encode(council)
        let copy = try JSONDecoder().decode(VillageCouncil.self, from: data)
        precondition(copy == council && copy.valid(in: town))
        council = copy
    }

    /// Model-shaped fixture, no inference. Put different totals on the
    /// unmodified and amended rows so attributing the wrong one fails.
    private func study(_ issue: CouncilIssue) -> PolicyEvidence? {
        guard let policy = issue.policy else { return nil }
        var rows = [PolicyPath(rule: nil), PolicyPath(rule: policy, condition: issue.condition)]
        if let alternative = issue.alternative { rows.append(PolicyPath(rule: policy, condition: alternative)) }
        for i in rows.indices { rows[i].days = Array(repeating: PolicyPath.Day(), count: 14) }
        let totals = rows.indices.map { [262144, 0, $0, 0, 0, $0, 0, 0, $0, 0] }
        return PolicyEvidence(paths: rows, totals: totals)!
    }
}
