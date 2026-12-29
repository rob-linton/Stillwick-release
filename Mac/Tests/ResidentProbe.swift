import AppKit
import QuartzCore

/// A fresh AppKit process and an offscreen window, isolated from the movies,
/// sound and user preferences. RSS includes AppKit and excludes WindowServer.
@main
@MainActor
struct ResidentProbe {
    static let mib = 1024.0 * 1024.0

    static func memory() -> Double {
        var info = mach_task_basic_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout.size(ofValue: info) / 4)
        let capacity = Int(count)
        let status = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: capacity) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        precondition(status == KERN_SUCCESS)
        return Double(info.resident_size) / mib
    }

    static func main() {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.accessory)
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: Delivery.market),
                              styleMask: .borderless, backing: .buffered, defer: false)
        let view = window.contentView!
        view.wantsLayer = true
        let parent = view.layer!, underlay = CALayer()
        parent.addSublayer(underlay)
        CATransaction.flush()
        let baseline = memory()
        guard let bundle = Bundle(path: CommandLine.arguments[1]) else { fatalError("Missing bundle") }
        let start = CACurrentMediaTime()
        guard let art = autoreleasepool(invoking: { DeliveryArt.load(from: bundle) }) else {
            fatalError("Missing resident artwork")
        }
        let decoded = CACurrentMediaTime()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let layer = ResidentLayer(art: art, defaults: nil)
        layer.place(in: parent, above: underlay)
        layer.start()
        CATransaction.commit()
        CATransaction.flush()
        let ready = CACurrentMediaTime()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.12))
        let active = memory()
        let images = [art.atlas, art.steps, art.hair, art.head, art.mask, art.bridgeMask, art.loaves, art.stair]
        let bytes = images.reduce(0) { $0 + $1.bytesPerRow * $1.height }
        print(String(format: "Image rows %.2f MiB. Decode %.0f ms. Total setup %.0f ms.",
                     Double(bytes) / mib, (decoded - start) * 1000, (ready - start) * 1000))
        print(String(format: "AppKit RSS %.2f MiB. Active %.2f MiB. Increase %.2f MiB.",
                     baseline, active, active - baseline))
        checkFrames(layer, art)
        layer.pause()
        CATransaction.flush()
        precondition(layer.stage.sublayers!.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
        precondition(layer.stage.mask?.animationKeys()?.isEmpty ?? true)
        precondition(!window.isVisible)
        print(String(format: "Zero animations at rest. Paused RSS %.2f MiB.", memory()))
    }
}
