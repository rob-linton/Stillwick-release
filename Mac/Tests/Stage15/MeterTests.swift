import Foundation

/// Clock and transport tests use an injected estimator. GPUIntentTests
/// separately compares the actual Metal kernel against the CPU policy.
@main @MainActor enum MeterTests {
    static var now: Double { ProcessInfo.processInfo.systemUptime }
    static func step(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }
    static func drain(_ meter: IntentionMeter) {
        let end = now + 3
        while meter.working && now < end { step(0.005) }
        precondition(!meter.working)
    }
    static func main() throws {
        packetChecks()
        try languageChecks()
        longSession()
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        let meter = IntentionMeter {
            return { _, index in
                GPUIntentEstimate(microseconds: 32 + index, samples: 100, successes: index == 0 ? 25 : 75)
            }
        }
        var allowed = false
        let worker = TeaWorker(planning: true, meter: meter, permitted: { allowed })
        precondition(worker.saverReading(town).gpu == nil && !meter.working)
        allowed = true
        precondition(worker.performance.reading.gpu == nil && !meter.working)
        precondition(worker.saverReading(town).gpu == nil && meter.working)
        drain(meter)
        let first = worker.saverReading(town)
        precondition(first.gpu == AIGPUReading(microseconds: 32, goalPercent: 25, batch: 1, revision: 0))
        precondition(!meter.working && first.microseconds == nil && !first.searching)
        step(0.42)
        precondition(worker.saverReading(town).gpu == first.gpu && meter.working)
        drain(meter)
        let second = worker.saverReading(town)
        precondition(second.gpu == AIGPUReading(microseconds: 33, goalPercent: 50, batch: 2, revision: 0))
        town.advance(NeighbourShift.midpoint, streets: streets)
        step(0.42)
        _ = worker.saverReading(town)
        drain(meter)
        precondition(worker.saverReading(town).gpu == AIGPUReading(microseconds: 32, goalPercent: 25,
                                                                  batch: 1, revision: 1))
        allowed = false
        precondition(worker.saverReading(town).gpu == nil && worker.performance.count == 0)
        let slow = IntentionMeter {
            { _, _ in
                Thread.sleep(forTimeInterval: 0.05)
                return GPUIntentEstimate(microseconds: 123, samples: 100, successes: 50)
            }
        }
        _ = slow.sample(town)
        slow.stop()
        drain(slow)
        precondition(slow.sample(town) == nil)
        let veto = IntentionMeter { nil }
        _ = veto.sample(town)
        drain(veto)
        step(0.42)
        precondition(veto.sample(town) == nil && !veto.working)
        let budget = IntentionMeter {
            { _, _ in GPUIntentEstimate(microseconds: 500_000, samples: 100, successes: 12) }
        }
        _ = budget.sample(town)
        drain(budget)
        step(0.42)
        precondition(budget.sample(town)?.goalPercent == 12 && !budget.working)
        step(0.9)
        precondition(budget.sample(town) == nil && !budget.working)
        print("Live meter packet, aggregate, revision, throttle, stop, unavailable device and power veto passed")
    }

    /// Simulate fifty minutes of renewals without waiting or using Metal.
    /// Repeated actor crossings used to add two stack frames per batch.
    static func longSession() {
        final class Probe: @unchecked Sendable {
            private let lock = NSLock()
            private var preparations = 0
            private var calls = 0
            private var baseline = 0

            func prepare() -> IntentionMeter.Estimate {
                lock.withLock { preparations += 1 }
                return { _, _ in
                    self.lock.withLock {
                        self.calls += 1
                        if self.calls == 1 { self.baseline = Thread.callStackReturnAddresses.count }
                        if self.calls.isMultiple(of: 100) {
                            precondition(Thread.callStackReturnAddresses.count <= self.baseline + 16,
                                         "Stack grew across meter renewals")
                        }
                    }
                    return GPUIntentEstimate(microseconds: 10, samples: 10, successes: 4)
                }
            }

            func verify() {
                lock.withLock {
                    precondition(preparations == 1 && calls == 6000)
                    print("Meter reused one estimator for", calls, "batches with bounded stack depth")
                }
            }
        }
        let probe = Probe()
        var time = 0.0
        let meter = IntentionMeter(clock: { time }, prepare: { probe.prepare() })
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        for _ in 0..<200 {
            for _ in 0..<30 {
                _ = meter.sample(town)
                let deadline = Date(timeIntervalSinceNow: 3)
                while meter.working && Date() < deadline {
                    _ = RunLoop.main.run(mode: .default, before: deadline)
                }
                precondition(!meter.working)
                time += 0.5
            }
            precondition(meter.sample(town)?.batch == 30)
            town.advance(NeighbourShift.midpoint, streets: streets)
        }
        probe.verify()
        meter.stop()
    }

