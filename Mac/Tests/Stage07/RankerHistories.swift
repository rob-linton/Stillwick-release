/// Authored counterfactuals, separate from the Python examples. The same
/// incident moves between two acquaintances. The host and both prior
/// relationships stay fixed. The expected guest follows that one incident.
struct RankerHistory {
    enum Topic: String, CaseIterable {
        case aid, visits, mentorship
    }
    private enum Memory {
        case helped, struggling, returned, teaYesterday, metToday, lesson
    }
    let topic: Topic
    let number: Int

    private var event: Memory {
        switch topic {
        case .aid: return number.isMultiple(of: 2) ? .helped : .struggling
        case .visits: return [.returned, .teaYesterday, .metToday][number % 3]
        case .mentorship: return .lesson
        }
    }

    func preferred(incident: Int) -> Int {
        event == .teaYesterday || event == .metToday ? 1-incident : incident
    }

    func guest(_ id: Int, incident: Int) -> TeaFeatures {
        let memory = id == incident ? event : nil
        let strength = [0.4, 0.6, 1.0][(number/2) % 3]
        let affection = Double(2 + (number*3 + id*3) % 7) / 10
        let familiarity = affection + Double((number + id*2) % 3) / 10
        let trust = Double(3 + (number + id) % 4) / 10
        return TeaFeatures(affection: affection, trust: trust, familiarity: familiarity,
                           gratitude: memory == .helped ? strength : 0,
                           hardship: memory == .struggling ? 1 : 0,
                           mentorship: memory == .lesson ? 1 : 0,
                           rivalry: memory == .struggling ? 0.3 : 0, attraction: 0,
                           metToday: memory == .metToday ? 1 : 0,
                           recentTea: memory == .teaYesterday ? 1 : 0,
                           longAbsence: memory == .returned ? 1 : 0,
                           outgoing: Double(number%4)/3, generous: Double(number/4)/5,
                           curious: Double((number*5)%7)/6)
    }

    /// The Stage 06 guest rule adds a draw from 0...5 to each of these
    /// values. Average over the 36 possible draw pairs and both guest orders
    /// so a draw tie, normally won by the first guest, counts half each way.
    func rules(_ a: TeaFeatures, _ b: TeaFeatures) -> (wins: Int, ties: Int) {
        func base(_ f: TeaFeatures) -> Int {
            min(4, Int((f.affection * 10).rounded())) - (f.metToday == 1 ? 8 : 0)
        }
        let gap = base(a)-base(b)
        var wins = 0, ties = 0
        for i in 0..<6 {
            for j in 0..<6 {
                if gap + i > j { wins += 1 }
                if gap + i == j { ties += 1 }
            }
        }
        return (wins, ties)
    }
}
