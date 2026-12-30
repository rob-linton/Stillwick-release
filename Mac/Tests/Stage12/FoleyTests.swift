import AVFoundation

/// Exercise the real stereo tap without touching the sound device.
/// The optional second argument receives the preview's interleaved floats.
@main @MainActor enum FoleyTests {
    static let rate = 48000
    static let hour = rate * 30
    static let streets = District(StreetPanel.allCases)

    static func main() async throws {
        let args = CommandLine.arguments
        let folder = URL(fileURLWithPath: args[1])
        let preview = args.count == 3 ? URL(fileURLWithPath: args[2]) : nil
        let mix = NightMix()
        mix.supported.store(true, ordering: .relaxed)
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var trips = Set<Bool>(), heard = Set<Int>()
        for _ in 0..<(24*360) {
            state.advance(NeighbourShift.duration, streets: streets)
            let token = PostAmbience.cue(state)
            let trip = state.post.flight.flatMap { trips.insert($0.cargo).inserted ? $0 : nil }
            let action = Int(token & 15)
            guard (action != 0 && heard.insert(action).inserted) || trip != nil else { continue }
            mix.post.set(token, folder: folder)
            for _ in 0..<300 where !mix.post.ready { try await Task.sleep(nanoseconds: 10_000_000) }
            precondition(mix.post.ready)
            let stamp = state.elapsed % 2700 * 800
            if let trip {
                let film = render(mix, stamp: stamp, count: hour)
                let name = trip.cargo ? "cargo" : "letter"
                let patch = render(mix, stamp: stamp + 137 * 4800, count: 2*rate, planar: true)
                precondition(film[137*9600..<(137*9600+patch.count)].elementsEqual(patch))
                func balance(_ from: Int) -> Float {
                    stride(from: from*rate*2, to: (from+6)*rate*2, by: 2).reduce(0) {
                        $0 + abs(film[$1]) - abs(film[$1+1])
                    }
                }
                let left = trip.route.first == .west
                precondition((balance(2) > 0) == left && (balance(23) < 0) == left)
                let peak = film.reduce(Float(0)) { max($0, abs($1)) }
                precondition(peak < 0.95 && peak > 0.01)
                print(name, "tick", trip.start, trip.route, "peak", peak)
                if let preview {
                    try film.withUnsafeBytes { try Data($0).write(to: preview.appendingPathComponent(name + ".f32")) }
                }
            }
            if action != 0 {
                // Isolate the hand sounds, even during a mail crossing.
                mix.post.set(token & ~UInt64(192), folder: folder)
                let start = stamp + 11*rate
                let active = render(mix, stamp: start, count: 9*rate)
                precondition(active.contains { abs($0) > 0.002 })
                mix.silence()
                precondition(render(mix, stamp: start, count: 9*rate).allSatisfy { $0 == 0 })
            }
            if heard.count == 10 && trips.count == 2 { break }
        }
        if let preview {
            let shots = PostShots.examples()
            var reel = Data()
            for action in PostShots.order() {
                let sample = shots[action]!, range = PostShots.range(action)
                mix.post.set(PostAmbience.cue(sample), folder: folder)
                let first = (sample.elapsed + range.lowerBound) % 2700 * 800
                let length = range.count * 800
                var segment = render(mix, stamp: first, count: length)
                // Short fades at review cuts only.
                for i in 0..<2400 {
                    for index in [i, length - i - 1] {
                        for channel in 0..<2 { segment[2*index+channel] *= Float(i)/2400 }
                    }
                }
                segment.withUnsafeBytes { reel.append(contentsOf: $0) }
            }
            try reel.write(to: preview.appendingPathComponent("actions.f32"))
        }
        mix.stop()
        precondition(heard.count == 10 && trips.count == 2)
        print("Checked both flights, stereo pan, PCM wrap and planar seek, ten street cues and immediate silence")
    }

    static func render(_ mix: NightMix, stamp: Int, count: Int, planar: Bool = false) -> [Float] {
        let list = AudioBufferList.allocate(maximumBuffers: 2)
        let n = 997
        let data = UnsafeMutablePointer<Float>.allocate(capacity: n*2)
        defer { data.deallocate(); free(list.unsafeMutablePointer) }
        var out = [Float](repeating: 0, count: count*2)
        let step = planar ? 1 : 2
        list.unsafeMutablePointer.pointee.mNumberBuffers = planar ? 2 : 1
        for offset in stride(from: 0, to: count, by: n) {
            let size = min(n, count-offset)
            data.update(repeating: 0, count: n*2)
            for k in 0..<list.count {
                list[k] = AudioBuffer(mNumberChannels: UInt32(step), mDataByteSize: UInt32(size*step*4), mData: data+n*k)
            }
            let time = CMTime(value: Int64((stamp+offset) % (rate*45)), timescale: Int32(rate))
            mix.process(list.unsafeMutablePointer, frames: size, at: time)
            for i in 0..<size {
                out[2*(offset+i)] = data[i*step]
                out[2*(offset+i)+1] = data[i*step + (planar ? n : 1)]
            }
        }
        return out
    }
}
