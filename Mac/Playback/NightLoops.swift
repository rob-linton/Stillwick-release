import Foundation

/// Immutable PCM layers exported to the exact market loop length.
/// Keep the backing bytes alive for the tap, even across an item rollover.
final class NightLoops: @unchecked Sendable {
    static let rate = 48_000
    static let frames = 45 * rate

    struct Layer {
        private let file: NSData
        let samples: UnsafePointer<Int16>

        init?(_ url: URL) {
            // Our exporter emits canonical 44-byte PCM16LE WAV headers.
            // Reject other formats rather than trying to decode in the tap.
            let bytes = NightLoops.frames * 4
            guard !Task.isCancelled, let data = try? NSData(contentsOf: url, options: .mappedIfSafe),
                  data.length == bytes + 44 else { return nil }
            let p = data.bytes
            func word(_ offset: Int) -> Int {
                Int(UInt32(littleEndian: p.loadUnaligned(fromByteOffset: offset, as: UInt32.self)))
            }
            guard word(0) == 0x46464952, word(4) == bytes + 36, word(8) == 0x45564157, // RIFF, WAVE
                  word(12) == 0x20746d66, word(16) == 16, word(20) == 0x00020001, // fmt, stereo PCM
                  word(24) == NightLoops.rate, word(28) == NightLoops.rate * 4,
                  word(32) == 0x00100004, word(36) == 0x61746164, word(40) == bytes, // 16 bit, data
                  Int(bitPattern: p).isMultiple(of: 2) else { return nil }
            file = data
            samples = p.advanced(by: 44).assumingMemoryBound(to: Int16.self)
        }
    }

    let crickets, cicadas, water: Layer

    init?(folder: URL) {
        guard let first = Layer(folder.appendingPathComponent("NightCrickets.wav")),
              let second = Layer(folder.appendingPathComponent("NightCicadas.wav")),
              let stream = Layer(folder.appendingPathComponent("NightWater.wav")) else { return nil }
        water = stream
        crickets = first
        cicadas = second
    }
}
