import AVFoundation
import MediaToolbox
import Synchronization

/// Test-only pre-effects meter. The audio callback passes the source buffers
/// through untouched and keeps only counts and source times, never samples.
final class LiveAudioMeter: Sendable {
    private let supported = Atomic(false)
    private let callbacks = Atomic(0)
    private let signal = Atomic(0)
    private let stamp = Atomic(-1)

    var count: Int { callbacks.load(ordering: .relaxed) }
    var hits: Int { signal.load(ordering: .acquiring) }
    var milliseconds: Int { stamp.load(ordering: .relaxed) }

    private static func meter(_ tap: MTAudioProcessingTap) -> LiveAudioMeter {
        Unmanaged<LiveAudioMeter>.fromOpaque(MTAudioProcessingTapGetStorage(tap)).takeUnretainedValue()
    }

    private func observe(_ buffers: UnsafeMutablePointer<AudioBufferList>, _ frames: Int, _ start: CMTime) {
        callbacks.wrappingAdd(1, ordering: .relaxed)
        guard supported.load(ordering: .relaxed), frames > 0, start.isNumeric else { return }
        for buffer in UnsafeMutableAudioBufferListPointer(buffers) {
            guard let data = buffer.mData else { continue }
            let samples = data.assumingMemoryBound(to: Float.self)
            let length = min(frames * Int(buffer.mNumberChannels), Int(buffer.mDataByteSize) / 4)
            for i in 0..<length where samples[i].isFinite && abs(samples[i]) > 0.0001 {
                stamp.store(Int(start.seconds * 1000), ordering: .relaxed)
                signal.wrappingAdd(1, ordering: .releasing)
                return
            }
        }
    }

    private func makeTap() throws -> MTAudioProcessingTap {
        var hooks = MTAudioProcessingTapCallbacks(
            version: 0, clientInfo: Unmanaged.passUnretained(self).toOpaque(),
            init: { _, info, storage in
                storage.pointee = Unmanaged<LiveAudioMeter>.fromOpaque(info!).retain().toOpaque()
            },
            finalize: { tap in
                Unmanaged<LiveAudioMeter>.fromOpaque(MTAudioProcessingTapGetStorage(tap)).release()
            },
            prepare: { tap, _, format in
                let f = format.pointee
                let valid = f.mFormatID == kAudioFormatLinearPCM && f.mBitsPerChannel == 32 &&
                    f.mFormatFlags & kAudioFormatFlagIsFloat != 0 && f.mFormatFlags & kAudioFormatFlagIsBigEndian == 0
                LiveAudioMeter.meter(tap).supported.store(valid, ordering: .relaxed)
            }, unprepare: nil,
            process: { tap, requested, _, buffers, frames, flags in
                var range = CMTimeRange.invalid
                guard MTAudioProcessingTapGetSourceAudio(tap, requested, buffers, flags, &range, frames) == noErr
                else { frames.pointee = 0; return }
                LiveAudioMeter.meter(tap).observe(buffers, frames.pointee, range.start)
            })
        var tap: MTAudioProcessingTap?
        guard MTAudioProcessingTapCreate(nil, &hooks, kMTAudioProcessingTapCreationFlag_PreEffects, &tap) == noErr,
              let tap else { throw Failure("Cannot create the market audio meter") }
        return tap
    }

    @MainActor
    func attach(to item: AVPlayerItem) async throws {
        guard let track = try await item.asset.loadTracks(withMediaType: .audio).first else {
            throw Failure("Missing market audio")
        }
        let input = AVMutableAudioMixInputParameters(track: track)
        input.audioTapProcessor = try makeTap()
        let mix = AVMutableAudioMix()
        mix.inputParameters = [input]
        item.audioMix = mix
    }
}
