import Compression
import CoreGraphics
import Foundation

/// A layer stopping on a single drawing must not decode its full PNG again.
/// The build packs exact premultiplied RGBA rows for each possible hold.
struct PoseBook: Codable {
    let columns, rows, width, height: Int
    let cells: [Int: Range<Int>]

    func fits(_ atlas: CGImage, sheet: Delivery.Sheet) -> Bool {
        columns == sheet.columns && rows == sheet.rows && width == atlas.width / columns &&
            height == atlas.height / rows
    }

    func drawing(_ rect: CGRect, from bytes: Data, space: CGColorSpace) -> CGImage? {
        guard !rect.isEmpty, rect.minX >= 0, rect.maxX <= 1.000001, rect.minY >= 0, rect.maxY <= 1.000001,
              abs(rect.width * CGFloat(columns) - 1) < 0.000001,
              abs(rect.height * CGFloat(rows) - 1) < 0.000001 else { return nil }
        let x = Int((rect.minX * CGFloat(columns)).rounded())
        let y = Int(((1 - rect.maxY) * CGFloat(rows)).rounded())
        guard (0..<columns).contains(x), (0..<rows).contains(y),
              let range = cells[y * columns + x], !range.isEmpty,
              range.lowerBound >= 0, range.upperBound <= bytes.count else { return nil }

        // Only the selected cell can survive the last presentation.
        let stride = width * 4
        var pixels = Data(count: stride * height)
        let count = pixels.withUnsafeMutableBytes { dst in
            bytes.withUnsafeBytes { src in
                compression_decode_buffer(dst.bindMemory(to: UInt8.self).baseAddress!, dst.count,
                                          src.bindMemory(to: UInt8.self).baseAddress! + range.lowerBound, range.count,
                                          nil, COMPRESSION_LZFSE)
            }
        }
        guard count == pixels.count, let data = CGDataProvider(data: pixels as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                       bytesPerRow: stride, space: space,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: data, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}
