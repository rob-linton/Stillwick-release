import AVFoundation

/// Offline PCM at the exact same starting ticks as the inspection reel.
/// Keep the sky channel out of the per-action checks.
@main @MainActor enum SoundChecks {
    static func main() async throws {
        let args = CommandLine.arguments
        let folder = URL(fileURLWithPath: args[1])
        let mix = NightMix()
        mix.supported.store(true, ordering: .relaxed)
        let examples = CraftShots.examples(), window = CraftShots.range
        var heard = Set<PostScore.Craft>()
        for state in examples.values {
            guard let call = state.places.call else { preconditionFailure() }
            let sound = PostScore.Craft(call)
            let code = PostAmbience.cue(state)
            precondition((code >> 12) & 15 == sound.rawValue)
            guard sound != .quiet, heard.insert(sound).inserted else { continue }
            mix.post.set(code & ~UInt64(192), folder: folder)
            for _ in 0..<300 where !mix.post.ready { try await Task.sleep(nanoseconds: 10_000_000) }
            precondition(mix.post.ready)
            let first = (state.elapsed + window.lowerBound) % 2700 * 800
            let count = window.count * 800
            let samples = OfflineTap.render(mix, stamp: first, count: count)
            let alternate = OfflineTap.render(mix, stamp: first, count: count, planar: true)
            precondition(samples == alternate && samples.contains { abs($0) > 0.003 })
            var left: Float = 0, right: Float = 0
            for i in stride(from: 0, to: samples.count, by: 2) {
                left += abs(samples[i])
                right += abs(samples[i+1])
            }
            switch call.street {
            case .west: precondition(left > right)
            case .east: precondition(left < right)
            case .market: precondition(left == right)
            }
            mix.silence()
            precondition(OfflineTap.render(mix, stamp: first, count: count).allSatisfy { $0 == 0 })
        }
        precondition(heard.count == PostScore.Craft.allCases.count - 1)
        if args.count == 3 {
            var reel = Data()
            for shot in CraftShots.order {
                let state = examples[shot]!
                let first = (state.elapsed + window.lowerBound) % 2700 * 800
                mix.post.set(PostAmbience.cue(state), folder: folder)
                var samples = OfflineTap.render(mix, stamp: first, count: window.count * 800)
                for i in 0..<2400 {
                    let scale = Float(i)/2400
                    samples[i] *= scale
                    samples[samples.count-1-i] *= scale
                }
                samples.withUnsafeBytes { reel.append(contentsOf: $0) }
            }
            try reel.write(to: URL(fileURLWithPath: args[2]))
        }
        mix.stop()
        print(heard.count, "landmark sounds, timestamps, stereo pan, matching planar PCM and silence passed")
    }
}
