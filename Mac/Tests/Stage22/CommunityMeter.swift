import AppKit

extension CommunityFixtures {
    static func sample(_ count: Int?) -> AIPerformance {
        let llm = LanguageReading(model: "Qwen3 14B", phase: "thinking", input: 1104, output: 28,
                                  tenthsPerSecond: 125, milliseconds: 3450, memoryMB: 9600, activeMB: 9120)
        let worker = CognitionTelemetry(subject: "Noel · Street orders", status: "Comparing rules", pending: 8,
                                        runs: 42, activePercent: 84, ageSeconds: 1, task: .community, comparisons: count)
        let gpu = AIGPUReading(microseconds: 82, goalPercent: 47, batch: 4, revision: 55)
        var stats = AIPerformance()
        stats.record(seconds: 4.89, futures: 8120)
        return stats.snapshot(busyMicroseconds: 8340000, gpu: gpu, language: llm, cognition: worker)
    }

    static func checkMeter(_ count: Int) {
        let reading = sample(count).reading, legacy = sample(nil).reading
        precondition(FeedGauge.policyText(legacy) == nil)
        precondition(FeedGauge.policyText(reading)?.contains(count.formatted()) == true)
        precondition(FeedModel(reading).speed == "12.5 tok/s")
        precondition(FeedGauge.gpuText(legacy.gpu) == FeedGauge.gpuText(reading.gpu))
        var trend = FeedGPUTrace()
        trend.receive(legacy.gpu)
        trend.receive(reading.gpu)
        precondition(trend.times == [82])
        let start = trend.position!
        trend.receive(.init(microseconds: 2100, goalPercent: 47, batch: 5, revision: 55))
        precondition(trend.position! > start && trend.position! <= start + 0.05)
        for (w, h) in [(1024, 768), (1728, 1117), (3440, 1440)] {
            for attached in [true, false] {
                let bounds = CGRect(x: 0, y: 0, width: w, height: h)
                let meter = FeedPerformance.frame(in: bounds, besideScroll: attached, activity: true)!
                let top = FeedLayer.frame(in: bounds, besideScroll: attached, activity: true)!
                let next = FeedLayer.lowerFrame(below: top, in: bounds)!
                precondition(top.width == meter.width && top.maxY < meter.minY && next.maxY < top.minY)
            }
        }
    }

    static func column(_ reading: AIReading, cards: [FeedChange]) -> CGImage {
        let parent = CALayer()
        parent.bounds = CGRect(x: 0, y: 0, width: 1728, height: 1117)
        let meter = FeedPerformance.frame(in: parent.bounds, besideScroll: false, activity: true)!
        let top = FeedLayer.frame(in: parent.bounds, besideScroll: false, activity: true)!
        let lower = FeedLayer.lowerFrame(below: top, in: parent.bounds)!
        let area = meter.union(lower)
        let feed = FeedLayer()
        feed.update(cards, at: cards.last!.tick, reading: reading, besideScroll: false, on: parent)
        precondition(feed.hasEntry && feed.hasTiming)
        let canvas = CGContext(data: nil, width: Int(2 * area.width), height: Int(2 * area.height),
                               bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                               bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        canvas.scaleBy(x: 2, y: 2)
        canvas.translateBy(x: -area.minX, y: -area.minY)
        parent.render(in: canvas)
        feed.remove()
        return canvas.makeImage()!
    }
}
