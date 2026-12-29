import AppKit
import AVFoundation
import ScreenSaver

/// Run as a separate executable so loading the bundle tests NSPrincipalClass,
/// exported symbols and resource discovery inside a foreign host.
@main
struct SaverSmoke {
    @MainActor static func main() {
        precondition(CommandLine.arguments.count == 2, "Specify the built .saver path")
        _ = NSApplication.shared
        let url = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        guard let bundle = Bundle(url: url), bundle.load(),
              let saver = bundle.principalClass as? ScreenSaverView.Type,
              NSStringFromClass(saver) == "StillwickSaverView" else {
            fatalError("The saver bundle did not load its principal class")
        }
        precondition(bundle.url(forResource: "sky", withExtension: "jpg") != nil)
        precondition(bundle.url(forResource: "Skygarden", withExtension: "mp4") != nil)

        for preview in [true, false] {
            let frame = NSRect(x: 0, y: 0, width: 800, height: 500)
            guard let view = saver.init(frame: frame, isPreview: preview),
                  let scene = view.subviews.first,
                  let video = scene.layer?.sublayers?.compactMap({ $0 as? AVPlayerLayer }).first else {
                fatalError("No Skygarden view in the saver")
            }
            precondition(view.isPreview == preview)
            precondition(view.hasConfigureSheet && view.configureSheet != nil)
            precondition(scene.layer?.contents != nil, "Missing poster")
            precondition(scene.layer?.contentsGravity == .resizeAspectFill)
            precondition(video.videoGravity == .resizeAspectFill)
            // Neither a settings preview nor a detached full saver may play.
            for _ in 0..<3 {
                view.startAnimation()
                view.startAnimation()
                view.animateOneFrame()
                precondition(video.player == nil)
                view.stopAnimation()
                view.stopAnimation()
                view.animateOneFrame()
                precondition(!view.isAnimating && video.player == nil)
            }
        }
        print("Stillwick saver loading, poster, preview, detach and late callbacks passed.")
    }
}
