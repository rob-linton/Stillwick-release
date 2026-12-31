import AppKit

/// Exercise a real relocation and a paid delivery, including a save and
/// resume on the last tick before settlement. No one is inserted on stage.
@main @MainActor enum AnimationReview {
    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let movie = args.count == 4
        for name in ["Tea", "Delivery", "Greeting"] {
            let delivery = name == "Delivery", brief = name == "Greeting"
            if movie && args[3] != name { continue }
            let opening = FeedAgreements.scene(delivery: delivery, brief: brief)
            let scene = opening.familyScene.first!
            let sites = NeighbourPlan(opening).bookings.filter { $0.site.lane.panel == scene.panel }
            let path = FamilyMarch(scene, day: opening.lineage.day, avoiding: Set(sites.map(\.site)))
            try verify(opening, path: path, delivery: delivery)
            let stop = path.lane.counter
            let poses = delivery ? [651, 716, 900, 1010] : brief ? [714, 796, 886, 1070] : [698, 778, 883, 998]
            for tick in movie ? [366] : poses {
                var state = opening
                state.advance(tick, streets: FeedAgreements.streets)
                try await ReviewClip.draw(state, streets: FeedAgreements.streets, name: name + String(tick),
                    panel: scene.panel, stop: stop, center: stop.x, count: 480, bundle: bundle,
                    directory: movie ? nil : URL(fileURLWithPath: args[2]))
            }
            if !movie {
                print(name, scene.panel, scene.people.map(\.name), "stride, pose timing and resumption passed")
            }
        }
    }

    static func verify(_ state: VillageState, path: FamilyMarch, delivery: Bool) throws {
        let scene = path.scene
        let half = NeighbourShift.midpoint
        let promise = state.social.appointment(at: state.elapsed + half)!
        precondition(scene.commitment && scene.people.map(\.id) == promise.performers)
        let leader = path.tracks[0], guest = path.tracks[1]
        let greeting = CommitmentGreeting(travel: path.travel)
        let wave = scene.start + greeting.wave
        precondition(path.cue(leader, at: wave).clip == (delivery ? "bow" : "wave"))
        precondition(path.cue(guest, at: wave).clip == "walk")
        for track in path.tracks {
            var tick = scene.start, walks = 0, bows = 0
            while tick < scene.end {
                let cue = path.cue(track, at: tick)
                precondition(cue.start == tick && cue.end > tick && cue.end <= scene.end)
                precondition(path.cue(track, at: cue.end - 1) == cue)
                if cue.clip == "walk" {
                    walks += 1
                    precondition(cue.end - cue.start == path.travel && track.steps > 0)
                } else if cue.clip == "bow" { bows += 1 }
                tick = cue.end
            }
            precondition(walks == 2 && bows > 0)
        }
        var copy = state
        copy.advance(half - 1, streets: FeedAgreements.streets)
        let bytes = try JSONEncoder().encode(copy)
        var resumed = try JSONDecoder().decode(VillageState.self, from: bytes)
        resumed.advance(1, streets: FeedAgreements.streets)
        precondition(resumed.valid && resumed.familyScene == [scene] &&
                     resumed.social.appointment(at: resumed.elapsed)?.status == .kept)
        if delivery {
            precondition(promise.helper == leader.person.id && promise.actor != leader.person.id)
            let paid = resumed.homes.transfers.filter {
                $0.tick == resumed.elapsed && $0.from == leader.person.id && $0.to == guest.person.id &&
                $0.sponsor == promise.actor && $0.coins == promise.fee && $0.portions == 1
            }
            precondition(paid.count == 1)
            for track in path.tracks {
                let cue = path.cue(track, at: resumed.elapsed)
                precondition(cue.clip == "give" && cue.frame(track, at: resumed.elapsed).index == 12)
                let side: CGFloat = track.index == 0 ? -1 : 1
                let x = track.stop.x + side * path.lane.approach * track.stop.height * 44 / 200
                let y = track.stop.y - track.stop.height * 102 / 200
                let stop = path.lane.counter
                precondition(abs(x - stop.x) < 0.01 && abs(y - (stop.y - stop.height * 102 / 200)) < 0.01)
            }
        } else if scene.story == .wave {
            precondition(promise.shortened && promise.kind != .wave)
            precondition(path.cue(leader, at: resumed.elapsed).clip == "wave")
            for track in path.tracks {
                let exit = path.cue(track, at: scene.start + 1000)
                precondition(exit.clip == "walk" && exit.returning)
            }
        } else {
            precondition(promise.street?.panel == scene.panel)
            precondition(path.cue(leader, at: resumed.elapsed).clip == "listen")
            precondition(path.cue(guest, at: resumed.elapsed).clip == "sip")
        }
    }
}
