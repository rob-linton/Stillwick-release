import Foundation

@main
enum StrategyTests {
    static let streets = District(StreetPanel.allCases)

    static func main() throws {
        let state = VillageState(seed: 71, streets: streets)
        testLearning(state)
        testPrivacy(state)
        testSeasons()
        try pairedComparison(state)
    }

    static func testLearning(_ state: VillageState) {
        let tea = state.lineage.holder(.tea)!.id
        let baker = state.lineage.holder(.baker)!.id
        let post = state.lineage.holder(.post)!.id
        let home = state.homes.account(for: tea)!
        var host = state.minds.mind(tea)!
        host.intention = MindIntention(kind: .connect, since: 1)
        func score(_ guest: Int, reminder: Double = 0) -> MindChoice.Evaluation {
            let action = MindChoice.Opportunity(actor: tea, other: guest, aim: .connect)
            return MindChoice.evaluate(action, mind: host, home: home, day: 5, reminder: reminder)
        }
        let unknown = score(baker)
        let baselinePost = score(post)
        // Evidence about someone else changes neither guest comparison.
        let third = state.lineage.holder(.fisher)!.id
        host.beliefs.append(MindBelief(other: third, day: 1, trust: 99, need: 1, confidence: 90))
        precondition(unknown == score(baker) && baselinePost == score(post))
        precondition(unknown.trust == 0.5 && unknown.confidence == 0 && unknown.total == score(post).total)
        for day in 1...4 {
            _ = host.observe(.received, with: baker, day: day, tick: day * 43_200)
            _ = host.observe(.rivalry, with: post, day: day, tick: day * 43_200 + 900)
        }
        let help = score(baker), rival = score(post)
        precondition(help.trust > unknown.trust && unknown.trust > rival.trust && help.total > rival.total)
        precondition(abs(score(baker, reminder: 0.45).total - help.total - 0.45) < 1e-10)
        // A prediction error weakens confidence even when saved trust is constant.
        let index = host.beliefs.firstIndex { $0.other == baker }!
        host.beliefs[index].error = 90
        precondition(score(baker).confidence < help.confidence && score(baker).trust < help.trust)
        host.intention.target = baker
        host.intention.progress = 75
        let invested = score(baker)
        host.intention.stalled = 8
        precondition(score(baker).motivation < invested.motivation)
        host.intention.progress = 100
        precondition(score(baker).motivation < invested.motivation)
    }

    static func testPrivacy(_ state: VillageState) {
        let owner = state.lineage.holder(.baker)!.id
        let guest = state.lineage.holder(.post)!.id
        let home = state.homes.account(for: owner)!
        var mind = state.minds.mind(owner)!
        for gift in [true, false] {
            let weight = gift ? StoryWeights.coefficients[3] : GoalWeights.coefficients[2]
            func result(_ hidden: Double) -> Double {
                let action = MindChoice.Opportunity(actor: owner, other: guest, aim: .support,
                                                    privateNeed: hidden, portion: gift)
                let assessment = MindChoice.evaluate(action, mind: mind, home: home, day: 5, reminder: 0)
                return weight * hidden + assessment.total
            }
            // With the same legal options, another household's private
            // shortfall must cancel out of the personal preference.
            let unknown = result(0)
            precondition(abs(unknown - result(1)) < 1e-10)
            for day in 1...4 { _ = mind.observe(.gave, with: guest, day: day, tick: day * 43_200) }
            precondition(result(0) > unknown && abs(result(0) - result(1)) < 1e-10)
            mind = state.minds.mind(owner)!
        }
    }

