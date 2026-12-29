import CoreGraphics

/// All cells in a page use the same native-pixel margins. A track can
/// keep one anchor throughout a turn, including mirrors and rotations.
struct MotionLayout: Codable {
    struct Margins: Codable, Equatable {
        let left, top, right, bottom: Int
        static let zero = Self(left: 0, top: 0, right: 0, bottom: 0)
    }

    let columns, rows: Int
    let cells: [Int]
    let margins: Margins?

    func drawing(_ original: Delivery.Sheet, width: Int, height: Int) -> Delivery.Sheet? {
        let edge = margins ?? .zero
        guard width > 0, height > 0,
              (0..<width).contains(edge.left), (0..<height).contains(edge.top),
              (0..<(width - edge.left)).contains(edge.right),
              (0..<(height - edge.top)).contains(edge.bottom) else { return nil }
        let x = original.width / CGFloat(width), y = original.height / CGFloat(height)
        let sheet = Delivery.Sheet(columns: columns, rows: rows,
            width: original.width - CGFloat(edge.left + edge.right) * x,
            height: original.height - CGFloat(edge.top + edge.bottom) * y,
            pivot: original.pivot - CGFloat(edge.left) * x,
            foot: original.foot - CGFloat(edge.top) * y)
        return sheet.valid ? sheet : nil
    }
}
