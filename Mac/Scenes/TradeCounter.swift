import QuartzCore

/// A single parcel crosses between two hands on the booked transfer
/// tick. A refused order, visit or empty counter never invents goods.
@MainActor
final class TradeCounter {
    let site: NeighbourSite
    let stage = CALayer()
    private let stock = CALayer(), parcel = CALayer()
    private var shelf: TradeInk?
    private var transfer: Int?

    init(site: NeighbourSite) {
        self.site = site
        stage.name = "Stillwick.Counter.\(site)"
        stage.bounds = CGRect(origin: .zero, size: StreetJourney.size(for: site.lane.panel))
        stage.zPosition = site.lane.z + 0.02
        stage.addSublayer(stock)
        stage.addSublayer(parcel)
        stock.isHidden = true
        parcel.isHidden = true
    }

    private func restock(_ goods: TradeInk?) {
        guard shelf != goods else { return }
        shelf = goods
        stock.contents = goods?.image()
        stock.isHidden = goods == nil
        let lane = site.lane, c = lane.counter
        stock.bounds = CGRect(x: 0, y: 0, width: c.height * 0.48, height: c.height * 0.32)
        stock.position = CGPoint(x: c.x - 0.32*c.height*lane.approach,
                                 y: stage.bounds.height - c.y + 0.15*c.height)
    }

    func update(_ keeper: NeighbourPlan.Booking?, state: VillageState, moving: Bool, ready: Bool) -> Int {
        let tick = state.elapsed
        let hour = NeighbourShift.duration
        func clear() {
            if !parcel.isHidden {
                transfer = nil
                parcel.isHidden = true
                parcel.contents = nil
                parcel.removeAllAnimations()
            }
        }
        let shop = state.neighbourhood
        guard let keeper, keeper.meeting == .gift || keeper.cue(at: tick).page == .shop(keeper.person) else {
            restock(nil)
            clear()
            return hour
        }
        switch keeper.person {
        case .baker: restock(.basket(shop.loaves, fish: 0, bakery: true))
        case .fruit: restock(.basket(shop.fruit, fish: shop.fish, bakery: false))
        default: restock(nil)
        }
        let midpoint = keeper.shift.start + NeighbourShift.midpoint
        let first = midpoint - 30, last = midpoint + 30
        guard ready, tick >= first, tick < last, keeper.shift.task != .wait,
              let call = shop.bookings.first(where: { $0.call.host == keeper.person })?.call,
              let goods = TradeInk(call), let visit = state.shift(call.traveller) else {
            clear()
            return tick < first ? first-tick : hour
        }
        let next = tick < midpoint ? midpoint : last
        if moving && transfer == midpoint { return next - tick }
        transfer = moving ? midpoint : nil
        let lane = site.lane, height = stage.bounds.height
        let span = lane.counter.height
        let caller = NeighbourPlan.Booking(person: call.traveller, shift: visit, site: site, meeting: keeper.meeting)
        func smooth(_ x: CGFloat) -> CGFloat {
            let u = min(1, max(0, x))
            return u*u*(3-2*u)
        }
        func point(_ t: CGFloat) -> CGPoint {
            // Same contact plateau as the drawings in Motion/neighbours.
            let e = smooth(t / 0.42) * smooth((1 - t) / 0.42)
            func palm(_ person: NeighbourPlan.Booking) -> Pavement {
                let foot = person.target, size = foot.height * person.scale / 200
                let facing = lane.approach * (person.keeper ? -1 : 1)
                return Pavement(foot.x + facing * size * (25 + 23*e),
                                foot.y - size * (94 + 10*e), foot.height)
            }
            let v = smooth((t - 0.42) / 0.16)
            let mark = palm(caller).between(palm(keeper), call.task == .deliver ? v : 1-v)
            return CGPoint(x: mark.x, y: height - mark.y + span*0.05)
        }
        parcel.isHidden = false
        parcel.contents = goods.image()
        parcel.bounds = CGRect(x: 0, y: 0, width: span*0.26, height: span*0.173)
        parcel.removeAllAnimations()
        let phase = CGFloat(tick - first) / CGFloat(last - first)
        parcel.position = point(phase)
        parcel.opacity = Float(min(1, min(phase, 1-phase)*6))
        if moving {
            let motion = CAKeyframeAnimation(keyPath: "position")
            motion.values = (0...24).map { NSValue(point: point(CGFloat($0)/24)) }
            let reveal = CAKeyframeAnimation(keyPath: "opacity")
            reveal.values = [0, 1, 1, 0]
            reveal.keyTimes = [0, 1.0/6.0, 5.0/6.0, 1].map { NSNumber(value: $0) }
            for animation in [motion, reveal] {
                animation.duration = Double(last-first) / Double(VillageClock.rate)
                animation.timeOffset = Double(tick-first) / Double(VillageClock.rate)
                animation.beginTime = parcel.convertTime(CACurrentMediaTime(), from: nil)
                animation.fillMode = .forwards
                animation.isRemovedOnCompletion = false
                parcel.add(animation, forKey: animation.keyPath)
            }
        }
        return next - tick
    }
}
