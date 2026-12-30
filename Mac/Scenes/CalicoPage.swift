/// The cat follows the splash loop independently of the delivery round.
/// Keep startle with the following movement so even the short turn before
/// a nap needs at most two sets of drawings during lookahead.
enum CalicoPage: String, GesturePage {
    case watch, move, sleep

    var clips: [String] {
        switch self {
        case .watch: return ["watch", "rest"]
        case .move: return ["startle", "groom", "rise", "walk", "sit", "turn"]
        case .sleep: return ["lie", "nap", "wake"]
        }
    }

    private static let byClip = Dictionary(uniqueKeysWithValues:
        allCases.flatMap { key in key.clips.map { ($0, key) } })

    static func page(for gesture: Gesture) -> Self {
        // Only the engine constructs gestures. The build verifies that
        // every clip in the source book has a page.
        byClip[gesture.clip]!
    }

    static func required(_ state: VillageState, visible: Set<StreetPanel>) -> [Self] {
        guard visible.contains(.market) else { return [] }
        let limit = state.elapsed + 2 * VillageClock.rate
        var result = [Self]()
        for lap in (state.elapsed / Calico.period)...(limit / Calico.period) {
            let origin = lap * Calico.period
            for pose in Calico.actions(seed: state.seed, lap: lap)
                where origin + pose.end > state.elapsed && origin + pose.start <= limit {
                let key = page(for: pose)
                if !result.contains(key) { result.append(key) }
            }
        }
        return result
    }
}
