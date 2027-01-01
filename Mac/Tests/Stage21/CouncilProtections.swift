import Foundation

extension CouncilTests {
    /// Replay the same nomination as a refusal or an acceptance. Supply
    /// votes through the actual speaker menus in an isolated calendar.
    static func protections() throws {
        var town = VillageState(seed: 71, streets: all)
        town.useStage20Policy()
        var council = VillageCouncil(mode: .governance)
        var from = -1, closed = 0, finished = 0
        func step() {
            town.advance(half, streets: all)
            if from > 0 && town.elapsed <= from + 144 * half {
                closed += town.places.sites.filter { $0.built && $0.wear == 3 }.count
                finished += town.collective.projects.filter { $0.status == .completed && $0.updated == town.elapsed }.count
            }
            council.advance(town.elapsed, in: town)
            precondition(council.valid(in: town))
        }
        func ask(_ choice: CouncilChoice, in ledger: VillageCouncil) -> (Villager, CouncilIssue) {
            for person in town.lineage.people {
                if let menu = ledger.issue(for: person.id, in: town), menu.choices.contains(choice) {
                    return (person, menu)
                }
            }
            fatalError("Missing \(choice) on watched tick \(town.elapsed)")
        }
        func decide(_ choice: CouncilChoice, in ledger: inout VillageCouncil) {
            let (person, menu) = ask(choice, in: ledger)
            let original = ledger
            let other = town.lineage.people.first { $0.id != person.id && $0.id != menu.partner }!
            ledger.record(choice, for: other, issue: menu, at: town.elapsed, source: "Neighbours")
            ledger.record(choice, for: person, issue: menu, at: town.elapsed + half, source: "Neighbours")
            ledger.record(choice, for: person, issue: menu, at: town.elapsed, source: "Other")
            precondition(ledger == original)
            ledger.record(choice, for: person, issue: menu, at: town.elapsed, source: "Neighbours")
            precondition(ledger.valid(in: town) && ledger.revision == original.revision + 1)
            let once = ledger
            ledger.record(choice, for: person, issue: menu, at: town.elapsed, source: "Neighbours")
            precondition(once == ledger)
        }
        step()
        step()
        decide(.nominate, in: &council)
        step()
        var refusal = council
        decide(.decline, in: &refusal)
        precondition(refusal.motion == nil && refusal.seats.isEmpty)
        decide(.accept, in: &council)
        precondition(council.seats.isEmpty)
        for choice in [CouncilChoice.elect, .elect, .reject, .elect] { step(); decide(choice, in: &council) }
        step()
        precondition(council.seats.count == 1 && council.motion == nil)
        var corrupt = council
        corrupt.seats.append(corrupt.seats[0])
        precondition(!corrupt.valid(in: town))
        let initial = town
        let elected = council
        council.seats[0].confidence = 34
        decide(.challenge, in: &council)
        for _ in 0..<4 { step(); decide(.recall, in: &council) }
        step()
        precondition(council.seats.isEmpty && council.predecessor != nil)
        town = initial
        council = elected
        let sponsor = town.lineage.person(council.seats[0].person.id)!
        let proposal = council.issue(for: sponsor.id, in: town)!
        let rule = proposal.choices.first!.policy!
        var rows = [PolicyPath(rule: nil), PolicyPath(rule: rule)]
        // The original policy receipt covers three days for each option.
        for i in rows.indices { rows[i].days = Array(repeating: PolicyPath.Day(), count: 3) }
        let evidence = PolicyEvidence(paths: rows, totals: [[0,9,0], [0,8,0]])!
        from = town.elapsed
        council.record(proposal.choices[0], for: sponsor, issue: proposal, at: town.elapsed,
                       source: LanguageReading.models[1], evidence: evidence)
        precondition(council.motion?.projection?.proposed.policy == rule && council.policy == nil)
        corrupt = council
        corrupt.motion?.opponents.append(PlacePerson(sponsor))
        precondition(!corrupt.valid(in: town))
        for _ in 0..<4 { step(); decide(.support, in: &council) }
        step()
        precondition(council.policy == rule)
        let started = town, adopted = council
        while council.term != nil { step() }
        precondition(council.policy == nil && council.reviews.count == 1)
        let review = council.reviews[0]
        precondition(review.term.projection?.samples == 144 && review.term.projection?.proposed.strained == 8)
        precondition(review.term.projection?.closed == closed && review.term.projection?.finished == finished)
        from = -1
        let snapshot = try JSONEncoder().encode(council)
        let restored = try JSONDecoder().decode(VillageCouncil.self, from: snapshot)
        precondition(council == restored && restored.valid(in: town))

        town = started
        council = adopted
        while council.today.day < adopted.today.day + 2 || town.date.hour < 7 { step() }
        // Vacancies are raised once daily before a repeal can reach the floor.
        decide(.nominate, in: &council)
        step()
        decide(.decline, in: &council)
        step()
        decide(.repeal, in: &council)
        for _ in 0..<4 { step(); decide(.support, in: &council) }
        step()
        precondition(council.policy == nil && council.reviews.count == 1 && !council.reviews[0].success)
        precondition(council.reviews[0].term.projection!.samples < 144)
        print("Voter identity, slot, consent, recall, corrupt votes, policy expiry, forecast horizon and early repeal passed")
    }
}
