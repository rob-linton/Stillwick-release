import QuartzCore

/// Coordinates follow the market grid and half-size side streets. The
/// bakery sits astride the seam between West and the market.
@MainActor
final class ShopShutters {
    let stage = CALayer()
    private var doors = [Door]()
    private var previous: Int?

    init(panel: StreetPanel) {
        let size = StreetJourney.size(for: panel)
        stage.name = "Stillwick.Shops"
        stage.bounds = CGRect(origin: .zero, size: size)
        stage.zPosition = 0.08
        func add(_ trade: LifeTrade, _ rect: CGRect, _ colour: Int) {
            let scale: CGFloat = panel == .market ? 1 : 2
            let frame = CGRect(x: rect.minX*scale, y: size.height - rect.maxY*scale,
                               width: rect.width*scale, height: rect.height*scale)
            let door = Door(trade, frame, colour)
            stage.addSublayer(door.aperture)
            doors.append(door)
        }
        switch panel {
        case .market: add(.baker, CGRect(x: 0, y: 472, width: 168, height: 229), 0x233968)
        case .east: add(.tea, CGRect(x: 1605, y: 396, width: 115, height: 105), 0x8e3040)
        case .west:
            add(.clockmaker, CGRect(x: 0, y: 337, width: 156, height: 189), 0x165052)
            add(.baker, CGRect(x: 1633, y: 332, width: 87, height: 193), 0x233968)
        }
    }

    func update(_ state: VillageState, moving: Bool) {
        let tick = state.elapsed, interval = NeighbourShift.midpoint
        if moving && previous == tick/interval { return }
        previous = moving ? tick/interval : nil
        for door in doors { door.show(state, moving: moving) }
    }

    @MainActor
    private final class Door {
        let aperture = CALayer(), boards = CALayer()
        let trade: LifeTrade, colour: Int
        init(_ trade: LifeTrade, _ frame: CGRect, _ colour: Int) {
            self.trade = trade
            self.colour = colour
            aperture.name = "Stillwick.Shutter." + trade.rawValue
            aperture.frame = frame
            aperture.masksToBounds = true
            boards.anchorPoint = .zero
            boards.bounds = aperture.bounds
            aperture.addSublayer(boards)
        }

        private func hours(_ state: VillageState) -> Range<Int> {
            let hours: Range<Int>
            switch trade {
            case .baker: hours = 6..<20
            case .tea: hours = 8..<21
            default: hours = 8..<(state.season == .winter ? 16 : 18)
            }
            guard state.lineage.holder(trade) != nil else { return 0..<0 }
            let closed = state.lineage.events.contains {
                $0.trade == trade && ($0.kind == .death || $0.kind == .retirement)
            }
            return closed ? 12..<hours.upperBound : hours
        }

        func show(_ state: VillageState, moving: Bool) {
            let hours = hours(state), hour = state.date.hour
            let elapsed = state.elapsed % NeighbourShift.duration
            let duration = 132
            let changing = !hours.isEmpty && elapsed < duration &&
                (hour == hours.lowerBound || hour == hours.upperBound)
            let open = hours.contains(hour)
            boards.removeAllAnimations()
            aperture.isHidden = open && !changing
            if aperture.isHidden {
                boards.contents = nil
                return
            }
            let size = boards.bounds.size
            if boards.contents == nil {
                boards.contents = ShutterInk.paint(width: size.width, height: size.height, tint: colour)
            }
            func lift(_ t: CGFloat) -> CGFloat {
                let ease = t*t*(3-2*t)
                return size.height * (open ? ease : 1-ease)
            }
            boards.position = CGPoint(x: 0, y: changing ? lift(CGFloat(elapsed)/CGFloat(duration)) : 0)
            guard moving, changing else { return }
            let slide = CAKeyframeAnimation(keyPath: "position.y")
            slide.values = (0...32).map { lift(CGFloat($0)/32) }
            slide.beginTime = boards.convertTime(CACurrentMediaTime(), from: nil)
            slide.duration = Double(duration) / Double(VillageClock.rate)
            slide.timeOffset = Double(elapsed) / Double(VillageClock.rate)
            slide.fillMode = .forwards
            slide.isRemovedOnCompletion = false
            slide.preferredFrameRateRange = .init(minimum: 12, maximum: 30, preferred: 24)
            boards.add(slide, forKey: "position.y")
        }
    }
}
