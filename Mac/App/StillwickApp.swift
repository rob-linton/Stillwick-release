import AppKit

@main
@MainActor
struct StillwickApp {
    static func main() {
        let application = NSApplication.shared
        application.setActivationPolicy(.accessory)
        let delegate = VillageMenu()
        application.delegate = delegate
        withExtendedLifetime(delegate) { application.run() }
    }
}
