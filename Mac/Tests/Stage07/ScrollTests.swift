import AppKit

/// Run without a desktop or saver window, even on headless build hosts.
@main @MainActor
enum ScrollTests {
    static func main() {
        guard let bundle = Bundle(path: CommandLine.arguments[1]),
              let image = VillageScroll.image(in: bundle) else { fatalError("Missing typeset scroll") }
        precondition(image.width == 1088 && image.height == 544)
        let scroll = VillageScroll()
        let scene = CALayer()
        for (w, h) in [(1728, 1117), (3440, 1440), (1024, 768), (800, 500), (1080, 1920)] {
            scene.bounds = CGRect(x: 19, y: 30, width: w, height: h)
            scroll.place(on: scene, bundle: bundle)
            let paper = scene.sublayers!.first!
            precondition(scene.sublayers?.count == 1 && paper.contents != nil)
            let frame = paper.frame
            precondition(scene.bounds.contains(frame) && frame.width == 2 * frame.height)
            precondition(frame.midX < scene.bounds.midX && frame.midY > scene.bounds.midY)
            for _ in 0..<10 { scroll.place(on: scene, bundle: bundle) }
            precondition(scene.sublayers?.first === paper && paper.animationKeys()?.isEmpty != false)
        }
        let replacement = CALayer()
        replacement.bounds = scene.bounds
        scroll.place(on: replacement, bundle: bundle)
        precondition(scene.sublayers?.isEmpty != false && replacement.sublayers?.count == 1)
        scroll.remove()
        scroll.remove()
        precondition(replacement.sublayers?.isEmpty != false)
        print("Welcome scroll placement, layer reuse, backing replacement and dismissal passed")
    }
}
