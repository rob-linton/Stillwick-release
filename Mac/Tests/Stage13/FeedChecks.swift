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
        guard let snapshot else { fatalError("Missing events in replay") }
        let (changes, _) = checkChanges()
        checkStrip(changes)
        checkLocalPlans()
        checkReflections()
        let society = checkSociety()
        let decisions = checkDecisions()
        let preview = CommandLine.arguments.count == 3
        let (planned, measured, frames) = checkPlanning(preview: preview)
        FeedTiming.checks()
        checkPerformance(changes.last!)
        checkSweep()
        try checkOwner()
        print("Live journal replay, hold, catch-up, persistent panel, AI timing and dismissal passed")
        if preview {
            try render(opening, snapshot, society: society, decisions: decisions, changes: planned,
                       measured: measured, frames: frames)
        }
    }

    static func checkPerformance(_ entry: FeedChange) {
        let feed = FeedLayer()
        let parent = CALayer()
        let waiting = AIReading(enabled: true, microseconds: nil)
        let timing = AIReading(enabled: true, microseconds: 25, busyMicroseconds: 42)
        checkGauge()
        for (w, h) in [(1728, 1117), (3440, 1440), (1024, 768), (1080, 1920), (640, 1280)] {
            let bounds = CGRect(x: 19, y: 30, width: w, height: h)
            parent.bounds = bounds
            let tab = FeedPerformance.frame(in: bounds)!
            let badge = FeedPerformance.frame(in: bounds, besideScroll: false)!
            let strip = FeedLayer.frame(in: bounds)!
            let detached = FeedLayer.frame(in: bounds, besideScroll: false)!
            precondition(bounds.contains(tab) && bounds.contains(strip) && strip.maxY <= tab.minY)
            precondition(strip.minX == tab.minX && strip.maxX == tab.maxX)
            if let lower = FeedLayer.lowerFrame(below: strip, in: bounds) {
                precondition(lower.minX == tab.minX && lower.maxX == tab.maxX && lower.maxY <= strip.minY)
            } else {
                precondition(h < 900)
            }
            precondition(bounds.contains(badge) && bounds.contains(detached) && detached.maxY <= badge.minY)
            precondition(badge.minX < bounds.midX && badge.maxY > tab.maxY)
            precondition(tab.midX == VillageScroll.frame(in: bounds).midX)
            feed.update([], at: entry.tick, reading: waiting, on: parent)
            precondition(feed.hasTiming && !feed.hasEntry && parent.sublayers?.first?.frame == tab)
            let idle = parent.sublayers!.first!.contents as AnyObject?
            feed.update([], at: entry.tick, reading: waiting, on: parent)
            precondition(parent.sublayers!.first!.contents as AnyObject? === idle)
            feed.update([entry], at: entry.tick, reading: timing, on: parent)
            let layer = parent.sublayers!.first!
            precondition(layer.contents as AnyObject? !== idle)
            precondition(feed.hasEntry && feed.hasTiming)
            precondition(parent.sublayers?.count == 2 && layer.frame == tab && layer.contents != nil)
            // Hiding just the welcome scroll leaves one freestanding meter.
            let event = parent.sublayers!.last!
            feed.update([entry], at: entry.tick, reading: timing, besideScroll: false, on: parent)
            precondition(parent.sublayers?.count == 2 && event.superlayer === parent && event.frame == detached)
            precondition(layer.frame == badge && layer.contents != nil)
            feed.update([entry], at: entry.tick, reading: timing, besideScroll: true, on: parent)
            precondition(layer.frame == tab && event.superlayer === parent && event.frame == strip)
            // Handoff removes the old meter immediately, keeping its banner.
            feed.removeMeter()
            precondition(feed.hasEntry && !feed.hasTiming && event.superlayer === parent)
            feed.update([entry], at: entry.tick, reading: nil, on: parent)
            precondition(event.frame == FeedLayer.frame(in: bounds, hasMeter: false) && event.opacity == 1)
            feed.update([entry], at: entry.tick, reading: timing, on: parent)
            let newMeter = parent.sublayers!.last!
            precondition(newMeter.frame == tab && feed.hasTiming && event.frame == strip)
            let image = newMeter.contents as AnyObject?
            feed.update([], at: entry.tick, reading: timing, on: parent)
            precondition(!feed.hasEntry && feed.hasTiming)
            precondition(parent.sublayers?.count == 1 && parent.sublayers?.first === newMeter)
            precondition(newMeter.contents as AnyObject? === image && newMeter.animationKeys()?.isEmpty != false)
            // A newly received batch moves the dial even when the last decision stays the same.
            var next = timing
            next.gpu = AIGPUReading(microseconds: 67, goalPercent: 42, batch: 1, revision: 0)
            feed.update([], at: entry.tick, reading: next, on: parent)
            precondition(parent.sublayers?.first === newMeter && newMeter.contents as AnyObject? !== image)
            feed.update([], at: entry.tick, reading: AIReading(enabled: false, microseconds: nil), on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.update([], at: entry.tick, reading: timing, on: parent)
            feed.update([], at: entry.tick, reading: nil, on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.update([], at: entry.tick, reading: timing, on: parent)
            feed.remove()
            precondition(!feed.hasTiming && !feed.hasEntry)
            precondition(parent.sublayers?.isEmpty != false)
        }
        let small = CGRect(x: 0, y: 0, width: 800, height: 500)
        parent.bounds = small
        feed.update([entry], at: entry.tick, reading: timing, on: parent)
        precondition(!feed.hasTiming)
        if let rect = FeedLayer.frame(in: small, hasMeter: false) {
            precondition(feed.hasEntry && parent.sublayers?.first?.frame == rect && small.contains(rect))
        } else {
            precondition(!feed.hasEntry)
        }
        feed.remove()
        precondition(FeedPerformance.frame(in: CGRect(x: 0, y: 0, width: 320, height: 480)) == nil)
    }

    static func checkStrip(_ history: [FeedChange]) {
        let primary = SaverOverlays().onStreet(first: true)
        let secondary = SaverOverlays().onStreet(first: false)
        precondition(primary.welcome && primary.meter && primary.journal)
        precondition(!secondary.welcome && !secondary.meter && !secondary.journal)
        let feed = FeedLayer()
        let parent = CALayer()
        let entries = Array(history.suffix(3))
        let first = entries[0], entry = entries[1], next = entries[2]
        let later = max(next.tick, entry.tick + 13 * 60 * VillageClock.rate)
        for (w, h) in [(1728, 1117), (3440, 1440), (1024, 768), (1080, 1920), (640, 1280)] {
            let bounds = CGRect(x: 19, y: 30, width: w, height: h)
            parent.bounds = bounds
            let rect = FeedLayer.frame(in: bounds, hasMeter: false)!
            let lower = FeedLayer.lowerFrame(below: rect, in: bounds)!
            let scroll = VillageScroll.frame(in: bounds)
            let parchmentEdge = scroll.minY + scroll.height * 0.135
            precondition(bounds.contains(rect) && rect.maxY <= parchmentEdge && rect.midX < bounds.midX)
            precondition(bounds.contains(lower) && lower.maxY <= rect.minY && lower.size == rect.size)
            precondition(lower.minX == rect.minX && lower.maxX == rect.maxX)
            feed.update([], at: first.tick, on: parent)
            feed.update([first], at: first.tick - 1, on: parent)
            precondition(parent.sublayers?.isEmpty != false)
            feed.update([first, entry], at: entry.tick, on: parent)
            let ink = parent.sublayers!.first!
            precondition(ink.name == "Stillwick.LiveJournal" && ink.masksToBounds && ink.opacity == 1)
            precondition(ink.frame == rect.union(lower) && ink.sublayers?.count == 2)
            let top = ink.sublayers!.first!, bottom = ink.sublayers!.last!
            precondition(top.name == "Stillwick.JournalEntry" && bottom.name == top.name)
            precondition(ink.convert(top.frame, to: parent) == rect && ink.convert(bottom.frame, to: parent) == lower)
            let original = top.contents! as AnyObject
            // Quiet periods keep the latest two cards, even over a full day.
            for tick in [entry.tick + VillageClock.rate / 2, later] {
                feed.update([first, entry], at: tick, on: parent)
                precondition(feed.hasEntry && parent.sublayers?.count == 1 && parent.sublayers?.first === ink)
                precondition(ink.sublayers?.first === top && ink.sublayers?.last === bottom)
                precondition(top.contents as AnyObject? === original && ink.opacity == 1 && !ink.isHidden)
            }
            // A new arrival moves the existing top drawing down and drops
            // the oldest. A longer history must never add a third card.
            feed.update(history, at: later, on: parent)
            precondition(parent.sublayers?.count == 1 && parent.sublayers?.first === ink)
            precondition(ink.sublayers?.count == 2 && ink.sublayers?[1] === top)
            let latest = ink.sublayers!.first!
            precondition(latest.contents != nil && latest.contents as AnyObject? !== original)
            precondition(ink.convert(latest.frame, to: parent) == rect && ink.convert(top.frame, to: parent) == lower)
            precondition(top.contents as AnyObject? === original && ink.opacity == 1 && !ink.isHidden)
            feed.remove()
            precondition(!feed.hasEntry && ink.superlayer == nil)
            // A reopened saver picks up the current pair even when old.
            feed.update(history, at: later + 60 * VillageClock.rate, on: parent)
            precondition(feed.hasEntry && parent.sublayers?.first?.sublayers?.count == 2)
            feed.update([], at: later + 60 * VillageClock.rate, on: parent)
            precondition(!feed.hasEntry && parent.sublayers?.isEmpty != false)
        }
        for text in [entry.text, String(repeating: "W", count: 96)] {
            let lines = FeedDrawing.lines(text)
            precondition((1...3).contains(lines.count))
            precondition(lines.allSatisfy { CTLineGetTypographicBounds($0, nil, nil, nil) <= Double(FeedDrawing.lineWidth) + 1 })
        }
    }
}
