import AppKit

extension NeighbourTests {
    /// Seed 71 includes an oven lesson on the first day and a return gift
    /// on the second. Sample guests on either side of the settlement tick.
    static func social(_ bundle: Bundle) async throws {
        let visits: [(Int, SocialMeeting, [Int])] = [
            (6, .riverside, [510, 610, 934, 1072]),
            (8, .pupil, [862]),
            (13, .supper, [681, 810, 900, 1005, 1121]),
            (38, .gift, [900])
        ]
        let streets = District(all)
        var state = VillageState(seed: 71, streets: streets)
        for (index, kind, samples) in visits {
            state.advance(index * hour - state.elapsed, streets: streets)
            let party = NeighbourPlan(state).bookings.filter { $0.meeting == kind }
            precondition(party.count == (kind == .pupil ? 1 : 2))
            let site = party[0].site, panel = site.lane.panel
            precondition(party.allSatisfy { $0.site == site })
            for visit in party { checkSocialCues(visit) }
            if kind == .pupil {
                precondition(party[0].person == .child)
                let baker = NeighbourPlan(state).bookings.first { $0.person == .baker }!
                precondition(baker.site == site && baker.cue(at: state.elapsed + half).page == .job(.baker, .action))
            } else {
                let host = party.first { $0.keeper }!, guest = party.first { !$0.keeper }!
                precondition(host.shift.partner == guest.person && guest.shift.partner == host.person)
                if kind == .riverside { precondition(host.person == .elder && guest.person == .child) }
                // Each walker can take a different number of steps. Their
                // relative spacing follows the depth of the same path.
                for tick in state.elapsed..<state.elapsed+hour {
                    let a = host.cue(at: tick), b = guest.cue(at: tick)
                    precondition((a.clip == "outside") == (b.clip == "outside"))
                    precondition((a.clip == "walk") == (b.clip == "walk"))
                    if a.clip != "walk" { continue }
                    let left = a.frame(at: tick).foot, right = b.frame(at: tick).foot
                    let unit = left.height / host.scale
                    precondition(abs(unit - right.height / guest.scale) < 0.001)
                    let gap = (host.target.x - guest.target.x) / host.target.height
                    precondition(abs(left.x - right.x - unit * gap) < 0.001)
                    precondition(a.facing == b.facing && a.start == b.start && a.end == b.end)
                }
            }
            for offset in samples {
                var snapshot = state
                snapshot.advance(offset, streets: streets)
                checkPrefetch(snapshot, visible: [panel])
                let others = Set(all).subtracting([panel])
                checkPrefetch(snapshot, visible: others)
                let visible = Set(NeighbourPlan.pages(snapshot, visible: others).map(\.person))
                precondition(visible.isDisjoint(with: party.map(\.person)))
                autoreleasepool { socialLayers(bundle, snapshot, party, kind) }
            }
        }
        print("Companions, oven lesson, seated tea and one gift verified in motion and at rest")
    }

    private static func checkSocialCues(_ visit: NeighbourPlan.Booking) {
        let lengths = ["wave": 36, "talk": 48, "watch": 36, "offer": 24,
                       "sit": 36, "listen": 36, "sip": 48, "rise": 36]
        var cursor = visit.shift.start, seen = Set<String>()
        while cursor < visit.shift.end {
            let cue = visit.cue(at: cursor)
            precondition(cue.start == cursor && cue.end > cursor && cue.end <= visit.shift.end)
            if let count = lengths[cue.clip] {
                seen.insert(cue.clip)
                let social = NeighbourPage.social(visit.person)
                precondition(cue.page == (social.clips.contains(cue.clip) ? social : .salon(visit.person)))
                precondition((cue.end - cursor) * 24 == count * 60)
                for tick in cursor..<cue.end {
                    precondition(cue.frame(at: tick).index == (tick - cursor) * 24 / 60)
                }
                precondition(cue.frame(at: cue.end).index == count - 1)
            }
            cursor = cue.end
            if cursor < visit.shift.end && cue.clip != "outside" {
                let next = visit.cue(at: cursor)
                if next.clip == "outside" { continue }
                let a = cue.frame(at: cursor).foot, b = next.frame(at: cursor).foot
                precondition(abs(a.x-b.x) < 0.001 && abs(a.y-b.y) < 0.001 && abs(a.height-b.height) < 0.001)
                precondition(next.facing == (cue.clip == "turn" ? -cue.facing : cue.facing))
            }
        }
        switch visit.meeting! {
        case .supper: precondition(seen.isSuperset(of: ["sit", "sip", "listen", "rise"]))
        case .pupil: precondition(seen == ["wave", "watch", "talk"])
        case .gift: precondition(seen == ["wave", "watch", "talk", "offer"])
        case .riverside: precondition(seen.isSuperset(of: ["talk", "watch"]))
        }
    }

