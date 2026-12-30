import AppKit

/// One cutout per visible project. Moving parts and the wildlife share
/// the existing village hour boundary. Neither requests an alarm.
@MainActor
final class PlaceStage {
    private let panel: StreetPanel
    private let street = CALayer(), air = CALayer()
    private var installed = [PlaceKind: Fixture]()
    private var visitor: PlaceVisitor?
    private var wild: PostalMotion?
    private var light: PostalMotion?
    private var previous: Int?
    var layers: [CALayer] { [street,air] }

    private struct Fixture {
        let art: PlaceInk
        let stamp: CGImage?
        let motion: PostalMotion
        let hour: Int?
        let lit: Bool
    }

    init(panel: StreetPanel) {
        self.panel = panel
        street.name = "Stillwick.Places"
        air.name = "Stillwick.Glimmers"
        street.bounds = CGRect(origin:.zero,size:StreetJourney.size(for:panel))
        air.bounds = street.bounds
        street.zPosition = 0.18
        street.isHidden = true
        air.isHidden = true
    }

    func clear() {
        street.sublayers = nil
        air.sublayers = nil
        installed.removeAll()
        visitor = nil
        wild = nil
        light = nil
        previous = nil
        air.isHidden = true
        street.isHidden = true
    }

    func update(_ state: VillageState, moving: Bool) {
        update(state.places.sites,season:state.season,ticks:state.elapsed,seed:state.seed,moving:moving)
    }

    func update(_ sites: [PlaceRecord], season: VillageSeason, ticks: Int, seed: UInt64, moving: Bool) {
        let date = VillageDate(ticks:ticks)
        let local = ticks % NeighbourShift.duration
        let rolling = moving && previous.map {
            (0...2*VillageClock.rate).contains(ticks-$0) && local >= $0 % NeighbourShift.duration
        } == true
        previous = moving ? ticks : nil
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }

        let here = sites.filter { $0.street.panel == panel }
        guard !here.isEmpty else {
            if !installed.isEmpty { clear() }
            return
        }
        for kind in installed.keys where !here.contains(where: { $0.kind == kind }) {
            installed.removeValue(forKey:kind)?.motion.root.removeFromSuperlayer()
        }
        for site in here {
            let art = PlaceInk(site,season:season)
            let hour = site.kind == .clock && art.done ? date.hour : nil
            let old = installed[site.kind]
            if old?.art == art && old?.hour == hour && old?.lit == site.lit {
                if !rolling { old?.motion.join(tick:local,moving:moving) }
                continue
            }
            let rig = PostalMotion()
            let mark = PlaceSite.lane(site.kind,panel).counter
            let scale = mark.height/200
            rig.root.position = CGPoint(x:mark.x,y:street.bounds.height-mark.y)
            rig.root.setAffineTransform(CGAffineTransform(scaleX:scale,y:scale))
            rig.root.name = "Stillwick.Place." + art.kind.rawValue
            rig.root.zPosition = mark.y
            let image = old?.art == art ? old?.stamp : art.stamp()
            rig.stamp(rig.root,image,0,-9,pivot:.init(x:0.5,y:0))
            if let hour { rig.clockworks(hour:hour) }
            if art.kind == .festival && art.done { rig.festivalStrings(art:art,lit:site.lit) }
            old?.motion.root.removeFromSuperlayer()
            street.addSublayer(rig.root)
            installed[site.kind] = Fixture(art:art,stamp:image,motion:rig,hour:hour,lit:site.lit)
            rig.join(tick:local,moving:moving)
        }
        street.isHidden = installed.isEmpty
        // Only the small pool of lantern light goes over the night wash.
        // The whole gate stays below the actors just like the other props.
        let lit = date.hour >= 18 && installed[.festival]?.lit == true
        if lit && light == nil {
            let glow = PostalMotion()
            let mark = PlaceSite.lane(.festival,panel).counter
            glow.root.position = CGPoint(x:mark.x,y:street.bounds.height-mark.y)
            glow.root.setAffineTransform(.init(scaleX:mark.height/200,y:mark.height/200))
            glow.afterglow()
            air.addSublayer(glow.root)
            light = glow
            glow.join(tick:local,moving:moving)
        } else if !lit && light != nil {
            light?.root.removeFromSuperlayer()
            light = nil
        } else if !rolling { light?.join(tick:local,moving:moving) }
        let next = PlaceVisitor(here:here,panel:panel,date:date,season:season,seed:seed)
        air.isHidden = next == nil && light == nil
        air.zPosition = next == .fireflies || lit ? 20.25 : next?.inWater == true ? 0.17 : 0.19
        if next != visitor {
            wild?.root.removeFromSuperlayer()
            wild = nil
            visitor = next
            if let next {
                let rig = PostalMotion()
                next.paint(rig,on:panel)
                air.addSublayer(rig.root)
                wild = rig
            }
        } else if rolling { return }
        wild?.join(tick:local,moving:moving)
    }
}