    static func testSeasons() {
        let project = MindStrategy(aim: .create, priority: 0.9, cooperation: 0.9, caution: 0.85)
        let autumn = project.project(day: 180, progress: 75, reserve: 1, cost: 0)
        let winter = project.project(day: 270, progress: 75, reserve: 1, cost: 0)
        let spending = project.project(day: 270, progress: 75, reserve: 1, cost: 1)
        let early = project.project(day: 180, progress: 0, reserve: 1, cost: 0)
        precondition(autumn.pursue > early.pursue && autumn.pursue > autumn.deferWork)
        precondition(spending.advantage < winter.advantage && spending.advantage < 0)
        let complete = project.project(day: 270, progress: 100, reserve: 1, cost: 1)
        precondition(complete.advantage == 0 && MindStrategy.seasons == 4)
        for progress in 0...100 {
            let now = project.project(day: 270, progress: progress, reserve: 0.4, cost: 0.5)
            precondition(now.pursue.isFinite && now.deferWork.isFinite)
        }
    }

    /// Offer both policies precisely the same actions and consequences.
    /// Only the ordinary schedule advances, so neither can pick the next menu.
    static func pairedComparison(_ initial: VillageState) throws {
        var town = initial
        town.setPace(.generations)
        var compared = 0, changed = 0, hours = Set<Int>()
        var perHour = [Int: Int](), revisions = [Int: Int]()
        var strategic = 0, experiential = 0
        var before = [String: Int](), after = [String: Int]()
        for _ in 0..<(30 * 48) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            guard let menu = VillageDecision(town) else { continue }
            let (label, visit) = menu.decide(VillageDecision.teaRank)
            guard let label else { continue }
            let original = VillageForecast.Result(label: label, visit: visit, futures: 0)
            let width = menu.alternatives(visit: visit).count
            let plain = VillageForecast(menu, in: town, streets: streets, original: original, limit: width, personal: false)!
            let personal = VillageForecast(menu, in: town, streets: streets, original: original, limit: width)!
            let pass = plain.round(0) { true }!
            let a = plain.resolve([pass])!, b = personal.resolve([pass])!
            precondition(a.futures == width && b.futures == width)
            let hour = town.date.hour
            perHour[hour, default: 0] += 1
            if a != b {
                changed += 1
                revisions[hour, default: 0] += 1
            }
            if case .neighbours(let request) = menu {
                before[request.plan.options[a.label].kind.rawValue, default: 0] += 1
                after[request.plan.options[b.label].kind.rawValue, default: 0] += 1
            }
            // Remove one additive term at a time from the common payoff
            // vector. Preserve both the tie rule and the complete round.
            var withoutPlan = pass, withoutExperience = pass
            for (i, item) in plain.choices.enumerated() {
                let parts = MindChoice.assess(menu, item, in: town)
                withoutPlan[i] -= parts.reduce(0) { $0 + $1.strategy }
                withoutExperience[i] -= parts.reduce(0) { $0 + $1.experience }
                precondition(parts.count == (item.visit == nil ? 1 : 2))
                precondition(parts.allSatisfy { $0.total.isFinite && town.lineage.person($0.actor) != nil })
            }
            if personal.resolve([withoutPlan]) != b { strategic += 1 }
            if personal.resolve([withoutExperience]) != b { experiential += 1 }
            if hours.insert(town.date.hour).inserted {
                let copy = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(town))
                let replay = VillageForecast(menu, in: copy, streets: streets, original: original, limit: width)!
                precondition(copy == town && replay.resolve([pass]) == b)
            }
            compared += 1
        }
        print("Same-menu comparison", changed, "changed among", compared, "choices across", hours.sorted())
        print("Changed after removing seasonal advantage", strategic, "or experience", experiential)
        for hour in hours.sorted() {
            print("Hour", hour, "changed", revisions[hour, default: 0], "of", perHour[hour]!)
        }
        for kind in Set(before.keys).union(after.keys).sorted() {
            print(kind, before[kind, default: 0], "to", after[kind, default: 0])
        }
        precondition(changed > 0 && changed < compared && hours == [5, 6, 9, 11, 14, 17, 18])
        precondition(after.count >= 5)
    }
}
