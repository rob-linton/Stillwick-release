import QuartzCore

/// Only the current hour's small drawings have backing stores. Each move
/// is a finite Core Animation segment rejoined at the saved clock offset.
@MainActor
final class DomesticStage {
    let stage = CALayer()
    private let bundle: Bundle
    private let door: SlidingDoor
    private let rooms: [DomesticRoom]
    private let scale: CGFloat
    private var hour: Int?
    private var last: Int?

    init(panel: StreetPanel, bundle: Bundle) {
        self.bundle = bundle
        door = SlidingDoor(panel)
        rooms = DomesticRoom.placements(panel)
        scale = panel == .market ? 1 : 2
        stage.name = "Stillwick.Homes"
        stage.zPosition = 21
        stage.bounds = CGRect(origin: .zero, size: StreetJourney.size(for: panel))
    }

    func update(_ state: VillageState, moving: Bool) {
        let slot = state.elapsed / NeighbourShift.duration
        if moving, hour == slot, let last, (0...120).contains(state.elapsed - last) {
            self.last = state.elapsed
            return
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        hour = slot
        last = moving ? state.elapsed : nil
        stage.sublayers = nil
        let light = state.date.hour
        stage.isHidden = !(6...21).contains(light)
        guard !stage.isHidden else { return }
        let time = RoomTime(tick: state.elapsed, moving: moving)
        if light == door.hour { door.reveal(on: stage, scale: scale, bundle: bundle, time: time) }
        for room in rooms {
            let width = room.width, height = room.height
            let pane = CALayer()
            pane.bounds = CGRect(x: 0, y: 0, width: width, height: height)
            pane.position = CGPoint(x: (room.x + width/2) * scale,
                y: stage.bounds.height - (room.y + (height + abs(room.rise))/2) * scale)
            pane.setAffineTransform(CGAffineTransform(a: scale, b: -scale * room.rise / width,
                                                     c: 0, d: scale, tx: 0, ty: 0))
            stage.addSublayer(pane)
            let atHome = room.indoors(state)
            if room.washing && state.season != .winter && (9...15).contains(light) {
                wash(pane, width, light, time)
            }
            if light == 6 || light == 7 || light >= 17 {
                window(pane, room, light, atHome, state.lineage.day, time)
            }
            if (light == 6 || light == 7 || light == 19) && !atHome.isEmpty {
                kettle(pane, time)
            }
        }
    }

    private func window(_ pane: CALayer, _ room: DomesticRoom, _ hour: Int, _ people: [Villager],
                        _ day: Int, _ time: RoomTime) {
        let w = room.width, h = room.height
        let glass = CALayer()
        glass.frame = pane.bounds
        glass.masksToBounds = true
        pane.addSublayer(glass)
        if !people.isEmpty {
            let glow = time.layer(glass, DayInk.bloom(0xffbc4d).image(), w*1.6, h*1.6, w*0.5, h*0.4)
            time.move(glow, "position.x", [w*0.16,w*0.18,w*0.68,w*0.78,w*0.78], [0,0.17,0.41,0.66,1])
            time.move(glow, "opacity", [0,0.4,0.65,0.45,0], [0,0.11,0.48,0.8,1])
            for (i, person) in people.prefix(2).enumerated() {
                let child = !person.stage(on: day).grown
                let size = h * (child ? 0.52 : 0.81)
                let figure = time.layer(glass, DomesticInk.silhouette(small: child),
                                        size * 0.69, size, 0, size*0.47)
                let opposite = i == 1
                if opposite { figure.setAffineTransform(CGAffineTransform(scaleX: -1, y: 1)) }
                let x = [-0.4,-0.4,0.18,0.35,0.35,0.4,1.5,1.5].map { w * CGFloat(opposite ? 1 - $0 : $0) }
                let start = 0.06 + Double((person.id + hour) % 4) * 0.05
                let stops = [0,start,start+0.08,start+0.14,0.48,0.64,0.84,1]
                time.move(figure, "position.x", x, stops)
                time.move(figure, "position.y", [0.43,0.44,0.45,0.47,0.43,0.47,0.46,0.46].map { size * $0 }, stops)
                figure.opacity = 0.78
            }
        }
        let dye = room.home % 2 == 0 ? 0xa64843 : 0x365775
        let cotton = DomesticInk.drape(dye)
        for left in [true, false] {
            let curtain = time.layer(glass, cotton, w*0.60, h, 0, h/2)
            if !left { curtain.setAffineTransform(CGAffineTransform(scaleX: -1, y: 1)) }
            let edge: CGFloat = -0.15, closed: CGFloat = 0.26
            let opening = hour == 6, closing = hour == 21
            let from = opening ? closed : edge, to = closing ? closed : edge
            let widths = [from, from, to, to].map { w * (left ? $0 : 1-$0) }
            time.move(curtain, "position.x", widths, opening ? [0,0.27,0.41,1] : [0,0.63,0.8,1])
            let alpha: [CGFloat] = hour == 7 ? [0.83,0.83,0,0] : hour == 17 ? [0,0,0.83,0.83] :
                closing ? [0.83,0.83,0.83,0] : opening ? [0,0.83,0.83,0.83] : [0.83,0.83,0.83,0.83]
            time.move(curtain, "opacity", alpha, [0,0.12,0.88,1])
        }
        // Timber across the silhouettes reads as movement behind glass.
        for i in 1..<room.columns {
            let bar = CALayer()
            bar.backgroundColor = DayPalette.color(0x442735, 0.65)
            bar.frame = CGRect(x: w * CGFloat(i) / CGFloat(room.columns) - 0.36, y: 0, width: 0.72, height: h)
            glass.addSublayer(bar)
        }
    }

    private func wash(_ pane: CALayer, _ w: CGFloat, _ hour: Int, _ time: RoomTime) {
        let linen = time.layer(pane, DomesticInk.washing(), w*1.22, w*0.39, w/2, -w*0.10)
        let up: CGFloat = hour == 9 ? 0 : 1, down: CGFloat = hour == 15 ? 0 : 1
        time.move(linen, "opacity", [up,1,1,down], [0,0.14,0.86,1])
        time.move(linen, "transform.rotation.z", [0,0.026,-0.01,0.014,0,-0.028,0], [0,0.16,0.26,0.33,0.5,0.78,1])
    }

    private func kettle(_ pane: CALayer, _ time: RoomTime) {
        let steam = DayInk.bloom(0xfffce0).image()
        for i in 0...2 {
            let start = 0.11 + Double(i)*0.21
            let puff = time.layer(pane, steam, 20, 26, 0, 0)
            let stops = [0,start,start+0.04,start+0.16,start+0.28,1]
            time.move(puff, "opacity", [0,0,0.48,0.26,0,0], stops)
            time.move(puff, "position.y", [2,4,12,31,50,50], stops)
            time.move(puff, "position.x", [5,5,7,4,18,19], stops)
            time.move(puff, "transform.scale", [0.1,0.2,0.42,0.95,1.4,1.4], stops)
        }
    }
}
