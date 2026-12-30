import Foundation

extension SkyTests {
    static func geometry(_ route: [Visit], right: Bool, cargo: Bool, wide: Bool) {
        let test = MailFlight(letter:right ? 2 : 1,start:0,route:route,cargo:cargo,day:1)
        let paths = route.map { stop in
            let size = StreetJourney.size(for:stop.panel)
            var bounds = CGRect(origin:.zero,size:size)
            if wide {
                if stop == .market { bounds.size.height = size.width*1440/3440 }
                else { bounds.size.width = size.height*1728/1117; bounds.origin.x=(size.width-bounds.width)/2 }
            }
            return PostalPath(test,on:stop.panel,window:bounds)!
        }
        for path in paths {
            var last = path.anchor(0)
            for tick in 1...hour {
                let now = CGFloat(tick) / CGFloat(VillageClock.rate)
                let pos = path.anchor(now)
                let change = path.heading*(pos.x-last.x)
                precondition(change >= -0.0001 && change < 0.011*path.window.width, "\(change) at \(tick) \(path)")
                let clearance: CGFloat = cargo ? 206 : 155
                precondition(pos.y+clearance*path.unit < path.window.maxY, "\(pos) at \(tick) \(path)")
                precondition(abs(pos.y-last.y)<0.01*path.window.height)
                if tick >= 570 && tick <= 1500 {
                    let load = path.load(now)
                    let distance = hypot(pos.x-load.x,pos.y-load.y)
                    precondition(abs(distance - path.cable(now)*path.unit)<1e-5)
                }
                last = pos
            }
            let window = path.window
            if path.fromHere {
                precondition(abs(path.load(9.5).y-path.send.y-57*path.unit)<0.01)
                precondition(!window.contains(path.anchor(0)))
            }
            if path.toHere {
                precondition(abs(path.load(25).y-path.receive.y-57*path.unit)<0.01)
                precondition(!window.contains(path.anchor(30)))
            }
        }
        for (a,b) in zip(paths,paths.dropFirst()) {
            let sign = a.heading
            let out = sign>0 ? a.window.maxX : a.window.minX
            let entry = sign>0 ? b.window.minX : b.window.maxX
            var lo: CGFloat = 12, hi: CGFloat = 23
            for _ in 0..<32 {
                let test = (lo+hi)/2
                if sign*(a.anchor(test).x-out)<0 { lo = test } else { hi = test }
            }
            precondition(abs(b.anchor(hi).x-entry)<0.01)
            let y1 = (a.anchor(hi).y-a.window.minY)/a.window.height
            let y2 = (b.anchor(hi).y-b.window.minY)/b.window.height
            precondition(abs(y1-y2)<0.004)
        }
    }
}
