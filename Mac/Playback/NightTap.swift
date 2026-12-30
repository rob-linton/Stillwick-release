import AVFoundation
import MediaToolbox
import Synchronization

extension NightMix {
    private static func source(_ tap: MTAudioProcessingTap) -> NightMix {
        Unmanaged<NightMix>.fromOpaque(MTAudioProcessingTapGetStorage(tap)).takeUnretainedValue()
    }

    private func makeTap() -> MTAudioProcessingTap? {
        var hooks = MTAudioProcessingTapCallbacks(
            version: 0, clientInfo: Unmanaged.passUnretained(self).toOpaque(),
            init: { _, info, storage in
                storage.pointee = Unmanaged<NightMix>.fromOpaque(info!).retain().toOpaque()
            },
            finalize: { tap in
                Unmanaged<NightMix>.fromOpaque(MTAudioProcessingTapGetStorage(tap)).release()
            },
            prepare: { tap, _, description in
                let f = description.pointee
                let valid = f.mFormatID == kAudioFormatLinearPCM && f.mBitsPerChannel == 32 &&
                    f.mFormatFlags & kAudioFormatFlagIsFloat != 0 && f.mFormatFlags & kAudioFormatFlagIsBigEndian == 0 &&
                    f.mSampleRate == Double(NightLoops.rate) && f.mChannelsPerFrame == 2 &&
                    f.mBytesPerFrame == (f.mFormatFlags & kAudioFormatFlagIsNonInterleaved == 0 ? 8 : 4)
                NightMix.source(tap).supported.store(valid, ordering: .relaxed)
            }, unprepare: nil,
            process: { tap, requested, _, buffers, frames, flags in
                var range = CMTimeRange.invalid
                guard MTAudioProcessingTapGetSourceAudio(tap, requested, buffers, flags, &range, frames) == noErr
                else { frames.pointee = 0; return }
                NightMix.source(tap).process(buffers, frames: frames.pointee, at: range.start)
            })
        // SDKs import the Create function's retained result in two ways.
        // Infer the output type from the imported signature and take ownership once.
        func create<T>(_ factory: (UnsafeMutablePointer<T?>) -> OSStatus) -> T? {
            var value: T?
            guard factory(&value) == noErr else { return nil }
            return value
        }
        func owned(_ tap: MTAudioProcessingTap?) -> MTAudioProcessingTap? { tap }
        func owned(_ tap: Unmanaged<MTAudioProcessingTap>?) -> MTAudioProcessingTap? {
            tap?.takeRetainedValue()
        }
        let tap = create { MTAudioProcessingTapCreate(nil, &hooks, kMTAudioProcessingTapCreationFlag_PreEffects, $0) }
        return owned(tap)
    }

    /// Install before AVPlayerLooper copies the template. The player's own
    /// mute, volume and paused state apply to the whole stereo signal.
    @MainActor
    static func attach(to item: AVPlayerItem, track: AVAssetTrack) -> NightMix? {
        let source = NightMix()
        guard let tap = source.makeTap() else { return nil }
        let input = AVMutableAudioMixInputParameters(track: track)
        input.audioTapProcessor = tap
        let mix = AVMutableAudioMix()
        mix.inputParameters = [input]
        item.audioMix = mix
        return source
    }
}
