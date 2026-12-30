/// Keep the optional audio and film edits on the exact same appointments.
enum PostShots {
    static let streets = District(StreetPanel.allCases)
    static let hour = NeighbourShift.duration

    static func order(letterOnly: Bool = false) -> [PostAction] {
        let delivery: [PostAction] = [.write,.post,.sort,.look,.read,.reply,.visit]
        let everyday = PostAction.allCases.filter { !delivery.contains($0) }
        return delivery + (letterOnly ? [] : everyday)
    }

    static func range(_ action: PostAction) -> Range<Int> {
        action == .together ? 416..<926 : 618..<1180
    }

    static func examples() -> [PostAction: VillageState] {
        var result = [PostAction: VillageState]()
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        for _ in 0..<(24*360) {
            if let action = state.familyScene.first?.post, result[action] == nil {
                result[action] = state
                if result.count == PostAction.allCases.count { break }
            }
            state.advance(hour, streets: streets)
        }
        return result
    }
}
