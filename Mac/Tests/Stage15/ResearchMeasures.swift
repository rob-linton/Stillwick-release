import Foundation

/// Disposable aggregate counters. No resident names, events, private text or
/// machine identifiers are exported from the experiment.
struct ResearchMeasures {
    var decisions = 0, revised = 0, paths = 0
    var forecastYes = 0, observedYes = 0, correctYes = 0
    var nights = 0, correct = 0, predictions = 0
    var opportunities = 0, shared = 0, delays = 0
    var kindness = 0, meetings = 0, choices = Set<StoryKind>()
    var completed = 0, abandoned = 0
    var trustSum = 0, trustSamples = 0
    var peak = 0, intentions = 0, progress = 0
    var timings = [Double]()

    mutating func observe(_ town: VillageState) throws {
        if let event = town.stories.history.last, event.tick == town.elapsed {
            choices.insert(event.kind)
            meetings += 1
            if event.kind == .share { shared += 1 }
            if event.kind == .repay { kindness += 1 }
        }
        for row in town.post.log.reversed() {
            if row.tick != town.elapsed { break }
            if row.step == .finished { completed += 1 }
            if row.step == .abandoned { abandoned += 1 }
        }
        if town.date.hour == 19, town.date.minute == 30 {
            for home in town.homes.accounts {
                delays += max(0, home.members.count - home.portions)
                opportunities += home.members.count
            }
        }
        guard town.date.hour == 23, town.date.minute == 30 else { return }
        for (i, contact) in town.outlook.contacts.enumerated() {
            predictions += 1
            let predicted = town.outlook.predicted(i), met = contact.met(in: town.lineage)
            if predicted { forecastYes += 1 }
            if met { observedYes += 1 }
            if predicted && met { correctYes += 1 }
            if predicted == met { correct += 1 }
        }
        for mind in town.minds.residents {
            for belief in mind.beliefs {
                trustSum += belief.trust
                trustSamples += 1
            }
            if mind.intention.since == town.lineage.day { intentions += 1 }
            if mind.intention.progress > 0 { progress += 1 }
        }
        let data = try JSONEncoder().encode(town)
        peak = max(peak, data.count)
        let copy = try JSONDecoder().decode(VillageState.self, from: data)
        precondition(town == copy && copy.valid && data.count < VillageState.byteLimit)
    }

    func report(_ initial: VillageState, _ end: VillageState, policy: String) {
        print("Policy", policy, "watched days", end.date.day - initial.date.day,
              "family days", end.lineage.day - initial.lineage.day, "new residents", end.lineage.nextID - initial.lineage.nextID)
        print("Decisions", decisions, "changed from direct", revised, "nights", nights, "paths", paths)
        print("Meeting kinds", choices.count, "of", meetings, "shared", shared, "repaid", kindness,
              "relief", end.homes.relief - initial.homes.relief, "evening gap", delays, "of", opportunities)
        print("Goals fulfilled", completed, "abandoned", abandoned, "intentions started", intentions,
              "person-nights with progress", progress)
        print("Expected contact", forecastYes, "observed", observedYes, "true positives", correctYes)
        print("Prediction matches", correct, "of", predictions, "trust mean",
              Double(trustSum) / Double(max(1, trustSamples)), "samples", trustSamples, "peak JSON", peak)
        if !timings.isEmpty {
            let times = timings.sorted()
            print("Median seconds", times[times.count / 2], "longest", times.last!)
        }
    }
}
