import AppKit

/// No independent playback loop. An hour pins the cast and the road,
/// each change contributes a deadline to VillageStage's existing alarm.
@MainActor
final class FamilyStage {
    private let panel: StreetPanel
    private let images: CastArt
    private let actors: [StreetFigure]
    private let props = FamilyProps()
    private let venue = StoryVenue()
    private let assembly = AssemblyVenue()
    private let parcel = StoryParcel()
    private let post = PostFurniture()
    private var march: FamilyMarch?
    private var active = [Int: FamilyCue]()
    private var loose: LooseFamilyBooks?

    init(panel: StreetPanel, images: CastArt) {
        self.panel = panel
        self.images = images
        let size = StreetJourney.size(for: panel)
        actors = (0..<FamilyMarch.capacity).map { StreetFigure("Stillwick.Family.\($0)", size: size) }
    }

    var layers: [CALayer] { actors.map(\.stage) + props.layers + [venue.stage, post.stage, assembly.stage] }

    private func clear() {
        actors.forEach { $0.hide() }
        props.hide()
        venue.clear()
        assembly.clear()
        parcel.clear()
        post.clear()
        active.removeAll()
        march = nil
        loose = nil
    }

    func update(_ state: VillageState, occupied: Set<NeighbourSite>, moving: Bool) -> Int {
        let tick = state.elapsed
        guard let scene = state.familyScene.first(where: { $0.panel == panel && $0.start <= tick && tick < $0.end })
        else {
            if march != nil { clear() }
            return NeighbourShift.duration - tick % NeighbourShift.duration
        }
        if march?.scene.start != scene.start || march?.scene.occasion != scene.occasion || march?.scene.story != scene.story ||
            march?.scene.post != scene.post || march?.scene.place != scene.place ||
            march?.scene.ambition != scene.ambition || march?.scene.commitment != scene.commitment ||
            march?.scene.cooperation != scene.cooperation || march?.scene.gathering != scene.gathering ||
            march?.scene.assembly != scene.assembly || march?.scene.cartAtMeeting != scene.cartAtMeeting ||
            march?.tracks.map(\.person.id) != scene.people.map(\.id) {
            clear()
            march = FamilyMarch(scene, day: state.lineage.day, avoiding: occupied)
            if images.motion == nil && moving {
                loose = LooseFamilyBooks(images.bundle, pages: march!.tracks.map(\.page))
            }
        }
        let march = march!
        var delay = scene.end - tick
        var books: [Int: SpriteBook] = [:]
        for track in march.tracks {
            let id = track.index, actor = actors[id]
            let cue = march.cue(track, at: tick)
            delay = min(delay, cue.end - tick)
            guard cue.clip != "outside" else {
                actor.hide()
                active[id] = nil
                continue
            }
            guard let book = actor.last ?? images.motion?.costume(track.page) ?? loose?.books[track.page]
            else { continue }
            books[id] = book
            // Put the new carrier's palm in front on the handoff tick,
            // even when neither actor has crossed a gesture boundary.
            let exchange = scene.gathering != nil || scene.assembly?.occasion == .handover ||
                scene.assembly?.occasion == .petition
            let receives = exchange && id == 1 && tick >= scene.start + NeighbourShift.midpoint
            let nearer = scene.post == .together && track.stop.y > march.tracks[0].stop.y
            let plane = march.lane.z + (nearer || receives ? 0.001 : -0.001) * CGFloat(id)
            if actor.stage.zPosition != plane { actor.stage.zPosition = plane }
            if moving && active[id] == cue { continue }
            active[id] = moving ? cue : nil
            actor.show(book, named: track.page.name, clip: cue.clip,
                       timing: cue.start..<cue.end, at: tick, moving: moving,
                       images: images, lane: march.lane,
                       facing: march.lane.approach * (cue.returning ? -1 : 1),
                       ribbon: track.person.accent, frame: { cue.frame(track, at: $0) })
        }
        if let meeting = scene.assembly {
            assembly.show(march, meeting: meeting, at: tick, moving: moving)
            if meeting.occasion != .council {
                parcel.show(march, at: tick, moving: moving, actors: actors, books: books)
                let contact = scene.start + NeighbourShift.midpoint
                if tick < contact { delay = min(delay, contact - tick) }
            }
        } else if scene.place != nil || scene.gathering != nil {
            if scene.place?.action == .celebrate || scene.gathering != nil {
                parcel.show(march, at: tick, moving: moving, actors: actors, books: books)
                let contact = scene.start + NeighbourShift.midpoint
                if tick < contact { delay = min(delay, contact - tick) }
            }
        } else if let kind = scene.post == .visit ? StoryKind.share : scene.story {
            venue.show(march, at: tick, moving: moving)
            parcel.show(march, at: tick, moving: moving, actors: actors, books: books)
            if kind == .share || kind == .repay || kind == .flowers {
                let contact = scene.start + NeighbourShift.midpoint
                if tick < contact { delay = min(delay, contact - tick) }
            }
        } else if let action = scene.post {
            post.show(action, march, at: tick, moving: moving)
        } else {
            props.show(march, at: tick, moving: moving, books: books)
        }
        if !moving { loose = nil }
        return delay
    }
}

/// Original-sheet review bundles have no MotionPages. Keep even this
/// fallback asynchronous and bounded by the visible gathering.
@MainActor
private final class LooseFamilyBooks {
    private(set) var books = [FamilyPage: SpriteBook]()
    private var job: Task<Void, Never>?
    init(_ bundle: Bundle, pages: [FamilyPage]) {
        job = Task { [weak self] in
            for page in Set(pages) {
                guard !Task.isCancelled else { return }
                let result = await Task.detached(priority: .utility) {
                    let clips: Set<String>
                    switch page {
                    case .outfit: clips = ProductionShift.clips(page.name)
                    case let .road(role): clips = NeighbourPage.road(role).clips
                    }
                    return SpriteBook(page.name, in: bundle, requiring: clips)
                }.value
                self?.books[page] = result
            }
        }
    }
    deinit { job?.cancel() }
}
