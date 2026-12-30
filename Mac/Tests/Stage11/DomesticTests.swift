import AppKit

@main @MainActor
enum DomesticTests {
    static func main() async throws {
        let streets = District(StreetPanel.allCases)
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let review = args.count > 2 ? URL(fileURLWithPath: args[2]) : nil
        for panel in StreetPanel.allCases {
            let rooms = DomesticStage(panel: panel, bundle: bundle)
            var state = VillageState(seed: 71, streets: streets)
            state.advance(850, streets: streets)
            var animations = 0
            for _ in 0..<24 {
                let hour = state.date.hour
                rooms.update(state, moving: true)
                let active = descendants(rooms.stage)
                let keys = active.flatMap { layer in
                    (layer.animationKeys() ?? []).compactMap { layer.animation(forKey: $0) }
                }
                precondition(keys.allSatisfy { max(1,Double($0.repeatCount)) * $0.duration <= 30 })
                animations += keys.count
                rooms.update(state, moving: true)
                precondition(descendants(rooms.stage) == active)
                rooms.update(state, moving: false)
                precondition(descendants(rooms.stage).allSatisfy { ($0.animationKeys() ?? []).isEmpty })
                if !(6...21).contains(hour) {
                    precondition(rooms.stage.isHidden && rooms.stage.sublayers == nil)
                }
                let door = SlidingDoor(panel)
                precondition(active.contains { $0.name == "Stillwick.Hall" } == (door.hour == hour))
                if hour == door.hour {
                    guard let person = descendants(rooms.stage).first(where: { $0.name == "Stillwick.HallWalker" }),
                          let art = person.contents else { preconditionFailure("No door walk") }
                    precondition((art as! CGImage).width == 84)
                }
                if let review, hour == door.hour {
                    let scale: CGFloat = panel == .market ? 1 : 2
                    let mark = Pavement(door.frame.midX*scale, door.frame.midY*scale + 100, 170)
                    try await ReviewClip.draw(state, streets: streets, name: "\(panel.rawValue)-hall",
                        panel: panel, stop: mark, center: mark.x, count: 1, bundle: bundle, directory: review)
                }
                if let review, [6,12,19,21].contains(hour) {
                    let room = DomesticRoom.placements(panel).first(where: { $0.washing })!
                    let scale: CGFloat = panel == .market ? 1 : 2
                    let mark = Pavement((room.x+room.width/2)*scale, room.y*scale + 100, 170)
                    try await ReviewClip.draw(state, streets: streets, name: "\(panel.rawValue)-\(hour)",
                        panel: panel, stop: mark, center: mark.x, count: 1, bundle: bundle, directory: review)
                }
                state.advance(NeighbourShift.duration, streets: streets)
            }
            precondition(animations > 0)
        }
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        let rooms = StreetPanel.allCases.flatMap(DomesticRoom.placements)
        for _ in 0..<240 {
            town.advance(24 * NeighbourShift.duration, streets: streets)
            let visible = rooms.flatMap { $0.indoors(town).map(\.id) }
            precondition(Set(visible).count == visible.count)
        }
        print("Domestic rooms on three panels, 24 hours each, bounded segments and quiet nights")
    }

    static func descendants(_ layer: CALayer) -> [CALayer] {
        [layer] + (layer.sublayers ?? []).flatMap(descendants)
    }
}
