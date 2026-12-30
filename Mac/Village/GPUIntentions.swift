import Foundation
import Metal

struct GPUIntentEstimate: Sendable {
    let microseconds: Int
    let samples: Int
    let successes: Int
}

/// Snapshot only the information used by the resident's four-season
/// planning model. No names, appointments, ledger or writer reach Metal.
struct GPUIntentInput {
    let factors: SIMD4<Float>
    let flags: SIMD4<UInt32>

    init?(_ mind: ResidentMind, in town: VillageState) {
        let intent = mind.intention
        guard intent.progress < 100, let home = town.homes.account(for: mind.person) else { return nil }
        let belief = MindChoice.Estimate(intent.target.flatMap { mind.belief(about: $0) })
        let mean = intent.target == nil ? 0.85 : 0.25 + 0.70 * belief.trust
        let width = intent.target == nil ? 0 : min(0.35 * (1 - belief.confidence), mean - 0.25, 0.95 - mean)
        let cushion = max(0, home.coins + home.portions - home.members.count - home.suppers)
        let reserve = min(1, Double(cushion) / Double(max(1, 2 * home.members.count)))
        factors = SIMD4(Float(mean), Float(max(0, width)), Float(reserve), Float(mind.priority(intent.kind)))
        flags = SIMD4(UInt32((town.lineage.day / 90) % 4), UInt32(intent.progress / 25),
                      UInt32(mind.traits.caution), UInt32(truncatingIfNeeded: mind.person) << 1 | (intent.kind == .provide ? 1 : 0))
    }
}

/// Initialise once off main. The single shared output word is protected by
/// a nonblocking lock so an overlapping request cannot queue behind a batch.
final class GPUIntentions: @unchecked Sendable {
    static let paths = 4096
    private let lock = NSLock()
    private let pipeline: MTLComputePipelineState
    private let queue: MTLCommandQueue
    private let output: MTLBuffer

    init?() {
        guard let gpu = MTLCreateSystemDefaultDevice(), gpu.supportsFamily(.apple7),
              let library = try? gpu.makeLibrary(source: GPUIntentKernel.source, options: nil),
              let function = library.makeFunction(name: "intentions"),
              let pipeline = try? gpu.makeComputePipelineState(function: function),
              let queue = gpu.makeCommandQueue(),
              let output = gpu.makeBuffer(length: 4, options: .storageModeShared) else { return nil }
        self.pipeline = pipeline
        self.queue = queue
        self.output = output
    }

    static func seed(_ town: VillageState, batch: Int) -> UInt32 {
        let epoch = UInt32(truncatingIfNeeded: town.neighbourhood.revision)
        let village = UInt32(truncatingIfNeeded: town.seed ^ (town.seed >> 32))
        return (village ^ (epoch &* 0x9e3779b9)) &+ UInt32(batch * paths)
    }

    func estimate(_ town: VillageState, batch: Int) -> GPUIntentEstimate? {
        guard (0..<30).contains(batch), !Task.isCancelled, lock.try() else { return nil }
        defer { lock.unlock() }
        let rows = town.minds.residents.compactMap { GPUIntentInput($0, in: town) }
        guard (1...24).contains(rows.count), let command = queue.makeCommandBuffer(),
              let encoder = command.makeComputeCommandEncoder() else { return nil }
        let count = rows.count * Self.paths
        var seed = Self.seed(town, batch: batch)
        let result = output.contents().assumingMemoryBound(to: UInt32.self)
        result.pointee = 0
        command.label = "Stillwick • Four-season intention outlook"
        encoder.setComputePipelineState(pipeline)
        rows.withUnsafeBytes { encoder.setBytes($0.baseAddress!, length: $0.count, index: 0) }
        encoder.setBytes(&seed, length: 4, index: 1)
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
              (1...1_000_000).contains(micros), result.pointee <= count else { return nil }
        return GPUIntentEstimate(microseconds: Int(micros), samples: count, successes: Int(result.pointee))
    }
}
