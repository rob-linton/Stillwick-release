import AppKit

extension PostalMotion {
    func drive(_ body: CALayer, cargo: Bool, glow: CGImage?, gear: CGImage?) {
        if cargo { stamp(body,StoryInk.ballast(),-2,121) }
        for far in [true,false] {
            if !far { stamp(body,StoryInk.postHull(cargo),0,54) }
            let rootX: CGFloat = far ? -2 : -14
            let rootY: CGFloat = far ? 49 : 29
            let wing = stamp(body,StoryInk.dragonfly(far),rootX,rootY,pivot:CGPoint(x:118.0/126,y:20.0/52))
            wing.name = far ? "Stillwick.FarWing" : "Stillwick.NearWing"
            move(wing,"transform.rotation.z",rate:24) { t in
                let period: CGFloat = cargo ? 4.2 : 5.9
                let beat = period*t+0.73*sin(t*1.25)
                let fan = far ? 0.18 : -0.06
                return -0.36-fan + (cargo ? 0.29 : 0.42) * sin(beat+fan)
            }
        }
        let hub = stamp(body,gear,-14,29)
        move(hub,"transform.rotation.z",rate:6) { t in
            let period: CGFloat = cargo ? 4.2 : 5.9
            return period*t+0.73*sin(t*1.25)
        }
        let mount = group(body,-99,41)
        mount.setAffineTransform(CGAffineTransform(scaleX:0.29,y:1))
        let propeller = stamp(mount,StoryInk.propeller(),0,0)
        propeller.name = "Stillwick.MailPropeller"
        move(propeller,"transform.rotation.z",rate:6) { 9*$0+1.4*sin($0) }
        let flag = stamp(body,StoryInk.windSock(),-67,77,pivot:CGPoint(x:1,y:0.58))
        move(flag,"transform.rotation.z",rate:18) { t in 0.13*sin(7.1*t)+0.08*cos(4*t) }
        let lamp = group(body,52,24)
        stamp(lamp,StoryInk.pendant(),0,-18)
        move(lamp,"transform.rotation.z") { t in 0.15*cos(t*2)-0.11*sin(1.2*t) }
        let light = stamp(lamp,glow,0,-22,size:CGSize(width:42,height:42))
        move(light,"opacity") { 0.53+0.19*sin($0*2)+0.1*sin($0*3.2) }
        let bow = stamp(body,DayInk.glass.image(),89,57,size:CGSize(width:24,height:24))
        move(bow,"opacity") { 0.36+0.29*cos(0.94*$0) }
        if !cargo { vapour(body) }
        else { vapour(body,origin:CGPoint(x:-60,y:70)) }
    }

    private func vapour(_ body: CALayer, origin: CGPoint = CGPoint(x:-38,y:85)) {
        let cloud = DayInk.bloom(0xffffee).image()
        // Separate breaths at the approach, the two releases of the
        // mooring line and the climb away. Each puff disperses once.
        for (i,when): (Int,CGFloat) in [6.4,11.6,12.0,12.45,22.4,26.6,27.1].enumerated() {
            let mist = stamp(body,cloud,origin.x,origin.y,size:CGSize(width:39,height:39))
            let reach = CGFloat(35+10*(i%3))
            let jet: (CGFloat) -> CGFloat = { min(1,max(0,($0-when)/1.8)) }
            travel(mist) { t in
                let u = jet(t)
                return CGPoint(x:origin.x-u*u*reach, y:origin.y+u*43)
            }
            move(mist,"opacity") { t in
                let u = jet(t)
                return 0.93*PostalPath.ease(u*6)*(1-u*u)
            }
            move(mist,"transform.scale",rate:6) { t in 0.12+1.15*jet(t) }
        }
    }
}
