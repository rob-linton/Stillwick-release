import CoreGraphics

/// Match AVPlayer's aspect fill. When the market is on a wider primary
/// display, trim the sky first so the pavement stays on screen.
enum StreetViewport {
    static func rect(_ panel: StreetPanel, in bounds: CGRect) -> CGRect {
        let size = StreetJourney.size(for: panel)
        guard panel == .market, bounds.width * size.height > bounds.height * size.width else { return bounds }
        return CGRect(origin: bounds.origin, size: CGSize(width: bounds.width,
                         height: bounds.width * size.height / size.width))
    }
}
