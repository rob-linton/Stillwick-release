import AppKit
import CoreText

@main @MainActor
enum FeedChecks {
    static func main() throws {
        let streets = District(StreetPanel.allCases)
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        let opening = JournalBook(town, archive: nil)
        precondition(town.bulletins.isEmpty)
        var history = JournalLiveHistory([])
        var snapshot: JournalBook?
        var variety = 0
        for _ in 0..<(48 * 6) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            if town.bulletins.last?.tick == history.visible.last?.tick { continue }
            if history.visible.count == Bulletin.limit {
                history.hold()
                let previous = history.visible
                history.receive(town.bulletins)
                precondition(history.visible == previous && history.waiting)
                history.hold()
                history.follow()
                precondition(history.following && !history.waiting)
            } else {
                history.receive(town.bulletins)
            }
            precondition(history.visible == town.bulletins)
            let entries = history.visible
            if entries.count == Bulletin.limit, let entry = entries.last {
                let score = Set(entries.suffix(5).map(\.kind)).count +
                    ([.place, .memory].contains(entry.kind) ? 5 : 0)
                if score > variety {
                    let book = JournalBook(town, archive: nil)
                    if book.complete { snapshot = book; variety = score }
                }
            }
        }
        guard let snapshot, let entry = snapshot.state.bulletins.last else { fatalError("No events in replay") }
        checkStrip(entry)
        try checkOwner()
        print("Live journal replay, hold, catch-up, strip placement, timing and dismissal passed")
        if CommandLine.arguments.count == 3 {
            try render(opening, snapshot)
        }
    }

    static func checkStrip(_ entry: Bulletin) {
        let feed = FeedLayer()
        let parent = CALayer()
        for (w, h) in [(1728, 1117), (3440, 1440), (1024, 768), (800, 500), (1080, 1920)] {
            let bounds = CGRect(x: 19, y: 30, width: w, height: h)
            parent.bounds = bounds
            let rect = FeedLayer.frame(in: bounds)!
            precondition(bounds.contains(rect) && !VillageScroll.frame(in: bounds).intersects(rect))
            feed.update(nil, at: entry.tick, on: parent)
            feed.update(entry, at: entry.tick - 1, on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.update(entry, at: entry.tick, on: parent)
            let ink = parent.sublayers!.first!
            precondition(ink.frame == rect && ink.contents != nil && ink.opacity == 0)
            for i in 1..<(2 * FeedLayer.lifetime) {
                feed.update(entry, at: entry.tick + i * VillageClock.rate / 2, on: parent)
                precondition(parent.sublayers?.count == 1 && parent.sublayers?.first === ink)
            }
            feed.update(entry, at: entry.tick + FeedLayer.lifetime * VillageClock.rate, on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.remove()
            feed.update(entry, at: entry.tick + 30 * VillageClock.rate, on: parent)
            precondition(parent.sublayers?.isEmpty != false)
        }
        let full = FeedLayer.appearance(reduced: false)
        let still = FeedLayer.appearance(reduced: true)
        precondition(full.animations?.count == 2 && still.animations?.count == 1)
        let fade = still.animations?.first as? CAKeyframeAnimation
        precondition(fade?.keyPath == "opacity" && fade?.values as? [Int] == [0, 1, 1, 0])
        for text in [entry.text, String(repeating: "W", count: 96)] {
            let lines = FeedDrawing.lines(text)
            precondition((1...2).contains(lines.count))
            precondition(lines.allSatisfy { CTLineGetTypographicBounds($0, nil, nil, nil) <= 356 })
        }
    }
}