    static func packetChecks() {
        let prefix = UUID().uuidString + ".\(UInt64.max)."
        let gpu = AIGPUReading(microseconds: 1_000_000, goalPercent: 100, batch: 30,
                               revision: 1_000_000_000_000 / NeighbourShift.midpoint)
        let max = AIReading(enabled: true, microseconds: 9_000_000, busyMicroseconds: 60_000_000,
                            futures: 8192, gpu: gpu,
                            language: LanguageReading(model: "Qwen3 14B", phase: "ready", input: 2048,
                                                      output: 96, tenthsPerSecond: 9999, milliseconds: 60000,
                                                      memoryMB: 99999, activeMB: 99999),
                            searching: true, liveFutures: 8192)
        precondition((prefix + max.performanceToken!).utf8.count == SceneSignal.byteCount.upperBound)
        var previous = max
        previous.language?.activeMB = nil
        precondition((prefix + previous.performanceToken!).utf8.count == 143)
        for reading in [max, previous, AIReading(enabled: true, microseconds: nil, gpu: gpu),
                        AIReading(enabled: true, microseconds: nil, searching: true),
                        AIReading(enabled: true, microseconds: nil, searching: true, liveFutures: 17)] {
            let text = prefix + reading.performanceToken!
            precondition(SceneSignal(.performance, object: text)?.reading == reading)
            precondition(SceneSignal(.ack, object: text) == nil)
        }
        for invalid in ["0.l0_1_24_4_121_382_4170", "1.l2_1_24_4_121_382_4170",
                        "1.l0_5_24_4_121_382_4170", "1.l0_1_2049_4_121_382_4170",
                        "1.l0_1_24_97_121_382_4170", "1.l0_1_24_4_-1_382_4170",
                        "1.l0_1_24_4_121_60001_4170", "1.l0_1_24_4_121_382_100000",
                        "1.l0_1_24_4_121_382_04170", "1.l0_1_24__121_382_4170",
                        "1.l0_1_24_4_121_382_4170_-1", "1.l0_1_24_4_121_382_4170_4171",
                        "1.l0_1_24_4_121_382_4170_01", "1.l0_1_24_4_121_382_4170_1_2",
                        "1.l0_1_24_4_121_382_4170_", "1.l0_1_24_4_121_382_4170_x",
                        "0.s0", "0.g1_1_1_0", "1.g1_1_1", "1.g0_0_1_0", "1.g1_101_1_0",
                        "1.g1_0_31_0", "1.g1_0_0_0", "1.g1_0_1_-1", "1.g1_0_1_000",
                        "1.g1_0_1_1.s0", "1.s1.s2", "1.s8193", "1.s-1", "1.s01", "1.f0.s0"] {
            precondition(SceneSignal(.performance, object: prefix + invalid) == nil)
        }
    }

    /// Previous worker JSON and scene tokens omit the active field.
    /// Exercise the child reply, saved sample and projection separately.
    static func languageChecks() throws {
        let decoder = JSONDecoder()
        let head = #"{"id":11,"phase":"thinking","input":384,"output":0,"tenthsPerSecond":0,"milliseconds":360,"memoryMB":4650"#
        func reply(_ suffix: String) throws -> LanguageReading {
            let data = Data((head + suffix + "}").utf8)
            return try decoder.decode(LanguagePipe.Reply.self, from: data).reading(model: "Qwen3 8B")
        }
        let legacy = try reply("")
        precondition(legacy.activeMB == nil && legacy.packet == "0_1_384_0_0_360_4650")
        for active in [nil, 0, 4341, 4650] as [Int?] {
            let sample = try reply(active.map { ",\"activeMB\":" + String($0) } ?? "")
            let token = legacy.packet! + (active.map { "_" + String($0) } ?? "")
            precondition(sample.activeMB == active && sample.packet == token)
            let data = try JSONEncoder().encode(sample)
            let restored = try decoder.decode(LanguageReading.self, from: data)
            precondition(restored == sample)
            let wire = UUID().uuidString + ".1.1.l" + token
            let value = SceneSignal(.performance, object: wire)?.reading
            precondition(value?.language == sample && value?.performanceToken == "1.l" + token)
        }
        for invalid in [-1, 4651, Int.max] {
            let rejected = try reply(",\"activeMB\":" + String(invalid))
            precondition(rejected.packet == nil)
        }
    }
}
