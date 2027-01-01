import Foundation

/// Run only against fresh, in-memory worlds. Compare uninterrupted dates
/// with half-hour advances and save/reload around live negotiations.
@main enum CompromiseTests {
    static let all = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try ballots()
        funds()
        try replay(seed: 71, days: 36, changing: false)
        try replay(seed: 142, days: CommandLine.arguments.contains("--long") ? 500 : 32, changing: true)
    }

    static func replay(seed: UInt64, days: Int, changing: Bool) throws {
        var village = VillageState(seed: seed, streets: all)
        village.useStage22Policy()
        village.setPace(.generations)
        var other = village
        var peak = 0, replies = 0, proposals = 0, agreements = 0, refusals = 0, abstentions = 0
        var questions = 0, answers = 0, returns = 0, amendedTerms = 0, reviewed = 0, branches = 0
        var terms = Set<CouncilCondition>()
        for day in 0..<days {
            let layout = changing ? District(rawValue: [0,1,2,3,5,6,7][day % 7]) : all
            let receipts = other.advance(48 * half, streets: layout)
            var rows = [Receipt]()
            for _ in 0..<48 {
                rows += village.advance(half, streets: layout)
                let tick = village.elapsed, c = village.council
                if !village.valid {
                    print("Invalid", seed, day, tick, "council", c.valid(in: village), "assembly", c.validAssembly(in: village),
                          "collective", village.collective.valid(in: village), "motion", c.motion as Any, "term", c.term as Any)
                    exit(1)
                }
                precondition(c.events.count <= 48 && c.history.count <= 12 && c.reviews.count <= 8)
                for event in c.events where event.tick == tick {
                    if event.choice != nil { replies += 1 }
                    if event.kind == .question { questions += 1 }
                    if event.kind == .answer { answers += 1 }
                    if event.kind == .abstention { abstentions += 1 }
                    if let condition = event.choice?.condition {
                        terms.insert(condition)
                        proposals += 1
                        precondition(c.motion?.amendment?.pending == true && c.condition == nil)
                    }
                    if event.choice == .acceptTerms {
                        agreements += 1
                        precondition(c.motion?.condition == event.condition && c.motion?.supporters == [event.actor])
                        precondition(c.motion?.opponents.isEmpty == true && c.motion?.abstainers.isEmpty == true)
                    }
                    if event.choice == .refuseTerms { refusals += 1 }
                    if event.kind == .enacted && c.term?.condition != nil { amendedTerms += 1 }
                    if event.kind == .review && event.condition != nil { reviewed += 1 }
                }
                if let motion = c.motion {
                    returns += motion.questions.filter { $0.followedAt == tick }.count
                    precondition(motion.questions.count <= 2 && motion.awaiting.count <= 1)
                    if motion.amendment?.pending == true || !motion.awaiting.isEmpty { branches += 1 }
                }
                if c.lastTurn == tick && (day < 4 || c.motion?.talks != nil || tick.isMultiple(of: 11 * half)) {
                    let saved = try JSONEncoder().encode(village)
                    peak = max(saved.count, peak)
                    village = try JSONDecoder().decode(VillageState.self, from: saved)
                    precondition(village.valid)
                }
            }
            precondition(receipts == rows && village == other, "Split or resumed replay diverged on \(day)")
        }
        print("Seed", seed, "days", days, "decisions", replies, "offers", proposals, "accepted", agreements,
              "refused", refusals, "questions", questions, "answers", answers, "follow-ups", returns,
              "abstentions", abstentions, "amended laws", amendedTerms, "reviewed", reviewed,
              "open half-hours", branches, "peak bytes", peak, "conditions", terms.map(\.rawValue).sorted())
        fflush(stdout)
        precondition(proposals >= agreements + refusals && questions >= answers && answers >= returns)
        precondition(peak > 0 && peak < VillageState.byteLimit)
    }
}
