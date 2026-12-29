import CoreGraphics
import Foundation

extension PackMotion {
    /// Keep a two-pixel filter margin around the union of the drawings
    /// and keep the original pivot inside the new cell. Never resample.
    static func borders(_ source: CGContext, sheet: Delivery.Sheet, cells: [Int]) throws -> MotionLayout.Margins {
        guard let pixels = source.data?.assumingMemoryBound(to: UInt32.self),
              source.bitsPerPixel == 32, source.bytesPerRow % 4 == 0 else {
            throw Failure.invalid("Unexpected source stride")
        }
        defer { withExtendedLifetime(source) {} }
        let w = source.width / sheet.columns, h = source.height / sheet.rows
        let stride = source.bytesPerRow / 4
        let anchorX = Int((sheet.pivot / sheet.width * CGFloat(w)).rounded(.down))
        let anchorY = Int((sheet.foot / sheet.height * CGFloat(h)).rounded(.down))
        var left = anchorX, right = w - anchorX - 1, top = anchorY, bottom = h - anchorY - 1
        for cell in cells {
            let start = (cell / sheet.columns) * h * stride + cell % sheet.columns * w
            for y in 0..<h {
                let row = start + y * stride
                for x in 0..<w where pixels[row + x] != 0 {
                    left = min(left, x)
                    right = min(right, w - 1 - x)
                    top = min(top, y)
                    bottom = min(bottom, h - 1 - y)
                }
            }
        }
        return .init(left: max(0, left - 2), top: max(0, top - 2),
                     right: max(0, right - 2), bottom: max(0, bottom - 2))
    }

    /// Reconstruct each complete source row in one small scratch buffer.
    /// Comparing only the retained rectangle cannot detect clipped pixels.
    static func verify(_ source: CGContext, sheet: Delivery.Sheet, page: CGContext,
                       layout: MotionLayout, url: URL) throws {
        defer { withExtendedLifetime((source, page)) {} }
        let width = source.width / sheet.columns, height = source.height / sheet.rows
        let edge = layout.margins ?? .zero
        let w = width - edge.left - edge.right, h = height - edge.top - edge.bottom
        guard w > 0, h > 0, page.width == w * layout.columns, page.height == h * layout.rows,
              let original = source.data, let packed = page.data else { throw Failure.invalid(url.path) }
        let row = UnsafeMutableRawPointer.allocate(byteCount: width * 4, alignment: 4)
        defer { row.deallocate() }
        for (slot, cell) in layout.cells.enumerated() {
            let from = (slot / layout.columns) * h * page.bytesPerRow + slot % layout.columns * w * 4
            let start = (cell / sheet.columns) * height * source.bytesPerRow + cell % sheet.columns * width * 4
            for y in 0..<height {
                memset(row, 0, width * 4)
                let index = y - edge.top
                if (0..<h).contains(index) {
                    let pixels = packed.advanced(by: from + index * page.bytesPerRow)
                    memcpy(row.advanced(by: edge.left * 4), pixels, w * 4)
                }
                let expected = original.advanced(by: start + y * source.bytesPerRow)
                guard memcmp(expected, row, width * 4) == 0 else {
                    throw Failure.differentPixels(url, cell: cell, row: y)
                }
            }
        }
    }
}
