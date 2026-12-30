import AppKit

extension PostalMotion {
    func crossing(_ path: PostalPath) {
        let heading = path.heading, unit = path.unit
        let shade = stamp(root,DayInk.bloom(0x1a2632).image(),0,0,size:CGSize(width:240*unit,height:42*unit))
        shade.name = "Stillwick.PostShadow"
        shade.opacity = 0.28
        travel(shade) { t in
            let anchor = path.anchor(t)
            return CGPoint(x:anchor.x-37*unit, y:anchor.y-150*unit)
        }
        let glow = DayInk.bloom(0xffbc36).image()
        let gantry = path.fromHere || path.toHere ? StoryInk.gantry() : nil
        let crank = StoryInk.crank()
        func dock(_ at: CGPoint, start: CGFloat, end: CGFloat, side: CGFloat, boarding: Bool) {
            let frame = group(root,at.x,at.y)
            frame.setAffineTransform(CGAffineTransform(scaleX:unit*side,y:unit))
            stamp(frame,gantry,0,57)
            move(frame,"opacity",rate:6) { t in
                PostalPath.ease((t-start)/1.4) * PostalPath.ease((end-t)/1.4)
            }
            let winch = stamp(frame,crank,-48,32)
            winch.name = "Stillwick.DockWinch"
            move(winch,"transform.rotation.z") { t in
                let phase = boarding ? PostalPath.ease((t-9.75)/2.15) : -PostalPath.ease((t-23.1)/1.9)
                return 9*phase
            }
            let status = stamp(frame,glow,45,56,size:CGSize(width:38,height:38))
            move(status,"opacity") { t in
                let contact: CGFloat = boarding ? 9.5 : 25
                return 0.1+0.88 * PostalPath.ease(1-abs(t-contact)/1.1)
            }
        }
        if path.fromHere { dock(path.send,start:2,end:16,side:heading,boarding:true) }
        if path.toHere { dock(path.receive,start:18,end:29.5,side:-heading,boarding:false) }

        // The fixed mast and its painted shelf hold the load when the hook
        // is elsewhere. A single bag follows that hook between the berths.
        let sling = group(root)
        let box = stamp(sling,StoryInk.postalLoad(path.cargo),0,0,pivot:CGPoint(x:0.5,y:40.0/46))
        box.name = "Stillwick.AirParcel"
        let rig = group(root)
        rig.name = "Stillwick.PostKeel"
        rig.setAffineTransform(CGAffineTransform(scaleX:unit,y:unit))
        // Keep draw scale and cable rotation on separate layers.
        sling.setAffineTransform(CGAffineTransform(scaleX:unit,y:unit))
        travel(sling,path.load)
        move(box,"transform.rotation.z") { path.swing($0)*1.6 }
        move(sling,"opacity",rate:12,path.visibleLoad)
        travel(rig,path.anchor)
        let reel = group(rig)
        move(reel,"transform.rotation.z",path.swing)
        let wire = group(reel)
        wire.bounds = CGRect(x:0,y:0,width:2.2,height:1)
        wire.backgroundColor = DayPalette.color(0x442131)
        wire.anchorPoint = CGPoint(x:0.5,y:1)
        move(wire,"transform.scale.y",path.cable)
        let hook = stamp(reel,StoryInk.crank(),0,0)
        hook.setAffineTransform(CGAffineTransform(scaleX:0.32,y:0.32))
        move(hook,"position.y") { -path.cable($0) }
        let facing = group(rig)
        facing.setAffineTransform(CGAffineTransform(scaleX:heading,y:1))
        let engine = group(facing)
        move(engine,"transform.rotation.z") { t in
            let cruise = PostalPath.ease((t-12)/2) * PostalPath.ease((23-t)/2)
            return 0.015*sin(1.5*t) - 0.07*PostalPath.ease((7.5-t)/3) +
                0.097*sin(0.57*(t-12))*cruise + 0.08*PostalPath.ease((t-26.4)/2)
        }
        drive(engine,cargo:path.cargo,glow:glow,gear:crank)
    }
}
