/// Translate the scheduled itinerary once per street hour into the fixed
/// fields read by the movie tap. Pan by physical side, even in reverse.
enum PostAmbience {
    static func cue(_ state: VillageState) -> UInt64 {
        let post = state.post
        let work = PostScore.Craft(state.places.call)
        guard work != .quiet || post.call != nil || post.flight != nil else { return 0 }
        let sound: PostScore.Action
        switch post.call?.action {
        case .write, .reply: sound = .write
        case .post: sound = .post
        case .sort: sound = .sort
        case .read: sound = .read
        case .shop: sound = .shop
        case .feed: sound = .feed
        case .sweep: sound = .sweep
        case .garden: sound = .garden
        case .visit: sound = .parcel
        case .book: sound = .book
        default: sound = .quiet
        }
        guard work != .quiet || sound != .quiet || post.flight != nil else { return 0 }
        func side(_ street: Visit?) -> UInt64 {
            switch street {
            case .west: return 0
            case .east: return 2
            default: return 1
            }
        }
        let anchor = (state.elapsed / NeighbourShift.duration * 30) % 45
        var bits = UInt64(sound.rawValue) | (side(state.life.appointment?.street) << 4) | (UInt64(anchor) << 16)
        bits |= UInt64(work.rawValue) << 12
        if let f = post.flight {
            bits |= f.cargo ? 192 : 64
            bits |= (side(f.route.first) << 8) | (side(f.route.last) << 10)
        }
        return bits
    }
}

extension PostScore.Craft {
    init(_ call: PlaceCall?) {
        guard let call else { self = .quiet; return }
        let planted = call.kind == .tree || call.kind == .garden
        let joinery = call.kind == .bench || call.kind == .pier
        switch call.action {
        case .prepare: self = planted ? .dig : .measure
        case .build: self = planted ? .plant : joinery ? .saw : call.kind == .clock ? .wind : .tack
        case .finish: self = planted ? .water : joinery ? .drive : call.kind == .clock ? .wind : .brush
        case .repair: self = joinery ? .sand : .brush
        case .tend: self = .water
        case .celebrate: self = .light
        case .visit: self = call.kind == .library ? .read : call.kind == .pier ? .feed : .quiet
        }
    }
}
