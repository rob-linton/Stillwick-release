import CoreMedia
import AVFoundation
import Synchronization

/// Share the mapped layers across the market looper. The village publishes
/// all three gains at once. No clock, queue or file lookups on the audio thread.
final class NightMix: Sendable {
    private let layers = AtomicLazyReference<NightLoops>()
    private let target = Atomic<UInt64>(0)
    private let previous = Atomic<UInt64>(0)
    let post = PostMixer()
    let supported = Atomic(false)
    @MainActor private var loading: Task<Void, Never>?

    #if NIGHT_TEST
    let mixed = Atomic(0)
    let stamp = Atomic(-1)
    var ready: Bool { layers.load() != nil }
    #endif

    @MainActor
    func set(_ gains: (crickets: Float, cicadas: Float, water: Float), folder: @autoclosure () -> URL?) {
        // Fixed point keeps transitions coherent with one atomic load.
        func pack(_ gain: Float) -> UInt64 { UInt64(min(65535, max(0, (gain * 32768).rounded()))) }
        let packed = pack(gains.crickets) | pack(gains.cicadas) << 16 | pack(gains.water) << 32
        if target.load(ordering: .relaxed) != packed { target.store(packed, ordering: .relaxed) }
        guard packed != 0, loading == nil, let folder = folder() else { return }
        // A missing or damaged layer leaves the original soundtrack alone.
        // Try only once per presentation, on the first audible evening.
        loading = Task.detached(priority: .utility) { [weak self] in
            guard let sounds = NightLoops(folder: folder), !Task.isCancelled else { return }
            _ = self?.layers.storeIfNil(sounds)
        }
    }

    func silence() {
        post.silence()
        guard target.load(ordering: .relaxed) != 0 || previous.load(ordering: .relaxed) != 0 else { return }
        target.store(0, ordering: .relaxed)
        previous.store(0, ordering: .relaxed)
    }

    @MainActor
    func stop() {
        silence()
        post.stop()
        loading?.cancel()
    }

    func process(_ buffers: UnsafeMutablePointer<AudioBufferList>, frames: Int, at time: CMTime) {
        guard supported.load(ordering: .relaxed) else { return }
        post.mix(buffers,frames:frames,at:time)
        let next = target.load(ordering: .relaxed)
        guard (next != 0 || previous.load(ordering: .relaxed) != 0),
              supported.load(ordering: .relaxed), frames > 0, frames <= NightLoops.frames,
              time.isNumeric, let sounds = layers.load() else { return }
        let start = CMTimeConvertScale(time, timescale: Int32(NightLoops.rate), method: .roundHalfAwayFromZero).value
        guard start >= 0 else { return }
        let first = Int(start) % NightLoops.frames
        let list = UnsafeMutableAudioBufferListPointer(buffers)
        guard list.count == 1 || list.count == 2 else { return }
        let channels = 2 / list.count
        for buf in list {
            guard Int(buf.mNumberChannels) == channels, Int(buf.mDataByteSize) >= frames * channels * 4,
                  buf.mData != nil else { return }
        }

        // Interpolate a new gain across the buffer to avoid steps between
        // village minutes. Source timestamps carry seeks and replica changes.
        let old = previous.exchange(next, ordering: .relaxed)
        func gain(_ packed: UInt64, _ shift: Int) -> Float { Float((packed >> shift) & 65535) / 32768 }
        let a = gain(old, 0) / 32768, b = gain(old, 16) / 32768, c = gain(old, 32)
        let da = (gain(next, 0) / 32768 - a) / Float(frames)
        let db = (gain(next, 16) / 32768 - b) / Float(frames)
        let dc = (gain(next, 32) - c) / Float(frames)
        let crickets = sounds.crickets.samples, cicadas = sounds.cicadas.samples
        let water = sounds.water.samples
        let left = list[0].mData!.assumingMemoryBound(to: Float.self)
        let right = channels == 1 ? list[1].mData!.assumingMemoryBound(to: Float.self) : left + 1
        var index = first * 2
        for i in 0..<frames {
            let x = a + da * Float(i+1), y = b + db * Float(i+1)
            let l = Float(crickets[index]) * x + Float(cicadas[index]) * y
            let r = Float(crickets[index+1]) * x + Float(cicadas[index+1]) * y
            let j = i * channels
            // Both water tracks contain the same sample-aligned splash cues.
            let t = c + dc * Float(i+1)
            let wl = left[j] + (Float(water[index]) / 32768 - left[j]) * t
            let wr = right[j] + (Float(water[index+1]) / 32768 - right[j]) * t
            left[j] = min(1, max(-1, wl + l))
            right[j] = min(1, max(-1, wr + r))
            index += 2
            if index == NightLoops.frames * 2 { index = 0 }
        }
        withExtendedLifetime(sounds) {}
        #if NIGHT_TEST
        stamp.store(first, ordering: .relaxed)
        mixed.wrappingAdd(frames, ordering: .relaxed)
        #endif
    }
}
