import CoreMedia
import Foundation
import Synchronization

/// Install once, on the first audible event. Everything the tap reads is
/// immutable apart from the single packed assignment. No audio-thread I/O.
final class PostSamples: @unchecked Sendable {
    private let file: NSData
    let data: UnsafePointer<Int16>
    init?(_ folder: URL) {
        let size = 49 * NightLoops.rate * 2
        guard let bank = try? NSData(contentsOf: folder.appendingPathComponent("PostOffice.wav"),
                                     options: .uncached),
              bank.length == size + 44, !Task.isCancelled else { return nil }
        let ptr = bank.bytes
        func word(_ offset: Int) -> UInt32 { ptr.loadUnaligned(fromByteOffset: offset, as: UInt32.self) }
        guard word(0) == 0x46464952, word(4) == size+36, word(8) == 0x45564157,
              word(12) == 0x20746d66, word(16) == 16, word(20) == 65537, word(24) == 48000,
              word(28) == 96000, word(32) == 1048578, word(36) == 0x61746164, word(40) == size,
              Int(bitPattern: ptr).isMultiple(of: 2) else { return nil }
        file = bank
        data = ptr.advanced(by: 44).assumingMemoryBound(to: Int16.self)
    }
}

final class PostMixer: Sendable {
    private let bank = AtomicLazyReference<PostSamples>()
    private let cue = Atomic<UInt64>(0)
    @MainActor private var loading: Task<Void, Never>?
    var ready: Bool { bank.load() != nil }

    @MainActor func set(_ code: UInt64, folder: @autoclosure () -> URL?) {
        if code != cue.load(ordering: .relaxed) { cue.store(code, ordering: .relaxed) }
        guard code != 0, loading == nil, let folder = folder() else { return }
        loading = Task.detached(priority: .utility) { [weak self] in
            guard let file = PostSamples(folder), !Task.isCancelled else { return }
            _ = self?.bank.storeIfNil(file)
        }
    }

    func silence() { cue.store(0, ordering: .relaxed) }
    @MainActor func stop() { silence(); loading?.cancel() }

    func mix(_ buffers: UnsafeMutablePointer<AudioBufferList>, frames: Int, at time: CMTime) {
        let code = cue.load(ordering: .relaxed)
        guard code != 0, frames > 0, frames <= NightLoops.frames, time.isNumeric,
              let file = bank.load() else { return }
        let units = CMTimeConvertScale(time, timescale: 48000, method: .roundHalfAwayFromZero).value
        guard units >= 0 else { return }
        let list = UnsafeMutableAudioBufferListPointer(buffers)
        guard list.count == 1 || list.count == 2 else { return }
        let step = 2 / list.count
        for buf in list {
            guard Int(buf.mNumberChannels) == step, Int(buf.mDataByteSize) >= frames * step * 4,
                  buf.mData != nil else { return }
        }
        let l = list[0].mData!.assumingMemoryBound(to: Float.self)
        let r = step == 1 ? list[1].mData!.assumingMemoryBound(to: Float.self) : l + 1
        // 45 s film, 30 s village hour. Derive the local sample from the
        // source timestamp so a seek or replica swap cannot replay a cue.
        let loop = NightLoops.frames
        let anchor = Int((code >> 16) & 63) * 48000
        let offset = (Int(units % Int64(loop)) + loop - anchor) % loop
        let score = PostScore(token: code, samples: file.data)
        let count = min(frames, loop-offset)
        score.render(l,r,step: step,offset: offset,count: count)
        if count < frames {
            score.render(l+count*step,r+count*step,step: step,offset: 0,count: frames-count)
        }
        withExtendedLifetime(file) {}
    }
}
