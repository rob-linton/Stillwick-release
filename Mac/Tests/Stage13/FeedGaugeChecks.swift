import AppKit

extension FeedChecks {
    static func checkGauge() {
        for (index, work) in [0, 8, 16, 32, 64, 128, 256, 512, 1024].enumerated() {
            precondition(abs(FeedGauge.fraction(work) - CGFloat(index) / 8) < 0.0001)
        }
        precondition(FeedGauge.fraction(1) > 0 && FeedGauge.fraction(1_000_000) == 1)
        func sample(_ batch: Int, _ revision: Int = 0, _ time: Int = 67) -> AIGPUReading {
            AIGPUReading(microseconds: time, goalPercent: 42, batch: batch, revision: revision)
        }
        precondition(FeedGauge.gpuText(nil) == "GPU idle")
        precondition(FeedGauge.gpuText(sample(1)) == "GPU 0.067 ms")
        precondition(FeedGauge.gpuText(sample(1, 0, 1_310)) == "GPU 1.31 ms")
        var reading = AIReading(enabled: true, microseconds: 5_500_000, futures: 8120, gpu: sample(1))
        let last = FeedGauge.cpuText(reading)
        precondition(last.contains("8120 futures") && last.contains("5.50 s"))
        reading.searching = true
        precondition(FeedGauge.cpuText(reading).contains("searching"))
        reading.liveFutures = 1
        precondition(FeedGauge.cpuText(reading).contains("1 future so far"))
        reading.liveFutures = 2000
        precondition(FeedGauge.cpuText(reading).contains("2000 futures so far"))
        reading.searching = false
        reading.liveFutures = 0
        precondition(FeedGauge.cpuText(reading) == last)

        // Layout fixtures only. Gallery readings come from a recorded model run.
        func language(_ phase: String, _ rate: Int = 0) -> LanguageReading {
            LanguageReading(model: "Qwen3 8B", phase: phase, input: 0, output: 0,
                            tenthsPerSecond: rate, milliseconds: 0, memoryMB: 0)
        }
        precondition(FeedGauge.languageText(language("thinking", 135)).contains("live 13.5 tok/s"))
        precondition(FeedGauge.languageText(language("ready", 135)).contains("last 13.5 tok/s"))
        var combined = reading
        combined.language = language("ready", 135)
        precondition(FeedGauge.cpuText(combined) == "Plan  8120 futures  ·  5.50 s")
        for phase in ["loading", "thinking", "unavailable", "paused"] {
            let label = FeedGauge.languageText(language(phase))
            precondition(label.contains(phase) && !label.contains("tok/s"))
        }

        var trace = FeedGPUTrace()
        trace.receive(reading.gpu)
        trace.receive(reading.gpu)
        precondition(trace.times == [67])
        trace.receive(sample(2))
        precondition(trace.times == [67, 67]) // Two equally fast batches.
        for batch in 3...30 { trace.receive(sample(batch, 0, 100 + batch)) }
        precondition(trace.times == Array(119...130))
        trace.receive(sample(1, 1))
        precondition(trace.times == Array(120...130) + [67])
        trace.receive(sample(30, 0)) // Rewind.
        precondition(trace.times == [67])
        trace.receive(nil)
        precondition(trace.times.isEmpty)

        // A CPU update while the GPU reading is unchanged must repaint
        // just the meter, leaving both pre-rendered journal rows intact.
        let parent = CALayer()
        parent.bounds = CGRect(x: 0, y: 0, width: 1024, height: 768)
        let feed = FeedLayer()
        let cards = [FeedChange(0, .choice, "Decision"), FeedChange(1, .effect, "Result")]
        for attached in [true, false] {
            feed.update(cards, at: 1, reading: reading, besideScroll: attached, on: parent)
            let tab = parent.sublayers!.first!
            let stack = parent.sublayers!.last!
            let row = stack.sublayers!.first!
            let original = tab.contents as AnyObject?
            precondition(stack.sublayers?.count == 2 && stack.frame.maxY < tab.frame.minY)
            var search = reading
            search.searching = true
            search.liveFutures = 1
            feed.update(cards, at: 1, reading: search, besideScroll: attached, on: parent)
            let updated = tab.contents as AnyObject?
            precondition(updated !== original && stack.sublayers?.first === row)
            feed.update(cards, at: 1, reading: search, besideScroll: attached, on: parent)
            precondition(updated === tab.contents as AnyObject?)
            let place = stack.frame
            search.language = language("thinking", 135)
            feed.update(cards, at: 1, reading: search, besideScroll: attached, on: parent)
            precondition(updated !== tab.contents as AnyObject?)
            precondition(stack.frame == place && stack.sublayers?.first === row)
            feed.remove()
        }
    }
}
