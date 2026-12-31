import Foundation
import Metal

struct MetalAssessment: Sendable {
    let adjustments: [Double]
    let microseconds: Int
    let paths: Int
}

/// A single command compares the whole menu. Never queue a second caller
/// behind the synchronous worker or return a partial comparison.
final class MetalStrategy: @unchecked Sendable {
    static let pairs = 16_384
    private let lock = NSLock()
    private let pipeline: MTLComputePipelineState
    private let queue: MTLCommandQueue
    private let output: MTLBuffer

    init?() {
        guard let gpu = MTLCreateSystemDefaultDevice(), gpu.supportsFamily(.apple7),
              let library = try? gpu.makeLibrary(source: MetalStrategyKernel.source, options: nil),
              let function = library.makeFunction(name: "compareOffers"),
              let pipeline = try? gpu.makeComputePipelineState(function: function),
              Self.pairs.isMultiple(of: pipeline.threadExecutionWidth),
              let queue = gpu.makeCommandQueue(),
              let output = gpu.makeBuffer(length: MetalStrategyBatch.capacity * 8,
                                          options: .storageModeShared) else { return nil }
        self.pipeline = pipeline
        self.queue = queue
        self.output = output
    }

    func assess(_ plan: VillageForecast) -> MetalAssessment? {
        guard !Task.isCancelled, lock.try() else { return nil }
        defer { lock.unlock() }
        guard let batch = MetalStrategyBatch(plan), let command = queue.makeCommandBuffer(),
              let encoder = command.makeComputeCommandEncoder() else { return nil }
        let count = batch.rows.count * Self.pairs
        var context = batch.context
        memset(output.contents(), 0, output.length)
        command.label = "Stillwick • Compare four-season opportunities"
        encoder.setComputePipelineState(pipeline)
        batch.rows.withUnsafeBytes { encoder.setBytes($0.baseAddress!, length: $0.count, index: 0) }
        encoder.setBytes(&context, length: 8, index: 1)
        encoder.setBuffer(output, offset: 0, index: 2)
        encoder.dispatchThreads(MTLSize(width: count, height: 1, depth: 1),
            threadsPerThreadgroup: MTLSize(width: pipeline.threadExecutionWidth, height: 1, depth: 1))
        encoder.endEncoding()
        guard !Task.isCancelled else { return nil }
        command.commit()
        command.waitUntilCompleted()
        let start = command.gpuStartTime, end = command.gpuEndTime
        let micros = ((end - start) * 1_000_000).rounded()
        guard command.status == .completed, !Task.isCancelled, start > 0, end > start,
              (1...1_000_000).contains(micros) else { return nil }
        let totals = output.contents().assumingMemoryBound(to: Int32.self)
        var values = [Double]()
        for (i, row) in batch.rows.enumerated() {
            let completed = Int(totals[2 * i]), exposed = Int(totals[2 * i + 1])
            guard abs(completed) <= Self.pairs, abs(exposed) <= Self.pairs else { return nil }
            values.append(row.value(completions: completed, exposures: exposed))
        }
        return MetalAssessment(adjustments: batch.adjustments(values), microseconds: Int(micros), paths: count * 2)
    }
}
