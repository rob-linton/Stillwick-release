/// Mono sounds travel over the market's stereo pair. Each notation is a
/// source range in the baked foley bank and an offset from the hour.
struct PostScore {
    enum Action: Int { case quiet, write, post, sort, read, shop, feed, sweep, garden, parcel, book }
    let token: UInt64
    let samples: UnsafePointer<Int16>

    func render(_ l: UnsafeMutablePointer<Float>, _ r: UnsafeMutablePointer<Float>,
                step: Int, offset: Int, count: Int) {
        let rate = 48000
        let pan = Float(Int((token>>4)&3)-1) * 0.39
        func add(_ source: Int, _ span: Int, _ ms: Int, _ level: Float = 1, air: Bool = false) {
            let first = ms * 48 - offset
            let low = max(first,0), high = min(first+span*rate,count)
            guard high > low else { return }
            let f = Float(Int((token>>8)&3)-1) * 0.49
            let to = Float(Int((token>>10)&3)-1) * 0.49
            let ratio = level/32768
            for i in low..<high {
                let sample = Float(samples[source*rate+i-first])*ratio
                var position = pan
                if air {
                    let t = min(1,max(0,Float(i-first-12*rate)/Float(10*rate)))
                    position = f+(to-f)*t
                }
                let j = i*step
                l[j] = min(1,max(-1,l[j]+sample*(1-position)))
                r[j] = min(1,max(-1,r[j]+sample*(1+position)))
            }
        }
        if token & 64 != 0 { add(0,30,0,token & 128 == 0 ? 0.86 : 1.08,air:true) }
        if let work = Craft(rawValue: Int((token >> 12) & 15)) {
            work.perform { source, tick, level in add(source, 1, tick * 1000 / 60, level) }
        }
        switch Action(rawValue: Int(token & 15)) {
        case .write: add(36,2,12600); add(30,1,15200); add(42,1,17000)
        case .post: add(31,1,15400)
        case .sort: add(32,1,15200)
        case .read: add(41,1,14200)
        case .parcel: add(32,1,15000,0.53)
        case .shop: add(33,2,11400)
        case .feed: add(35,1,13900); add(35,1,17650,0.78)
        case .sweep: for ms in [11800,13800,15800,17800] { add(38,1,ms,0.77) }
        case .garden: add(40,1,12790); add(40,1,16210,0.82)
        case .book: add(30,1,13880,0.45); add(30,1,16130,0.37)
        default: break
        }
    }
}
