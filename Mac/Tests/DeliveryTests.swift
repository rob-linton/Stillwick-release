import AppKit
import QuartzCore

/// Check the conversion from top-origin artwork to bottom-origin AppKit layers
/// even on build machines without a visible desktop.
@main
@MainActor
struct DeliveryTests {
    static func main() {
        guard let bundle = Bundle(path: CommandLine.arguments[1]),
              let art = DeliveryArt.load(from: bundle) else { fatalError("Missing delivery artwork") }
        let route = art.route
        precondition(abs(route.rect(0).maxY - 1) < 0.00001)
        precondition(route.rect(route.columns * route.rows - 1).minY == 0)
        precondition(abs(route.rect(route.columns).maxY - route.rect(0).minY) < 0.00001)
        let first = route.frames[0]
        let parent = CALayer(), movie = CALayer()
        parent.addSublayer(movie)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let overlay = ResidentLayer(art: art, defaults: nil)
        for size in [CGSize(width: 1728, height: 1117), CGSize(width: 3440, height: 1440)] {
            parent.bounds = CGRect(origin: .zero, size: size)
            overlay.place(in: parent, above: movie)
            let frame = overlay.stage.frame
            precondition(frame.width >= size.width - 0.01 && frame.height >= size.height - 0.01)
            precondition(abs(frame.midX - size.width / 2) < 0.01 && abs(frame.midY - size.height / 2) < 0.01)
            precondition(abs(frame.width / frame.height - 1584.0 / 992.0) < 0.00001)
        }
        guard let figure = overlay.stage.sublayers?.first(where: { $0.name == "Stillwick.Apprentice" })
        else { fatalError("Missing figure") }
        precondition(figure.position == CGPoint(x: first.x, y: 992 - first.y))
        precondition(figure.contentsRect == route.rect(first.rest))
        precondition(abs((1 - figure.anchorPoint.y) * route.height - route.foot) < 0.00001)
        overlay.start()
        overlay.start()
        guard let walk = figure.animation(forKey: "walk") as? CAAnimationGroup else { fatalError("Missing walk") }
        precondition(walk.duration == route.duration && walk.preferredFrameRateRange.maximum == Float(route.fps))
        precondition(figure.animationKeys() == ["walk"])
        overlay.pause()
        overlay.pause()
        precondition(overlay.stage.sublayers?.allSatisfy { $0.animationKeys()?.isEmpty ?? true } == true)
        print("Resident artwork, orientation, placement, frame preference and rest passed")
    }
}
