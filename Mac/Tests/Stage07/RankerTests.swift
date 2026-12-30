import Foundation

@main
enum RankerTests {
    static func main() throws {
        if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--first" {
            RankerTiming.first(count: Int(CommandLine.arguments[2])!)
            return
        }
        print("Local tea preference tests", TeaRanker.version)
        numericChecks()
        for topic in RankerHistory.Topic.allCases { compare(topic) }
        if CommandLine.arguments.last == "--benchmark" { try RankerTiming.run() }
    }

    private static func compare(_ topic: RankerHistory.Topic) {
        var correct = 0, ties = 0, flips = 0, draws = 0, drawTies = 0
        for n in 0..<24 {
            let pair = RankerHistory(topic: topic, number: n)
            var hits = 0
            for incident in 0...1 {
                let preferred = pair.preferred(incident: incident)
                let a = pair.guest(preferred, incident: incident)
                let b = pair.guest(1-preferred, incident: incident)
                let rule = pair.rules(a, b)
                draws += rule.wins
                drawTies += rule.ties
                let first = TeaRanker.score(a), second = TeaRanker.score(b)
                if first > second { hits += 1 }
                if first == second { ties += 1 }

                checkOrder((0..<5).map { pair.guest($0, incident: incident) })
            }
            if hits == 2 { flips += 1 }
            correct += hits
        }
        let baseline = Double(2*draws + drawTies) / 72
        print(topic.rawValue, "preferred", correct, "/ 48, ties", ties,
              "both histories", flips, "/ 24, rule expectation",
              String(format: "%.2f", baseline), "/ 48, tied draws", drawTies, "/ 1728")
        precondition(correct >= 36 && flips >= 12 && Double(correct) > baseline)
    }

    /// Score every permutation with two to five labels. Even if the highest
    /// scores coincide, each labelled guest must keep exactly the same score.
    private static func checkOrder(_ guests: [TeaFeatures]) {
        let scores = guests.map(TeaRanker.score)
        func shuffle(_ ids: inout [Int], from i: Int) {
            if i == ids.count {
                precondition(ids.map { TeaRanker.score(guests[$0]) } == ids.map { scores[$0] })
                return
            }
            for j in i..<ids.count {
                ids.swapAt(i, j)
                shuffle(&ids, from: i+1)
                ids.swapAt(i, j)
            }
        }
        for size in 2...guests.count {
            var ids = Array(0..<size)
            shuffle(&ids, from: 0)
        }
    }

    private static func numericChecks() {
        func score(_ x: [Double]) -> Double {
            TeaRanker.score(TeaFeatures(
                affection: x[0], trust: x[1], familiarity: x[2], gratitude: x[3], hardship: x[4],
                mentorship: x[5], rivalry: x[6], attraction: x[7], metToday: x[8], recentTea: x[9],
                longAbsence: x[10], outgoing: x[11], generous: x[12], curious: x[13]))
        }
        // Independent values from the NumPy forward pass after rounding.
        let zero = [Double](repeating: 0, count: 14), one = zero.map { $0 + 1 }
        precondition(abs(score(zero)-0.13939997103661095) < 1e-10)
        precondition(abs(score(one)-2.5376905925181124) < 1e-10)
        precondition(abs(score((0..<14).map { Double($0)/13 }) + 2.305034962529242) < 1e-10)
        for index in zero.indices {
            var x = zero
            for bad in [Double.nan, -Double.infinity, -Double.greatestFiniteMagnitude, -1] {
                x[index] = bad
                precondition(score(x) == score(zero))
            }
            x[index] = 1
            let high = score(x)
            for bad in [Double.infinity, Double.greatestFiniteMagnitude, 2] {
                x[index] = bad
                precondition(score(x) == high)
            }
            precondition(high.isFinite)
            if index < 11 {
                let negative = [6, 8, 9].contains(index)
                precondition(negative ? high < score(zero) : high > score(zero))
            }
        }
        // A host's traits must change the relative value of the same memory.
        // A constant per-host bonus cannot pass this check.
        for (host, memory) in [(11, 10), (12, 4), (13, 5)] {
            func effect(_ trait: Double) -> Double {
                var x = [0.4, 0.45, 0.4, 0, 0, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.5]
                x[host] = trait
                let plain = score(x)
                x[memory] = 1
                return score(x) - plain
            }
            precondition(effect(1) > effect(0) + 0.25)
        }
    }
}
