import AVFoundation
import Synchronization

/// Route the film's continuous stereo stream through the same night mixer
/// as AVPlayer. Only the village clock jumps between appointments.
@MainActor
enum SeasonReviewAudio {
    static func mix(_ shots: [VillageState], seconds: Int, folder: URL) async throws {
        let nightMix = NightMix()
        defer { nightMix.stop() }
        nightMix.supported.store(true, ordering: .relaxed)
        let night = shots.last!
        nightMix.set(MarketAmbience.night(at: night.elapsed, season: night.season), folder: folder)
        for _ in 0..<200 where !nightMix.ready { try await Task.sleep(for: .milliseconds(10)) }
        precondition(nightMix.ready, "Missing or damaged night recordings")

        let frames = NightLoops.rate / VillageClock.rate
        let ticks = seconds * VillageClock.rate
        let bytes = frames * 2 * MemoryLayout<Float>.stride
        var data = FileHandle.standardInput.readDataToEndOfFile()
        precondition(data.count == shots.count * ticks * bytes, "Wrong duration for the market film")
        data.withUnsafeMutableBytes { raw in
            let stereo = raw.bindMemory(to: Float.self).baseAddress!
            var first = 0
            var gain = MarketAmbience.level(at: shots[0].elapsed)
            for shot in shots {
                for tick in shot.elapsed..<(shot.elapsed + ticks) {
                    let pair = MarketAmbience.night(at: tick, season: shot.season)
                    nightMix.set(pair, folder: folder)
                    let time = CMTime(value: Int64(first), timescale: Int32(NightLoops.rate))
                    let samples = stereo + first * 2
                    let buffer = AudioBuffer(mNumberChannels: 2, mDataByteSize: UInt32(bytes), mData: samples)
                    var list = AudioBufferList(mNumberBuffers: 1, mBuffers: buffer)
                    nightMix.process(&list, frames: frames, at: time)

                    // Smooth the player's fader over one tick to avoid clicks at cuts.
                    let next = MarketAmbience.level(at: tick)
                    for i in 0..<frames {
                        let level = gain + (next - gain) * Float(i + 1) / Float(frames)
                        samples[i*2] *= level
                        samples[i*2+1] *= level
                    }
                    gain = next
                    first += frames
                }
            }
        }
        try FileHandle.standardOutput.write(contentsOf: data)
    }
}
