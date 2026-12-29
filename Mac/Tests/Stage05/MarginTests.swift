import AppKit

/// Measure from the pivot to each ORIGINAL edge, restoring the omitted
/// pixels in logical units. Independent of the runtime sheet conversion.
@MainActor
struct MarginTests {
    let edge: MotionLayout.Margins
    let track: MotionTests.Track
    let pixel: CGSize

    private static var seen = Set<URL>()
    private static var original = 0, packed = 0

    init(track: MotionTests.Track, image: CGImage, grid: MotionTests.Grid, file: URL) {
        self.track = track
        edge = grid.margins
        let source = track.original, sheet = track.sheet
        let w = source.width / sheet.columns, h = source.height / sheet.rows
        pixel = CGSize(width: sheet.width / CGFloat(w), height: sheet.height / CGFloat(h))
        precondition((w - edge.left - edge.right) * grid.columns == image.width)
        precondition((h - edge.top - edge.bottom) * grid.rows == image.height)
        // Legs share one page. Short waits can also revisit a page.
        if Self.seen.insert(file).inserted {
            Self.original += w * h * grid.cells.count
            Self.packed += (image.width / grid.columns) * (image.height / grid.rows) * grid.cells.count
        }
    }

    static func totals() {
        precondition(seen.count == 19 * 4 && packed > 0 && packed < original)
        print("Checked", seen.count, "movement grids and", packed, "of", original, "cell pixels retained")
    }

    func check(_ bounds: CGRect, anchor: CGPoint, size: CGFloat) {
        let source = track.sheet
        let scale = size / 160
        let x = pixel.width * scale, y = pixel.height * scale
        func equal(_ a: CGFloat, _ b: CGFloat) {
            precondition(abs(a - b) < 1e-6, "\(track.name) edge \(a) vs \(b)")
        }
        precondition(bounds.origin == .zero)
        equal(anchor.x * bounds.width + CGFloat(edge.left) * x, source.pivot * scale)
        equal((1 - anchor.x) * bounds.width + CGFloat(edge.right) * x, (source.width - source.pivot) * scale)
        equal((1 - anchor.y) * bounds.height + CGFloat(edge.top) * y, source.foot * scale)
        equal(anchor.y * bounds.height + CGFloat(edge.bottom) * y, (source.height - source.foot) * scale)
    }

    static func reset(_ layer: CALayer, track: MotionTests.Track, size: CGFloat) {
        precondition(layer.anchorPoint == track.sheet.anchor)
        precondition(layer.bounds == track.sheet.bounds(size: size))
    }

    static func invalid() {
        let sheet = Delivery.Sheet(columns: 1, rows: 1, width: 8, height: 8, pivot: 4, foot: 6)
        func accepted(_ l: Int, _ t: Int, _ r: Int, _ b: Int) -> Bool {
            let edge = MotionLayout.Margins(left: l, top: t, right: r, bottom: b)
            return MotionLayout(columns: 1, rows: 1, cells: [0], margins: edge)
                .drawing(sheet, width: 16, height: 16) != nil
        }
        precondition(accepted(3, 2, 1, 1))
        precondition(!accepted(-1, 0, 0, 0) && !accepted(0, Int.min, 0, 0))
        precondition(!accepted(0, 0, Int.max, 0) && !accepted(0, 0, 0, Int.max))
        precondition(!accepted(8, 0, 8, 0) && !accepted(0, 4, 0, 12))
        precondition(!accepted(8, 0, 0, 0) && !accepted(0, 12, 0, 0))
        precondition(!accepted(0, 0, 8, 0) && !accepted(0, 0, 0, 5))
    }
}
