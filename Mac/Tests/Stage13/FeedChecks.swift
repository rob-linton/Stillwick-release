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
        FeedTiming.checks()
        checkPerformance(entry)
        try checkOwner()
        print("Live journal replay, hold, catch-up, strip placement, AI timing and dismissal passed")
        if CommandLine.arguments.count == 3 {
            try render(opening, snapshot)
        }
    }

    static func checkPerformance(_ entry: Bulletin) {
        let feed = FeedLayer()
        let parent = CALayer()
        let waiting = AIReading(enabled: true, microseconds: nil)
        let timing = AIReading(enabled: true, microseconds: 25, busyMicroseconds: 42)
        for (index, work) in [0, 1, 10, 100, 1_000, 10_000, 100_000].enumerated() {
            precondition(abs(FeedGauge.fraction(work) - CGFloat(index) / 6) < 0.0001)
        }
        precondition(FeedGauge.fraction(200_000) == 1)
        for (w, h) in [(1728, 1117), (3440, 1440), (1024, 768), (1080, 1920), (640, 1280)] {
            let bounds = CGRect(x: 19, y: 30, width: w, height: h)
            parent.bounds = bounds
            let tab = FeedPerformance.frame(in: bounds)!
            let badge = FeedPerformance.frame(in: bounds, besideScroll: false)!
            let strip = FeedLayer.frame(in: bounds)!
            precondition(bounds.contains(tab) && !strip.intersects(tab))
            precondition(bounds.contains(badge) && !strip.intersects(badge))
            precondition(badge.minX < bounds.midX && badge.maxY > tab.maxY)
            precondition(tab.midX == VillageScroll.frame(in: bounds).midX)
            feed.update(nil, at: entry.tick, reading: waiting, on: parent)
            precondition(feed.hasTiming && !feed.hasEntry && parent.sublayers?.first?.frame == tab)
            let idle = parent.sublayers!.first!.contents as AnyObject?
            feed.update(nil, at: entry.tick, reading: waiting, on: parent)
            precondition(parent.sublayers!.first!.contents as AnyObject? === idle)
            feed.update(entry, at: entry.tick, reading: timing, on: parent)
            let layer = parent.sublayers!.first!
            precondition(layer.contents as AnyObject? !== idle)
            precondition(feed.hasEntry && feed.hasTiming)
            precondition(parent.sublayers?.count == 2 && layer.frame == tab && layer.contents != nil)
            // A neighbouring display takes the scroll without a new
            // measurement. Moving the badge must leave the entry in place.
            let event = parent.sublayers!.last!
            feed.update(entry, at: entry.tick, reading: timing, besideScroll: false, on: parent)
            precondition(parent.sublayers?.count == 2 && event.superlayer === parent && event.frame == strip)
            precondition(layer.frame == badge && layer.contents != nil)
            feed.update(entry, at: entry.tick, reading: timing, besideScroll: true, on: parent)
            precondition(layer.frame == tab && event.superlayer === parent)
            let image = layer.contents as AnyObject?
            feed.update(nil, at: entry.tick + FeedLayer.lifetime * VillageClock.rate, reading: timing, on: parent)
            precondition(!feed.hasEntry && feed.hasTiming)
            precondition(parent.sublayers?.count == 1 && parent.sublayers?.first === layer)
            precondition(layer.contents as AnyObject? === image && layer.animationKeys()?.isEmpty != false)
            // Expiring the 60 s window changes the dial even when the last decision stays the same.
            let next = AIReading(enabled: true, microseconds: 25)
            feed.update(nil, at: entry.tick, reading: next, on: parent)
            precondition(parent.sublayers?.first === layer && layer.contents as AnyObject? !== image)
            feed.update(nil, at: entry.tick, reading: AIReading(enabled: false, microseconds: nil), on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.update(nil, at: entry.tick, reading: timing, on: parent)
            feed.update(nil, at: entry.tick, reading: nil, on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.update(nil, at: entry.tick, reading: timing, on: parent)
            feed.remove()
            precondition(!feed.hasTiming && !feed.hasEntry)
            precondition(parent.sublayers?.isEmpty != false)
        }
        precondition(FeedPerformance.frame(in: CGRect(x: 0, y: 0, width: 320, height: 480)) == nil)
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
