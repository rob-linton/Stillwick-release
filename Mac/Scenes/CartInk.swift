import QuartzCore

/// Stamp the tight part of each atlas cell once. CALayer.contents must
/// never retain the whole source atlas when the desktop settles.
@MainActor
struct CartInk {
    let name: String
    let image: CGImage
    let bounds: CGRect

    init?(_ key: String, book: SpriteBook) {
        guard let index = book.clips[key]?.cells.first else { return nil }
        let cell = book.sheet.rect(index)
        let window: CGRect
        var pivotY: CGFloat = 188
        switch key {
        case "engine": window = .init(x: -128, y: 0, width: 253, height: 162)
        case "bed": window = .init(x: -100, y: 41, width: 219, height: 60)
        case "spoke":
            pivotY = 98
            window = .init(x: -37, y: -37, width: 74, height: 74)
        case "collar":
            pivotY = 98
            window = .init(x: -8, y: -11, width: 16, height: 22)
        case "puff":
            pivotY = 98
            window = .init(x: -24, y: -18, width: 49, height: 41)
        case "gleam":
            pivotY = 98
            window = .init(x: -35, y: -35, width: 70, height: 70)
        case "flour", "grain", "fruit": window = .init(x: -36, y: 0, width: 73, height: 86)
        case "iron": window = .init(x: -14, y: 72, width: 120, height: 67)
        case "marker": window = .init(x: -5, y: -4, width: 53, height: 78)
        default: return nil
        }
        let sheet = book.sheet
        guard sheet.width == 256, sheet.height == 196, sheet.pivot == 128, sheet.foot == 188
        else { return nil }
        let x = cell.width / sheet.width, y = cell.height / sheet.height
        let source = CGRect(x: cell.minX + x * (sheet.pivot + window.minX),
                            y: cell.minY + y * (sheet.height - pivotY + window.minY),
                            width: x * window.width, height: y * window.height)
        guard let stamp = RestingScene.copyCell(book.image, rect: source) else { return nil }
        name = key
        image = stamp
        bounds = window
    }

    func place(in parent: CALayer, x: CGFloat = 0, y: CGFloat = 0) -> CALayer {
        let stamp = CALayer()
        stamp.name = "Stillwick.Cart." + name
        stamp.contents = image
        stamp.bounds = CGRect(origin: .zero, size: bounds.size)
        stamp.anchorPoint = CGPoint(x: -bounds.minX / bounds.width, y: -bounds.minY / bounds.height)
        stamp.position = CGPoint(x: x, y: y)
        parent.addSublayer(stamp)
        return stamp
    }
}
