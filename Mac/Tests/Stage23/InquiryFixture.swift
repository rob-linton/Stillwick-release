import Foundation

/// Feed an independently steered council real settlement dates and people.
/// The town has council decisions disabled. No request reaches a model.
struct InquiryFixture {
    var town = VillageState(seed: 71, streets: InquiryTests.all)
    var council = VillageCouncil()

    init() {
        town.useStage20Policy()
        step(2)
        for choice in [CouncilChoice.nominate, .accept, .elect, .elect, .elect, .reject] {
            decide(choice)
            step()
        }
        precondition(council.seats.count == 1)
        while town.date.day < 4 { step() }
        // A complete, observable closure, independent of ambient project RNG.
        council.history[council.history.count - 1].closedHalfHours = 48
        waitFor(.openInquiry)
    }

    mutating func step(_ count: Int = 1) {
        for _ in 0..<count {
            town.advance(InquiryTests.half, streets: InquiryTests.all)
            council.advance(town.elapsed, in: town)
            precondition(council.valid(in: town))
        }
    }

    func menu(_ choice: CouncilChoice) -> (Villager, CouncilIssue)? {
        for person in town.lineage.people {
            if let issue = council.issue(for: person.id, in: town), issue.choices.contains(choice) {
                return (person, issue)
            }
        }
        return nil
    }

    mutating func waitFor(_ choice: CouncilChoice) {
        for _ in 0..<144 {
            if menu(choice) != nil { return }
            step()
        }
        fatalError("No \(choice) at \(town.elapsed)")
    }

    @discardableResult
    mutating func decide(_ choice: CouncilChoice, citing argument: PolicyArgument? = nil) -> PlacePerson {
        let (actor, issue) = menu(choice)!
        let source = LanguageReading.models[1]
        let tick = town.elapsed, old = council
        let statement = argument?.statement(in: council, stance: choice.stance)
        precondition(statement != nil || argument == nil)
        council.record(choice, for: actor, issue: issue, at: tick + InquiryTests.half, source: source)
        precondition(council == old)
        council.record(choice, for: actor, issue: issue, at: tick, source: source, argument: statement)
        precondition(council.valid(in: town) && council.revision == old.revision + 1)
        let saved = council
        council.record(choice, for: actor, issue: issue, at: tick, source: source, argument: statement)
        precondition(council == saved)
        if choice.isInquiry {
            precondition(council.inquiries?.events.last?.source == source)
            precondition(council.events.last?.hasModel == true)
        }
        return PlacePerson(actor)
    }

    mutating func restore() throws {
        let saved = try JSONEncoder().encode(council)
        let copy = try JSONDecoder().decode(VillageCouncil.self, from: saved)
        precondition(copy == council && copy.valid(in: town))
        council = copy
    }
}