    private static func socialLayers(_ bundle: Bundle, _ state: VillageState,
                                     _ party: [NeighbourPlan.Booking], _ kind: SocialMeeting) {
        let panel = party[0].site.lane.panel, tick = state.elapsed
        let height = StreetJourney.size(for: panel).height
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let library = images.motion!, stage = VillageStage(panel: panel, images: images)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        precondition(stage.update(state, moving: true) > 0)
        // A resize reapplies the full viewport to each root layer.
        let host = CALayer(), video = CALayer()
        video.frame = CGRect(x: 0, y: 0, width: 3440, height: 1440)
        host.addSublayer(video)
        stage.place(above: video)
        let actors = party.map { visit -> CALayer in
            let name = "Stillwick.Neighbour." + visit.person.rawValue
            let root = stage.layers.first { $0.name == name }!
            precondition(!root.isHidden && root.mask?.contents != nil)
            return root.sublayers!.first!
        }
        var held = [Data]()
        for (visit, actor) in zip(party, actors) {
            let cue = visit.cue(at: tick), book = library.drawing(cue.page)!
            let clip = book.clips[cue.clip]!, frame = cue.frame(at: tick)
            let rect = book.sheet.rect(clip.cells[frame.index])
            precondition(actor.position == CGPoint(x: frame.foot.x, y: height - frame.foot.y))
            precondition(actor.contentsRect == rect && actor.affineTransform().a == cue.facing)
            let motion = actor.animation(forKey: "contentsRect") as! CAKeyframeAnimation
            precondition(motion.calculationMode == .discrete && motion.duration == Double(cue.end-cue.start)/60)
            precondition(motion.timeOffset == Double(tick-cue.start)/60 && motion.repeatCount == 0)
            let cells = motion.values as! [NSValue]
            precondition(cells.count == cue.end-cue.start && cells[tick-cue.start].rectValue == rect)
            if cue.clip != "walk" {
                for (i, cell) in cells.enumerated() {
                    precondition(cell.rectValue == book.sheet.rect(clip.cells[i*24/60]))
                }
            }
            let expected = images.restingCell(cue.page, book: book, rect: rect)!
            held.append(expected.dataProvider!.data! as Data)
        }
        let table = stage.layers.first { $0.name == "Stillwick.TeaTable" }!
        let goods = stage.layers.filter { $0.name?.hasPrefix("Stillwick.Counter.") == true }
            .compactMap { $0.sublayers?.last }.filter { !$0.isHidden }
        let offset = tick - party[0].shift.start
        precondition(table.isHidden == (kind != .supper))
        precondition(goods.count == (kind == .gift ? 1 : 0))
        if kind == .supper { checkSupper(table.sublayers!.first!, actors, offset) }
        if kind == .gift { checkRoll(goods[0], actors) }
        let positions = actors.map(\.position)
        library.suspend()
        precondition(library.idle && stage.update(state, moving: false) > 0)
        _ = RestingScene(stage)
        precondition(actors.map(\.position) == positions)
        for (actor, expected) in zip(actors, held) {
            let cell = actor.contents as! CGImage
            precondition(cell.width == 168 && cell.height == 324 && cell.dataProvider!.data! as Data == expected)
        }
        for part in actors + goods + table.sublayers! {
            precondition(part.animationKeys()?.isEmpty ?? true)
        }
        if kind == .supper { precondition(!table.isHidden && table.sublayers!.first!.contents != nil) }
        if kind == .gift { precondition(!goods[0].isHidden && goods[0].opacity == 1) }
        var gone = state
        gone.advance(hour-offset, streets: District(all.filter { $0 != panel }))
        _ = stage.update(gone, moving: false)
        precondition(table.isHidden && (actors + goods + table.sublayers!).allSatisfy { $0.contents == nil })
    }

    private static func checkFade(_ layer: CALayer, _ duration: Double, _ offset: Double) {
        let fade = layer.animation(forKey: "opacity") as! CAKeyframeAnimation
        precondition(fade.duration == duration && abs(fade.timeOffset - offset) < 0.0001)
        precondition(fade.repeatCount == 0 && fade.fillMode == .forwards && !fade.isRemovedOnCompletion)
        precondition((fade.values as! [NSNumber]).map(\.intValue) == [0, 1, 1, 0])
    }

    private static func checkSupper(_ table: CALayer, _ actors: [CALayer], _ offset: Int) {
        let scale = actors[0].bounds.height / 216
        let ink = table.contents as! CGImage
        precondition(ink.width == 288 && ink.height == 372)
        precondition(table.anchorPoint == CGPoint(x: 0.5, y: 0))
        precondition(abs(table.bounds.width - 96*scale) < 0.001 && abs(table.bounds.height - 124*scale) < 0.001)
        precondition(abs(table.position.x - (actors[0].position.x + actors[1].position.x)/2) < 0.001)
        let elapsed = Double(offset-660) / 60
        checkFade(table, 8, elapsed)
        precondition(abs(Double(table.opacity) - min(1, min(elapsed, 8-elapsed)/0.8)) < 0.001)
        // The chair and cup are baked into the actor. The rim of the table
        // must be exactly 78 units above both soles when the cups land.
        for actor in actors {
            let facing = actor.affineTransform().a
            precondition(abs(actor.bounds.width - 112*scale) < 0.001)
            precondition(abs(actor.position.x + facing*40*scale - (table.position.x - facing*35*scale)) < 0.001)
            let cupBase = actor.frame.minY + (8+78)*scale
            precondition(abs(cupBase - (table.frame.minY + 78*table.bounds.height/124)) < 0.001)
            let seat = CGRect(x: actor.position.x - (facing*16 + 26)*scale,
                              y: actor.position.y, width: 52*scale, height: 52*scale)
            precondition(actor.frame.contains(seat) && !table.frame.intersects(seat))
        }
    }

    private static func checkRoll(_ parcel: CALayer, _ actors: [CALayer]) {
        checkFade(parcel, 1, 0.5)
        let image = parcel.contents as! CGImage
        precondition(image.dataProvider!.data! as Data == TradeInk.roll.image()!.dataProvider!.data! as Data)
        let motion = parcel.animation(forKey: "position") as! CAKeyframeAnimation
        let path = motion.values as! [NSValue]
        precondition(path.count == 25 && motion.repeatCount == 0 && motion.duration == 1)
        precondition(path[12].pointValue == parcel.position && parcel.opacity == 1)
        for actor in actors {
            let scale = actor.bounds.height / 216
            let palm = CGPoint(x: actor.position.x + actor.affineTransform().a * 48 * scale,
                               y: actor.position.y + 102 * scale)
            precondition(parcel.frame.contains(palm), "Gift missed a palm")
        }
    }
}
