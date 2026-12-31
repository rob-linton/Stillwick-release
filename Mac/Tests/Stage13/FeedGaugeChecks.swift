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
        precondition(FeedGauge.gpuText(nil) == "GPU batch  ·  —")
        precondition(FeedGauge.gpuText(sample(1)) == "GPU batch  ·  0.067 ms")
        precondition(FeedGauge.gpuText(sample(1, 0, 1_310)) == "GPU batch  ·  1.31 ms")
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

        checkModel(reading)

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
        precondition(trace.times.isEmpty && trace.position == nil)

        // A single large spike stays visible in the numbers and graph.
        // The needle follows sustained load and ignores repeated packets.
        trace.receive(sample(1, 0, 64))
        precondition(trace.position == 0.5)
        trace.receive(sample(2, 0, 2007))
        let afterSpike = trace.position!
        precondition(afterSpike > 0.5 && afterSpike <= 0.5625 && trace.times == [64, 2007])
        trace.receive(sample(2, 0, 2007))
        precondition(trace.position == afterSpike)
        for batch in 3...23 { trace.receive(sample(batch, 0, 1024)) }
        precondition(trace.position! > 0.99)
        trace.receive(sample(1, 0, 64))
        precondition(trace.position == 0.5 && trace.times == [64])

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
            search.language = LanguageReading(model: "Qwen3 8B", phase: "thinking", input: 150,
                                              output: 8, tenthsPerSecond: 135, memoryMB: 4650, activeMB: 4422)
            feed.update(cards, at: 1, reading: search, besideScroll: attached, on: parent)
            precondition(updated !== tab.contents as AnyObject?)
            let modelImage = tab.contents as AnyObject?
            search.language?.activeMB = 4423
            feed.update(cards, at: 1, reading: search, besideScroll: attached, on: parent)
            precondition(modelImage !== tab.contents as AnyObject?)
            precondition(stack.frame == place && stack.sublayers?.first === row)
            feed.remove()
        }
    }
}
