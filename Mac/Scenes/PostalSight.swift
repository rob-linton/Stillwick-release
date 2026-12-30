import AppKit

/// Occasional details for already active hours. Watched dates, rather
/// than skipped generations, determine how often these pass the village.
enum PostalSight: Equatable {
    case garden, shoal, sail
    init?(_ state: VillageState, panel: StreetPanel) {
        let date = state.date
        guard date.hour == 11 || date.hour == 19 || date.hour == 21 else { return nil }
        let phase = date.day + Int(state.seed % 83)
        switch date.hour {
        case 11 where phase % 11 == 0: self = .garden
        case 19 where phase % 7 == 1: self = .sail
        case 21 where phase % 5 == 2: self = .shoal
        default: return nil
        }
        let streets = state.neighbourhood.district.visible
        guard !streets.isEmpty && streets[phase % streets.count].panel == panel,
              state.life.appointment?.milestone == nil,
              state.stories.current?.kind != .traveller else { return nil }
    }
}

extension PostalMotion {
    func wonder(_ sight: PostalSight, on panel: StreetPanel, day: Int, window: CGRect) {
        let size = StreetJourney.size(for:panel)
        let ground = window.height, width = window.width
        let unit: CGFloat = panel == .market ? 0.67 : 1.08
        let anchor = group(root)
        anchor.name = "Stillwick.Whim"
        anchor.setAffineTransform(CGAffineTransform(scaleX:unit,y:unit))
        move(anchor,"opacity",rate:4) { t in PostalPath.ease(t/4)*PostalPath.ease((30-t)/5) }
        switch sight {
        case .garden:
            let site: CGFloat = panel == .market ? 0.532 : panel == .west ? 0.714 : 0.363
            travel(anchor) { t in
                let base = panel == .market ? 0.842 : 0.776
                return CGPoint(x:window.minX+width*(site-0.037+t*0.0024), y:window.minY+ground*base+unit*9*sin(t*0.4))
            }
            stamp(anchor,StoryInk.mailGarden(),0,0)
            let glow = stamp(anchor,DayInk.glass.image(),-4,-37,size:CGSize(width:46,height:46))
            move(glow,"opacity") { 0.6+0.35*cos($0*1.38) }
            let stem = StoryInk.wisteria()
            for x: CGFloat in [-51,-32,34,49] {
                let vine = stamp(anchor,stem,x,-9,pivot:CGPoint(x:0.5,y:1))
                move(vine,"transform.rotation.z") { t in 0.1*sin(1.3*t+x)+0.06*cos(0.47*t) }
            }
        case .sail:
            let orientation: CGFloat = day.isMultiple(of:2) ? 1 : -1
            let rig = group(anchor)
            rig.setAffineTransform(CGAffineTransform(scaleX:orientation,y:1))
            travel(anchor) { t in
                CGPoint(x:window.minX+width*(0.5+(t-15)*orientation*0.012),
                        y:window.minY+ground*(0.795+0.065*sin(0.19*t)) + unit*5*cos(t*0.9))
            }
            stamp(rig,StoryInk.mailSail(),0,0)
            let propeller = stamp(rig,StoryInk.propeller(),-39,-16,size:CGSize(width:9,height:23))
            move(propeller,"transform.rotation.z",rate:6) { -6.8*$0 }
        case .shoal: shoal(anchor,panel:panel,day:day,size:size)
        }
    }
}
