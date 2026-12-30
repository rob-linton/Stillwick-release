import AppKit

/// An isolated review uses the compiled local model without waiting
/// for physical idle. The actual saver can only receive a confirmed label.
enum ProvisionVisual {
    static func dayOne(_ streets: District, tick: Int = 11_700) -> VillageState {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(9_900, streets: streets)
        precondition(tick >= state.elapsed && state.date.minute == 30)
        acceptLunch(&state, streets)
        state.advance(tick - state.elapsed, streets: streets)
        precondition(state.valid && state.neighbourhood.society.help?.recipient == .post)
        return state
    }

    static func acceptLunch(_ state: inout VillageState, _ streets: District) {
        let request = HelpRequest(state)!
        let index = HelpFeatures.rank(request.plan.options.map(\.features))!
        var agent = VillageAgent(state, streets: streets)
        agent.start(0, streets: streets)
        precondition(agent.accept(request, label: index))
        state = agent.state
    }

    @MainActor static func check(_ bundle: Bundle) {
        checkClearance()
        for panel in StreetPanel.allCases {
            let streets = District([panel])
            let state = dayOne(streets)
            let visits = NeighbourPlan(state).bookings.filter { $0.person == .baker || $0.person == .post }
            precondition(visits.count == 2 && visits[0].site == visits[1].site)
            precondition(visits.allSatisfy { $0.cue(at: state.elapsed).clip == "pass" })
            let images = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
            let library = images.motion!, stage = NeighbourStage(panel: panel, images: images)
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            defer { CATransaction.commit(); CATransaction.flush() }
            precondition(stage.update(state, moving: true) > 0)
            let counter = stage.layers.first { $0.name == "Stillwick.Counter.\(visits[0].site)" }!
            let parcel = counter.sublayers!.last!
            let pixels = (parcel.contents as! CGImage).dataProvider!.data! as Data
            precondition(pixels == TradeInk.roll.image()!.dataProvider!.data! as Data)
            let motion = parcel.animation(forKey: "position") as! CAKeyframeAnimation
            let path = motion.values as! [NSValue]
            precondition(path[12].pointValue == parcel.position && parcel.opacity == 1)
            precondition(motion.duration == 1 && motion.timeOffset == 0.5 && motion.repeatCount == 0)
            let hands = visits.map { visit -> CALayer in
                let actor = stage.layers.first { $0.name == "Stillwick.Neighbour." + visit.person.rawValue }!
                precondition(!actor.isHidden)
                let arm = actor.sublayers!.first!, scale = arm.bounds.height / 216
                let palm = CGPoint(x: arm.position.x + arm.affineTransform().a * 48 * scale,
                                   y: arm.position.y + 102 * scale)
                precondition(parcel.frame.contains(palm), "The noon loaf missed a hand")
                return arm
            }
            let position = parcel.position
            library.suspend()
            precondition(library.idle && stage.update(state, moving: false) > 0)
            precondition(parcel.position == position && !parcel.isHidden)
            precondition((hands + [parcel]).allSatisfy { $0.animationKeys()?.isEmpty ?? true })
            var done = state
            done.advance(30, streets: streets)
            _ = stage.update(done, moving: false)
            precondition(parcel.isHidden && parcel.contents == nil)
        }
        print("Three streets, one loaf between both hands, exact pause and release passed")
    }

    /// Exercise every feasible family lane at noon, including the alternate
    /// offers the model did not choose. Check the narrow one-panel crops too.
    private static func checkClearance() {
        for bits in 0...7 where bits != District.marketHidden.rawValue {
            let streets = District(rawValue: bits)
            var state = VillageState(seed: 71, streets: streets)
            state.advance(9_900, streets: streets)
            var unseen = Set(HelpChoice.neighbours)
            for _ in 0..<48 where !unseen.isEmpty {
                defer { state.advance(43_200, streets: streets) }
                guard let request = HelpRequest(state) else { continue }
                for label in request.plan.options.indices {
                    guard let choice = request.plan.choice(at: label), let person = choice.recipient,
                          unseen.remove(person) != nil else { continue }
                    var booked = state
                    booked.record(choice)
                    booked.advance(NeighbourShift.duration, streets: streets)
                    let all = NeighbourPlan(booked).bookings
                    let pair = all.filter { $0.person == .baker || $0.person == person }
                    precondition(pair.count == 2 && pair[0].site == pair[1].site)
                    let site = pair[0].site
                    for family in booked.familyScene where family.panel == site.lane.panel {
                        let march = FamilyMarch(family, day: booked.lineage.day, avoiding: Set(all.map(\.site)))
                        for track in march.tracks {
                            for actor in pair {
                                let stop = track.stop, other = actor.target
                                let h = min(stop.height, other.height)
                                precondition(abs(stop.x - other.x) > 0.4 * h || abs(stop.y - other.y) > h)
                            }
                        }
                    }
                }
            }
            precondition(unseen.isEmpty)
        }
    }
}
