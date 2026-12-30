import Foundation
import Metal
import CoreML

/// Opt-in offline comparison. No saver, user village, animation or live worker.
@main enum RankBenchmark {
    static let clock = ProcessInfo.processInfo
    static let streets = District(StreetPanel.allCases)
    static let kernel = """
    #include <metal_stdlib>
    using namespace metal;
    kernel void tea(device const float *inputs [[buffer(0)]],
                    constant float *weights [[buffer(1)]],
                    device float *scores [[buffer(2)]],
                    uint i [[thread_position_in_grid]]) {
        float sum = 0;
        for (uint j = 0; j < 12; ++j) {
            constant float *row = weights + j * 16;
            float z = row[14];
            for (uint k = 0; k < 14; ++k) {
                float f = inputs[i * 14 + k];
                z += row[k] * ((isnan(f) ? 0.0f : clamp(f, 0.0f, 1.0f)) - 0.5f);
            }
            sum += row[15] * z * rsqrt(1.0f + z*z);
        }
        scores[i] = sum;
    }
    """

    static func flatten(_ f: TeaFeatures) -> [Float] {
        [f.affection, f.trust, f.familiarity, f.gratitude, f.hardship,
         f.mentorship, f.rivalry, f.attraction, f.metToday, f.recentTea,
         f.longAbsence, f.outgoing, f.generous, f.curious].map(Float.init)
    }

    /// Reuse buffers and the compiled pipeline. Charge feature packing, dispatch,
    /// completion and returning the scores to the caller to every timed batch.
    struct Device {
        let pipeline: MTLComputePipelineState
        let queue: MTLCommandQueue
        let input, weights, output: MTLBuffer

        init(_ device: MTLDevice, capacity: Int) throws {
            let rows = TeaWeights.rows
            precondition(rows.count == 12 && rows.allSatisfy { $0.count == 16 })
            let library = try device.makeLibrary(source: kernel, options: nil)
            pipeline = try device.makeComputePipelineState(function: library.makeFunction(name: "tea")!)
            queue = device.makeCommandQueue()!
            input = device.makeBuffer(length: capacity * 14 * 4, options: .storageModeShared)!
            weights = device.makeBuffer(bytes: rows.flatMap { $0.map(Float.init) }, length: 192 * 4,
                                        options: .storageModeShared)!
            output = device.makeBuffer(length: capacity * 4, options: .storageModeShared)!
        }

        func scores(_ batch: [TeaFeatures]) -> [Double] {
            let bytes = input.contents().assumingMemoryBound(to: Float.self)
            for (i, features) in batch.enumerated() {
                let row = flatten(features)
                row.withUnsafeBufferPointer { bytes.advanced(by: i * 14).update(from: $0.baseAddress!, count: 14) }
            }
            let command = queue.makeCommandBuffer()!
            let encoder = command.makeComputeCommandEncoder()!
            encoder.setComputePipelineState(pipeline)
            for (index, buffer) in [input, weights, output].enumerated() {
                encoder.setBuffer(buffer, offset: 0, index: index)
            }
            encoder.dispatchThreads(MTLSize(width: batch.count, height: 1, depth: 1),
                                    threadsPerThreadgroup: MTLSize(width: pipeline.threadExecutionWidth, height: 1, depth: 1))
            encoder.endEncoding()
            command.commit()
            command.waitUntilCompleted()
            precondition(command.status == .completed)
            let result = output.contents().assumingMemoryBound(to: Float.self)
            return UnsafeBufferPointer(start: result, count: batch.count).map(Double.init)
        }
    }

    static func timing(_ run: () -> [Double]) -> String {
        var samples = [Double]()
        var check = 0.0
        for i in 0..<34 {
            let start = clock.systemUptime
            let result = run()
            let us = 1_000_000 * (clock.systemUptime - start)
            check += result.reduce(0, +)
            if i >= 3 { samples.append(us) }
        }
        precondition(check.isFinite)
        samples.sort()
        return String(format: "%.3f / %.3f µs", samples[15], samples[29])
    }

    static func main() throws {
        print("Core ML", MLModel.availableComputeDevices)
        guard let gpu = MTLCreateSystemDefaultDevice() else { print("Metal unavailable"); return }
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        var corpus = [TeaFeatures]()
        var sample: VillageForecast?
        for _ in 0..<(128 * 48) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            guard let tea = TeaRequest(town), tea.options.count == 5, tea.visits.count == 5 else { continue }
            corpus += tea.options + tea.visits.map(\.input)
            let menu = VillageDecision.tea(tea)
            let (label, visit) = menu.decide(VillageDecision.teaRank)
            if sample == nil, let label, let visit {
                sample = VillageForecast(menu, in: town, streets: streets,
                    original: .init(label: label, visit: visit, futures: 0), limit: 25)
            }
        }
        guard let sample else { preconditionFailure("No eligible tea decision") }
        print("Serial round", sample.choices.count, "paths", timing { sample.round(0) { true }! })
        let start = clock.systemUptime
        let device = try Device(gpu, capacity: corpus.count)
        print(gpu.name, "pipeline setup ms", (clock.systemUptime - start) * 1000)
        for n in [5, 10, corpus.count] {
            let batch = Array(corpus.prefix(n))
            print(n, "options CPU", timing { batch.map(TeaRanker.score) }, "Metal", timing { device.scores(batch) })
        }
        let cpu = corpus.map(TeaRanker.score), metal = device.scores(corpus)
        let error = zip(cpu, metal).map { abs($0 - $1) }.max()!
        func winner(_ values: ArraySlice<Double>) -> Int? {
            let best = values.max()!
            return values.filter { $0 == best }.count == 1 ? values.firstIndex(of: best) : nil
        }
        var disagreements = 0
        for i in stride(from: 0, to: cpu.count, by: 5) {
            if winner(cpu[i..<(i+5)]) != winner(metal[i..<(i+5)]) { disagreements += 1 }
        }
        print("Maximum absolute error", error, "different winners including ties", disagreements, "of", cpu.count / 5)
        precondition(error < 1e-4)
    }
}
