import AppKit

@MainActor @main enum PassengerTests {
    static let hour = NeighbourShift.duration
    static let all = District(StreetPanel.allCases)

    static func main() throws {
        let before = try firstArrival()
        let folder = CommandLine.arguments.dropFirst().first.map { URL(fileURLWithPath: $0) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        for panel in StreetPanel.allCases {
            let district = District([panel])
            var state = before
            state.advance(1, streets: district)
            guard let flight = PassengerFlight(state) else { throw Failure.booking }
            precondition(state.valid && flight.panel == panel && flight.inbound)
            precondition(state.stories.current?.cast.last == flight.passenger)
            for other in StreetPanel.allCases where other != panel {
                let distant = PassengerStage(panel: other)
                distant.update(state, moving: true)
                precondition(distant.stage.isHidden && distant.stage.sublayers == nil)
            }
            let layer = PassengerStage(panel: panel)
            check(flight)
            state.advance(hour / 2, streets: district)
            layer.update(state, moving: true)
            let carrier = layer.stage.sublayers![0]
            let pose = flight.pose(hour / 2)
            precondition(!layer.stage.isHidden && carrier.position == pose.anchor)
            precondition(carrier.animation(forKey: "position")?.timeOffset == 15)
            let prop = parts(carrier).first { $0.name == "Stillwick.Propeller" }!
            precondition(prop.animation(forKey: "transform.rotation.z")?.duration == 30)
            let bytes = parts(carrier).reduce(0) { count, layer in
                guard let contents = layer.contents else { return count }
                let stamp = contents as! CGImage
                return count + stamp.bytesPerRow * stamp.height
            }
            precondition((1...1024 * 1024).contains(bytes))
            layer.update(state, moving: false)
            precondition(parts(carrier).allSatisfy { ($0.animationKeys() ?? []).isEmpty })
            precondition(carrier.position == pose.anchor)
            if let folder { try preview(layer.stage, flight, in: folder) }
            layer.update(state, moving: true)
            precondition(carrier.animation(forKey: "position")?.timeOffset == 15)
            state.advance(hour / 2, streets: district)
            layer.update(state, moving: true)
            precondition(layer.stage.isHidden && carrier.superlayer == nil)
            print(panel.rawValue, "passenger arrival, pause and release,", bytes, "stamp bytes")
        }
        try departure()
    }

    enum Failure: Error { case booking, preview }

    static func firstArrival() throws -> VillageState {
        var state = VillageState(seed: 1, streets: all)
        state.setPace(.generations)
        precondition(PassengerFlight(state) == nil)
        while state.lineage.day < 72_000 {
            if state.lineage.events.contains(where: { $0.kind == .arrival }) {
                var sample = state
                for h in StoryPlan.hours {
                    sample.advance((h-sample.date.hour) * hour - 1, streets: all)
                    let prior = sample
                    sample.advance(1, streets: all)
                    if PassengerFlight(sample)?.inbound == true { return prior }
                }
            }
            state.advance((24-state.date.hour) * hour, streets: all)
        }
        throw Failure.booking
    }

    static func check(_ flight: PassengerFlight) {
        let size = StreetJourney.size(for: flight.panel)
        var old = flight.pose(0)
        precondition(old.anchor.y > size.height)
        for tick in 1...hour {
            let pose = flight.pose(tick)
            precondition(abs(pose.anchor.x - old.anchor.x) < size.width / 1500)
            precondition(abs(pose.anchor.y - old.anchor.y) < size.height / 500)
            precondition(pose.spin > old.spin)
            old = pose
        }
        precondition(old.anchor.y > size.height)
    }

    static func parts(_ root: CALayer) -> [CALayer] {
        [root] + (root.sublayers ?? []).flatMap(parts)
    }
}
