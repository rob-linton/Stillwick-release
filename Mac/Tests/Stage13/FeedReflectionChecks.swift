import AppKit
import CoreText

extension FeedChecks {
    static func checkReflections() {
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        town.advance(NeighbourShift.midpoint + 10, streets: streets)
        var trace = FeedTrace()
        let before = trace.read(town)
        // Morning shopping may already have changed a civic priority.
        let earlier = JournalLiveLine.reflections(town)
        precondition(earlier.allSatisfy { $0.heading.hasPrefix("Civic views") })
        var history = JournalLiveHistory(town.bulletins, reflections: earlier)
        let existing = history.lines
        history.hold()
        let event = CognitionOpportunity.candidates(in: town).first { !$0.kind.isConversation && $0.kind != .civic }!
        let record = event.makeRecord(in: town, choice: 0, aim: .connect, model: "Qwen3 14B")!
        // A live subject or even a valid proposal is insufficient.
        precondition(trace.read(town) == before && JournalLiveLine.reflections(town) == earlier)
        precondition(town.applyReflection(record))
        let cards = trace.read(town)
        let text = record.text(in: town.lineage)!
        precondition(cards.last == FeedChange(record.tick, .reflection, text))
        precondition(cards == trace.read(town) && cards == FeedChange.recent(town))
        let copy = FeedDrawing.lines(text)
        precondition((1...3).contains(copy.count))
        precondition(copy.allSatisfy { CTLineGetTypographicBounds($0, nil, nil, nil) <= FeedDrawing.lineWidth + 1 })
        history.receive(reflections: JournalLiveLine.reflections(town))
        history.receive(town.bulletins)
        precondition(history.waiting && history.lines == existing)
        history.follow()
        precondition(history.lines.last?.text == text && history.lines.count == existing.count + 1)
        let simultaneous = Bulletin(tick: record.tick, day: town.lineage.day, street: nil,
                                    kind: .work, text: "Independent report")
        history.receive([simultaneous])
        precondition(history.lines.map(\.text) == earlier.map(\.text) + [simultaneous.text, text])
        precondition(Set(history.lines.map(\.id)).count == history.lines.count)
        let sample = CognitionTelemetry(subject: "Kiri · A recent meeting", status: "Waiting for next decision",
                                        pending: 6, runs: 1, activePercent: 12, ageSeconds: 8)
        let active = CognitionDisplay(sample, live: true)
        let idle = CognitionDisplay(sample, live: false)
        precondition(active.focus == sample.subject)
        precondition(idle.focus.hasPrefix("Last run 8s ago") && idle.focus.hasSuffix(sample.status))
        precondition(idle.count.contains("6 queued") && idle.count.contains("1 run today"))
        precondition(idle.activity.contains("12%"))
        let waiting = CognitionTelemetry(subject: "", status: "Loading model", pending: 0, runs: 0,
                                         activePercent: 0, ageSeconds: nil)
        precondition(CognitionDisplay(waiting, live: false).focus == waiting.status)
        checkActivity(sample, newest: cards.last!)
        print("Applied reflection, hold, shared timestamp, queue and two-row meter layout passed")
    }

    private static func checkActivity(_ sample: CognitionTelemetry, newest: FeedChange) {
        let cards = [FeedChange(0, .choice, "Decision"), newest]
        let live = LanguageReading(model: "Qwen3 14B", phase: "thinking", input: 65, output: 6,
                                   tenthsPerSecond: 98, milliseconds: 1620, memoryMB: 8182, activeMB: 8014)
        let reading = AIReading(enabled: true, microseconds: nil, language: live, cognition: sample)
        var idle = reading
        idle.language = LanguageReading(model: live.model, phase: "ready", input: 65, output: 12,
                                         tenthsPerSecond: 80, milliseconds: 2200, memoryMB: 8182, activeMB: 8014)
        for (width, height) in [(3440, 1440), (1728, 1117), (1470, 956), (1366, 850), (1024, 768)] {
            for attached in [true, false] {
                let feed = FeedLayer()
                let parent = CALayer()
                parent.bounds = CGRect(x: 0, y: 0, width: width, height: height)
                feed.update(cards, at: newest.tick, reading: reading, besideScroll: attached, on: parent)
                let tab = parent.sublayers!.first!, stack = parent.sublayers!.last!
                let mark = tab.contents as AnyObject?
                let row = stack.sublayers!.first!
                let rect = stack.frame
                precondition(stack.sublayers?.count == 2 && rect.maxY < tab.frame.minY)
                precondition(rect.minX == tab.frame.minX && rect.width == tab.frame.width)
                feed.update(cards, at: newest.tick, reading: idle, besideScroll: attached, on: parent)
                let refreshed = tab.contents as AnyObject?
                precondition(mark !== refreshed && stack.frame == rect && stack.sublayers?.first === row)
                feed.update(cards, at: newest.tick, reading: idle, besideScroll: attached, on: parent)
                precondition(refreshed === tab.contents as AnyObject?)
                feed.remove()
            }
        }
    }
}
