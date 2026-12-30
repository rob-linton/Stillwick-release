import AVFoundation

@MainActor enum OfflineTap {
    static let rate = 48000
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
