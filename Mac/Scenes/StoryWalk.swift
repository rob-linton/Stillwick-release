import CoreGraphics
import Foundation

/// One shared path and pace, one whole-stride count per person. Distances
/// below use the artist's 200-unit figure. X points down the lane, Y down
/// the painting. The same transform applies at the gate and the stopping
/// point so grips stay together as both people grow in perspective.
struct StoryWalk {
    let tracks: [FamilyTrack]
    let travel: Int

    init(_ kind: StoryKind, lane: NeighbourSite.Lane, people: [Villager], pages: [FamilyPage], day: Int,
         atSite: Bool = false) {
        let scales = people.map { FamilyPage.scale($0, on: day) }
        let marks = pages.indices.map { i -> CGPoint in
            // The third neighbour looks over the reader's shoulder. Keep the
            // proposer in front on the way in and last on the way home.
            if atSite && i == 2 { return CGPoint(x: -134, y: -21) }
            return Self.offset(kind, i, scales)
        }
        let gate = lane.gate
        let front = marks.map(\.x).max() ?? 0
        let origin = Pavement(gate.x - front * lane.approach * gate.height/200, gate.y, gate.height)
        tracks = pages.indices.map { i in
            let offset = marks[i]
            func mark(_ base: Pavement) -> Pavement {
                Pavement(base.x + offset.x * lane.approach * base.height/200,
                         base.y + offset.y * base.height/200, scales[i] * base.height)
            }
            let entry = mark(origin), stop = mark(lane.counter)
            let stride = 0.2 * (entry.height + stop.height)
            let steps = max(1, Int((abs(entry.x-stop.x)/stride).rounded()))
            return FamilyTrack(person: people[i], page: pages[i], index: i, entry: entry, stop: stop, steps: steps)
        }
        let pace = kind == .comfort || kind == .walk || kind == .escort ? 68 : 59
        let distance = abs(origin.x-lane.counter.x) / (0.2 * (origin.height+lane.counter.height))
        travel = min(598, max(300, 14 + Int(distance * CGFloat(pace))))
    }

    private static func offset(_ kind: StoryKind, _ i: Int, _ scales: [CGFloat]) -> CGPoint {
        let side: CGFloat = i.isMultiple(of: 2) ? 1 : -1
        let scale = scales[i]
        if i >= 2 {
            // Leave an open view of the table between both shoulders.
            return CGPoint(x: side * (158 + CGFloat(i/4)*80), y: -14)
        }
        switch kind {
        case .escort:
            // Hand centres are (-28,-92) and (39,-121) in the two books.
            return i == 0 ? CGPoint(x: 28 * scale, y: 0) :
                CGPoint(x: -39 * scale, y: 121 * scale - 92 * scales[0])
        case .share, .repay, .flowers:
            // Both palms arrive at the same point regardless of age.
            return CGPoint(x: side * 44 * scale, y: 102 * (scale-1))
        case .comfort:
            return CGPoint(x: side * 26 * scale, y: 112 * (scale-1) - CGFloat(i)*7)
        case .tea, .picnic, .fireside, .feast:
            // Both bowls rest on the saucers at ±35, height 78.
            return CGPoint(x: side * (35 + 40 * scale), y: 78 * (scale-1))
        case .walk:
            return CGPoint(x: side * 29, y: i == 0 ? 0 : -14)
        case .rivalry:
            return CGPoint(x: side * 84, y: -CGFloat(i)*7)
        case .lanterns, .wave, .traveller:
            return CGPoint(x: side * 55, y: -CGFloat(i)*6)
        }
    }
}
