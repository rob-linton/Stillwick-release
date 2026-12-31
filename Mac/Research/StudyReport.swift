import Foundation

struct StudyReport: Encodable {
    struct Comparison: Encodable {
        let seed: UInt64
        let arms: [ArmResult]
    }

    let protocolVersion = 1
    let watchedDays: Int
    let responses: String
    let maxSocialTurnsPerActiveArm: Int?
    let repeated: Bool
    var comparisons = [Comparison]()

    init(_ design: StudyDesign) {
        watchedDays = design.days
        responses = design.size.map { "Local Qwen3 \($0)B · social turns only" } ?? "Seeded fixtures · no model"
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
            row("Final family day") { String($0.familyDay) }
            row("Final population") { String($0.economy.population) }
            row("Resident decisions") { String($0.reflections.values.reduce(0, +)) }
            if maxSocialTurnsPerActiveArm != nil {
                row("Accepted public lines") { String($0.publicLines) }
                row("Generated tokens") { $0.inference.map { String($0.draftTokens) } ?? "—" }
            }
            row("Re-ranked / ranked menus") { fraction($0.appointments.differentFromDirect, $0.appointments.ranked) }
            row("Changed by ledger / menus") { fraction($0.appointments.changedBySocialScore, $0.appointments.ranked) }
            row("Retained / eligible pair-days") { fraction($0.network.retainedPairDays, $0.network.survivingPairDays) }
            row("Closed / connected triples") { fraction($0.network.closedTriples, $0.network.triples) }
            row("Isolated / total adult-days") { fraction($0.network.isolatedAdultDays, $0.network.adultDays) }
            row("Return gifts / gifts") { fraction($0.encounters.returnedGifts, $0.encounters.gifts) }
            row("Non-rival reunions / rivalries") { fraction($0.encounters.laterNonRivalMeetings, $0.encounters.disputes) }
            row("Distinct two-person pairs") { String($0.encounters.distinctPairs) }
            row("Event diversity (bits)") { number($0.encounters.diversityBits) }
            row("Final household cash Gini") { number($0.economy.cashGini) }
            row("Emergency portions") { String($0.economy.reliefPortions) }
            row("Commitments proposed") { String($0.society.transitions["proposed", default: 0]) }
            row("Personal goals completed") { String($0.society.completedGoals.values.reduce(0, +)) }
            row("Kept / kept or broken") {
                let kept = $0.society.transitions["kept", default: 0]
                return fraction(kept, kept + $0.society.transitions["broken", default: 0])
            }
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
