import AVFoundation
import Synchronization

/// Compile with -D NIGHT_TEST and supply the Motion directory.
/// Pass "live" as the second argument for a silent AVPlayerLooper check.
@main @MainActor
enum NightTests {
    static func main() async throws {
        let args = CommandLine.arguments
        let motion = URL(fileURLWithPath: args[1], isDirectory: true)
        let folder = motion.appendingPathComponent("seasons")
        let loops = NightLoops(folder: folder)!
        precondition(NightLoops(folder: motion) == nil)
        precondition(NightLoops.Layer(motion.appendingPathComponent("sky.jpg")) == nil)
        let mix = NightMix()
        mix.supported.store(true, ordering: .relaxed)
        mix.set((0, 0, 0), folder: folder)
        precondition(!mix.ready)
        mix.set((0.375, 0.5, 0.75), folder: folder)
        for _ in 0..<200 where !mix.ready { try await Task.sleep(for: .milliseconds(10)) }
        precondition(mix.ready)
        check(mix: mix, loops: loops)
        if args.dropFirst(2).first == "live" {
            try await playback(motion: motion, folder: folder)
        }
    }

    static func check(mix: NightMix, loops: NightLoops) {
        let frames = 768
        let left = UnsafeMutablePointer<Float>.allocate(capacity: frames * 2)
        let right = UnsafeMutablePointer<Float>.allocate(capacity: frames)
        let buffers = AudioBufferList.allocate(maximumBuffers: 2)
        defer { left.deallocate(); right.deallocate(); free(buffers.unsafeMutablePointer) }
        let first = NightLoops.frames - 257
        let start = CMTime(value: Int64(first), timescale: Int32(NightLoops.rate))
        func render(_ planar: Bool, at time: CMTime = .zero) {
            left.update(repeating: 0.01, count: frames * 2)
            right.update(repeating: 0.01, count: frames)
            let channels: UInt32 = planar ? 1 : 2
            buffers.unsafeMutablePointer.pointee.mNumberBuffers = planar ? 2 : 1
            buffers[0] = AudioBuffer(mNumberChannels: channels, mDataByteSize: UInt32(frames * 4) * channels, mData: left)
            if planar { buffers[1] = AudioBuffer(mNumberChannels: 1, mDataByteSize: UInt32(frames * 4), mData: right) }
            mix.process(buffers.unsafeMutablePointer, frames: frames, at: time)
        }
        render(false)
        for planar in [false, true] {
            render(planar, at: start)
            for f in 0..<frames {
                for channel in 0..<2 {
                    let index = (first + f) % NightLoops.frames * 2 + channel
                    let source = 0.375 * Float(loops.crickets.samples[index]) + 0.5 * Float(loops.cicadas.samples[index])
                        + 0.75 * Float(loops.water.samples[index])
                    let actual = planar ? (channel == 0 ? left[f] : right[f]) : left[f * 2 + channel]
                    precondition(abs(actual - (0.0025 + source / 32768)) < 0.000002)
                }
            }
        }
        render(false, at: .invalid)
        precondition(left[0] == 0.01)
        mix.supported.store(false, ordering: .relaxed)
        render(false)
        precondition(left[0] == 0.01)
        mix.supported.store(true, ordering: .relaxed)
        mix.silence()
        render(false)
        precondition(left[0] == 0.01 && left[100] == 0.01)
        mix.stop()
        print("Night PCM passed, stereo and planar, timestamp wrap, missing assets, silence and unsupported format")
    }
}
