import Foundation

/// Each clip begins and ends in the ready pose. The smith finishes a stroke,
/// signals the apprentice, then reaches the stool one second into receive.
struct Gesture: Equatable {
    let clip: String
    let start, length: Int
    var x: CGFloat = 0
    var facing: CGFloat = 1
    var distance: CGFloat = 0
    var end: Int { start + length }
}

enum Workshop {
    static func action(_ state: VillageState) -> Gesture {
        let now = state.phase, plan = state.schedule
        let greeting = plan.offer - 90
        let receive = plan.take - 60
        if now >= receive && now < receive + 150 {
            return Gesture(clip: "receive", start: receive, length: 150)
        }
        if now >= greeting && now < receive {
            if now < plan.offer { return Gesture(clip: "greet", start: greeting, length: 90) }
            return Gesture(clip: "rest", start: plan.offer, length: receive - plan.offer)
        }
        let away = plan.smithAway
        if away.contains(now) {
            return Gesture(clip: "vacant", start: away.lowerBound, length: away.count)
        }
        if !away.isEmpty && (away.lowerBound-90..<away.lowerBound).contains(now) {
            return Gesture(clip: "depart", start: away.lowerBound-90, length: 90)
        }
        if !away.isEmpty && (away.upperBound..<(away.upperBound+90)).contains(now) {
            return Gesture(clip: "arrive", start: away.upperBound, length: 90)
        }
        let returning = !away.isEmpty && now >= away.upperBound
        let origin = now < greeting ? 0 : returning ? away.upperBound + 90 : receive + 150
        let limit = now < greeting ? greeting : returning || away.isEmpty ? plan.end : away.lowerBound - 90
        let step = (now - origin) / 90
        let start = origin + step * 90
        let remaining = min(90, limit - start)
        let observe = (step + Int(state.job.seed % 7)) % 7
        let clip = remaining < 90 ? "rest" : observe == 3 ? "watch" : observe == 5 ? "rest" : "work"
        return Gesture(clip: clip, start: start, length: remaining)
    }
}
