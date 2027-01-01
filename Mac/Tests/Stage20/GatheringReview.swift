import AppKit

/// Follow a real booking on each street through the end of the work.
@main @MainActor enum GatheringReview {
    static let streets = District(StreetPanel.allCases)
    struct Sequence {
        let meeting: VillageState
        let work: VillageState
    }

    static func examples() -> [Visit: Sequence] {
        var town = VillageState(seed: 71, streets: streets)
        town.useStage20Policy()
        town.setPace(.generations)
        var visits = [Int: VillageState](), result = [Visit: Sequence]()
        for _ in 0..<(24 * 70) {
            town.advance(NeighbourShift.duration, streets: streets)
            if let call = town.collective.call, call.cast.count == 3 { visits[call.id] = town }
            guard let work = town.places.call, work.action == .finish,
                  let project = town.collective.projects.first(where: { $0.kind == work.kind && $0.status == .approved }),
                  let meeting = visits[project.id], result[work.street] == nil else { continue }
            precondition(town.life.appointment?.cast.first == project.workers.first?.id)
            var completed = town
            completed.advance(NeighbourShift.midpoint, streets: streets)
            precondition(completed.valid && completed.collective.projects.first { $0.id == project.id }?.status == .completed)
            result[work.street] = Sequence(meeting: meeting, work: town)
            if result.count == Visit.allCases.count { return result }
        }
        preconditionFailure("Expected three streets with completed projects")
    }

    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let out = URL(fileURLWithPath: args[2])
        let recording = args.count == 4
        if !recording {
            GatheringChecks.coverage()
            try await GatheringLunch.review(bundle: bundle, out: out)
        }
        let scenes = examples()
        for street in Visit.allCases {
            let pair = scenes[street]!
            let meeting = pair.meeting
            if !recording {
                try GatheringChecks.handoff(meeting, streets: streets, bundle: bundle)
                print(street.rawValue, meeting.collective.call!.kind.title, meeting.familyScene[0].people.map(\.name),
                      "inspect", meeting.elapsed + 900, "complete", pair.work.elapsed + 900)
            }
            for (opening, action) in [(meeting, "Plan"), (pair.work, "Finish")] {
                let name = street.rawValue + action
                if recording && args[3] != name { continue }
                let scene = opening.familyScene[0]
                let occupied = Set(NeighbourPlan(opening).bookings.map(\.site))
                let march = FamilyMarch(scene, day: opening.lineage.day, avoiding: occupied)
                let stop = march.lane.counter
                let ticks = recording ? [420] : (action == "Plan" ? [690, 900, 1040] : [930])
                for offset in ticks {
                    var state = opening
                    state.advance(offset, streets: streets)
                    try await ReviewClip.draw(state, streets: streets, name: name + String(offset), panel: scene.panel,
                                              stop: stop, center: stop.x, count: 480, bundle: bundle,
                                              directory: recording ? nil : out)
                }
            }
        }
    }
}
