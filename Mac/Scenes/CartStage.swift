import AppKit

/// One existing host alarm covers a whole journey. Each street contributes
/// its next entrance, mask crossing or change in the carpenter's pose.
@MainActor
final class CartStage {
    let stage = CALayer()
    private let panel: StreetPanel
    private let mender: StreetFigure
    private let anvil = CALayer()
    private var deck: CartDeck?
    private var passage: Range<Int>?
    private var active: FamilyCue?
    private var blow: Int?
    var layers: [CALayer] { [stage, mender.stage, anvil] }

    init(panel: StreetPanel) {
        self.panel = panel
        let size = StreetJourney.size(for: panel)
        mender = StreetFigure("Stillwick.Mender", size: size)
        for root in [stage, anvil] {
            root.isHidden = true
            root.bounds = CGRect(origin: .zero, size: size)
        }
        stage.name = "Stillwick.Cart"
        anvil.name = "Stillwick.Pin"
        stage.zPosition = 1.87
        anvil.zPosition = 0.52
    }

    private func clear() {
        guard deck != nil else { return }
        deck?.rig.removeFromSuperlayer()
        deck = nil
        stage.isHidden = true
        stage.mask = nil
        passage = nil
        mender.hide()
        active = nil
    }

    func update(_ state: VillageState, moving: Bool, images: CastArt) -> Int {
        let duration = NeighbourShift.duration
        let end = duration - state.elapsed % duration
        let run = state.neighbourhood.cartRun
        heatPin(run, state: state, moving: moving, images: images)
        guard let run, let road = CartRoad(run, district: state.neighbourhood.district, panel: panel) else {
            clear()
            return end
        }
        let tick = state.elapsed - run.start
        guard road.range.contains(tick) else {
            clear()
            return tick < road.range.lowerBound ? road.range.lowerBound - tick : end
        }

        if deck?.road != road {
            clear()
            guard let book = images.motion?.cart(.wagon), let new = CartDeck(road, book: book)
            else { return end }
            deck = new
            stage.isHidden = false
            stage.addSublayer(new.rig)
        }
        let inbound = tick < road.middle
        let span = inbound ? road.range.lowerBound..<road.middle : road.middle..<road.range.upperBound
        var delay = span.upperBound - tick
        if !moving || passage != span {
            passage = moving ? span : nil
            placeMask(road, inbound: inbound, images: images, tick: tick, moving: moving)
            let track = CartTrack(road, range: span, tick: tick, layer: stage, moving: moving)
            deck?.show(track, tick: tick)
        }
        if run.action == .fit, let carpenter = state.onDuty(.carpenter) {
            let path = CartMender(road)
            let cue = path.cue(at: tick)
            delay = min(delay, cue.end - tick)
            if cue.clip == "outside" {
                mender.hide()
                active = nil
            } else if !moving || active != cue {
                guard let book = mender.last ?? images.motion?.cart(.mender),
                      let cells = book.clips[cue.clip]?.cells.count else { return delay }
                active = moving ? cue : nil
                mender.stage.zPosition = path.lane.z
                mender.show(book, named: CartPage.mender.name, clip: cue.clip,
                            timing: cue.start..<cue.end, at: tick, moving: moving, images: images,
                            lane: path.lane, facing: cue.returning ? 1 : -1, ribbon: carpenter.accent,
                            frame: { path.frame(cue, at: $0, cells: cells) })
            }
        }
        return delay
    }

    private func placeMask(_ road: CartRoad, inbound: Bool, images: CastArt, tick: Int, moving: Bool) {
        // The only obstacles covering the cart are near each exit. A
        // parked or broken cart has no street-sized mask at rest.
        let arrives = road.run.action == .haul || road.run.action == .breakdown
        let leaves = road.run.action == .haul || road.run.action == .resume
        guard road.leg != .counter || (inbound ? arrives : leaves) else { stage.mask = nil; return }
        let mask = CALayer()
        let image = images.mask(road.mask(inbound: inbound))
        if moving {
            mask.frame = stage.bounds
            mask.contents = image
        } else {
            let p = road.ground(at: tick)
            let box = CGRect(x: p.x - p.height, y: stage.bounds.height - p.y - p.height * 0.2,
                             width: p.height * 2, height: p.height * 1.5).integral.intersection(stage.bounds)
            guard !box.isEmpty, let c = CGContext(data: nil, width: Int(box.width), height: Int(box.height),
                bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { stage.mask = nil; return }
            c.draw(image, in: stage.bounds.offsetBy(dx: -box.minX, dy: -box.minY))
            mask.frame = box
            mask.contents = c.makeImage()
        }
        stage.mask = mask
    }

    /// Register the pin flash against the existing smith's 22nd exposure
    /// at 24 fps. Omit it when the smith is away or taking the tray.
    private func heatPin(_ run: CartRun?, state: VillageState, moving: Bool, images: CastArt) {
        guard panel == .market, run?.action == .forge, state.onDuty(.smith) != nil,
              Workshop.action(state).clip == "work" else {
            if !anvil.isHidden {
                anvil.sublayers?.first?.removeFromSuperlayer()
                anvil.isHidden = true
                blow = nil
            }
            return
        }
        let stroke = Workshop.action(state)
        let time = state.phase - stroke.start
        let origin = state.elapsed - time
        if moving && blow == origin { return }
        anvil.sublayers?.first?.removeFromSuperlayer()
        guard let book = images.motion?.cart(.wagon), let paint = CartInk("gleam", book: book) else { return }
        let flash = paint.place(in: anvil, x: 1443, y: 244)
        anvil.isHidden = false
        blow = moving ? origin : nil
        flash.opacity = Float(max(0, 1-Double(abs(time-55))/12.0))
        guard moving else { return }
        let pulse = CAKeyframeAnimation(keyPath: "opacity")
        pulse.duration = 1.5
        pulse.beginTime = flash.convertTime(CACurrentMediaTime(), from: nil)
        pulse.timeOffset = Double(time)/Double(VillageClock.rate)
        pulse.values = [0, 0, 1, 0, 0]
        pulse.keyTimes = [0, 0.59, 0.61111, 0.745, 1]
        flash.add(pulse, forKey: "heat")
    }
}
