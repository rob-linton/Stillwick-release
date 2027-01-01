import Foundation

struct StudyReport: Encodable {
    struct Comparison: Encodable {
        let seed: UInt64
        let arms: [ArmResult]
    }

    let protocolVersion: Int
    let adaptiveTurnsPerSlot, shortageDays: Int
    let watchedDays: Int
    let responses: String
    let maxSocialTurnsPerActiveArm: Int?
    let repeated: Bool
    var comparisons = [Comparison]()

    init(_ design: StudyDesign) {
        protocolVersion = design.review ? 6 : design.compromise ? 5 : design.governance ? 4 : design.projects ? 3 : 2
        watchedDays = design.days
        adaptiveTurnsPerSlot = design.turnsPerSlot
        shortageDays = design.shortageDays
        responses = design.size.map { "Local Qwen3 \($0)B · selected social and public turns" } ?? "Seeded fixtures · no model"
        maxSocialTurnsPerActiveArm = design.limit
        repeated = design.verify
    }

    func printReport(json: Bool) throws {
        if json {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
            print(String(decoding: try encoder.encode(self), as: UTF8.self))
            return
        }
        let duration = watchedDays == 1 ? "1 watched day" : "\(watchedDays) watched days"
        print("Stillwick  ·  Generations  ·  market and east  ·  " + duration)
        print(responses + (repeated ? "  ·  identical repeats and daily reloads verified" : ""))
        if shortageDays > 0 {
            let period = shortageDays == 1 ? "morning" : "\(shortageDays) mornings"
            print("Private food and cash reserves removed on the first " + period + ".")
        }
        let capacity = adaptiveTurnsPerSlot == 1 ? "one turn" : "up to \(adaptiveTurnsPerSlot) turns"
        if protocolVersion >= 4 {
            print("Learning arms allow \(capacity) per free slot. Other arms allow one or none.")
        } else if protocolVersion == 3 {
            print("Adaptive and projects allow \(capacity) per free slot. Other arms allow one or none.")
        } else {
            print("Adaptive arm allows \(capacity) per free slot. Other arms allow one or none.")
        }
        print("All arms share the starting village for each seed. Results are descriptive.")
        for comparison in comparisons {
            let arms = comparison.arms
            print("\nSeed \(comparison.seed)")
            func row(_ title: String, _ value: (ArmResult) -> String) {
                let cells = arms.map(value).map { String(repeating: " ", count: max(1, 16 - $0.count)) + $0 }
                print(title.padding(toLength: 32, withPad: " ", startingAt: 0) + cells.joined())
            }
            func number(_ metric: Double?) -> String {
                metric.map { String(format: "%.3f", $0) } ?? "—"
            }
            func fraction(_ top: Int, _ bottom: Int) -> String {
                bottom > 0 ? "\(top)/\(bottom)" : "—"
            }
            row("Policy") { $0.policy.rawValue }
            if protocolVersion >= 6 {
                row("Accurate / judged forecasts") { fraction($0.research!.correct, $0.research!.judged) }
                row("Forecasts counter to vote") { String($0.research!.dissentingEstimates) }
                row("Changed / alternate queues") { fraction($0.research!.differentQueues, $0.research!.trials) }
                row("Archive retained / recorded") { fraction($0.research!.retained, $0.research!.histories) }
                row("Inquiries opened / requested") { fraction($0.research!.hearings, $0.research!.petitions) }
                row("Additional witness requests") { String($0.research!.extended) }
                row("Early endings") { String($0.research!.endedEarly) }
                row("Revised agendas") { String($0.research!.recommendations) }
                row("Remedies met / tested") { fraction($0.research!.remediesMet, $0.research!.remediesTested) }
                row("Public lessons") { String($0.research!.lessons) }
                row("Residents with track records") { String($0.research!.expertsAtEnd) }
            }
            if protocolVersion >= 5 {
                row("Waits") { String($0.compromise!.waits) }
                row("Abstentions") { String($0.compromise!.abstentions) }
                row("Questions") { String($0.compromise!.questions) }
                row("Offers accepted / made") { fraction($0.compromise!.accepted, $0.compromise!.amendments) }
                row("Trials with amended terms") { String($0.compromise!.amendedTerms) }
                row("Hours in dispute") { number($0.compromise!.contestedHours) }
                row("Lessons from neighbours") { String($0.compromise!.social) }
                row("Lessons from archives") { String($0.compromise!.institutional) }
                row("Largest share of turns") { number($0.compromise!.largestSpeakingShare) }
            }
            if protocolVersion >= 4 {
                row("Seats gained") { String($0.governance!.elections) }
                row("Vote changes") { String($0.governance!.switches) }
                row("Trials started") { String($0.governance!.terms) }
                row("Met target / reviewed") { fraction($0.governance!.metTargets, $0.governance!.reviews) }
                row("Distinct council speakers") { String($0.governance!.speakers) }
                row("Public assemblies") { String($0.governance!.assemblies) }
            }
            if protocolVersion >= 3 {
                row("Built sites") { String($0.works!.sites) }
                row("Finished repairs") { String($0.works!.repairs) }
                row("Closed site half-hours") { String($0.works!.closedHalfHours) }
                row("Proposals") { String($0.works!.proposals) }
                row("Orders after inspection") { String($0.works!.orders) }
                row("Completed proposals") { String($0.works!.completions) }
                row("Closed proposals") { String($0.works!.failures) }
                row("Objections") { String($0.works!.objections) }
                row("Withdrawals") { String($0.works!.withdrawals) }
                row("Delay accepted / requested") { fraction($0.works!.laterAgreements, $0.works!.laterRequests) }
            }
            row("Final family day") { String($0.familyDay) }
            row("Final population") { String($0.economy.population) }
            row("Resident decisions") { String($0.reflections.values.reduce(0, +)) }
            if maxSocialTurnsPerActiveArm != nil {
                row("Accepted public lines") { String($0.publicLines) }
                row("Generated tokens") { $0.inference.map { String($0.draftTokens) } ?? "—" }
            }
            row("Re-ranked / ranked menus") { fraction($0.appointments.differentFromDirect, $0.appointments.ranked) }
            row("Changed by ledger / menus") { fraction($0.appointments.changedBySocialScore, $0.appointments.ranked) }
            row("Changed by values / menus") { fraction($0.appointments.changedByValues, $0.appointments.ranked) }
            row("Changed by traits / menus") { fraction($0.appointments.changedByDevelopment, $0.appointments.ranked) }
            row("Living with changed ratings") { fraction($0.adaptation.livingChanged, $0.economy.population) }
            row("Diverged / matched trait pairs") { fraction($0.adaptation.divergingTraitPairs, $0.adaptation.matchingTraitPairs) }
            row("Included / isolated adult-days") { fraction($0.adaptation.includedDays, $0.adaptation.initiallyIsolatedDays) }
            row("Retained / eligible pair-days") { fraction($0.network.retainedPairDays, $0.network.survivingPairDays) }
            row("Closed / connected triples") { fraction($0.network.closedTriples, $0.network.triples) }
            row("Isolated / total adult-days") { fraction($0.network.isolatedAdultDays, $0.network.adultDays) }
            row("Return gifts / gifts") { fraction($0.encounters.returnedGifts, $0.encounters.gifts) }
            row("Non-rival reunions / rivalries") { fraction($0.encounters.laterNonRivalMeetings, $0.encounters.disputes) }
            row("Distinct two-person pairs") { String($0.encounters.distinctPairs) }
            row("Event diversity (bits)") { number($0.encounters.diversityBits) }
            row("Final household cash Gini") { number($0.economy.cashGini) }
            row("Emergency portions") { String($0.economy.reliefPortions) }
            row("Short / total resident-days") { fraction($0.adaptation.shortDays, $0.adaptation.residentDays) }
            row("Recovered / prolonged shortages") { fraction($0.adaptation.recoveredShortages, $0.adaptation.prolongedShortages) }
            row("Covered need / gifts") { fraction($0.adaptation.giftsCoveringNeed, $0.encounters.gifts) }
            row("Commitments proposed") { String($0.society.transitions["proposed", default: 0]) }
            row("Personal goals completed") { String($0.society.completedGoals.values.reduce(0, +)) }
            row("Kept / kept or broken") {
                let kept = $0.society.transitions["kept", default: 0]
                return fraction(kept, kept + $0.society.transitions["broken", default: 0])
            }
            row("Revised kept / kept or broken") { fraction($0.society.revisedKept, $0.society.revisedKept + $0.society.revisedBroken) }
            row("Cancelled / broken") { fraction($0.society.cancellations, $0.society.transitions["broken", default: 0]) }
            row("Greetings / revised kept") { fraction($0.society.shortenedKept, $0.society.revisedKept) }
            row("Paid / delegated deliveries") { fraction($0.society.paidKept, $0.society.delegatedKept) }
            row("Accepted / offered apologies") { fraction($0.society.bargaining["forgive", default: 0], $0.society.bargaining["apologise", default: 0]) }
            row("Retold / transmitted reports") { fraction($0.society.relayedMessages, $0.society.messages) }
            row("Mean report delay (hours)") {
                let observations = $0.society.messages
                return number(observations > 0 ? Double($0.society.totalDelayTicks) /
                    Double(observations * NeighbourShift.duration) : nil)
            }
            row("Mean recorded reliability") {
                let links = $0.society.links
                return number(links > 0 ? Double($0.society.totalReliability) / Double(links) : nil)
            }
        }
        print("\nA dash means no denominator or unavailable. See Mac/Tests/Research.md for definitions.")
    }
}
