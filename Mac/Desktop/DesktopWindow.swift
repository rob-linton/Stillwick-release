import AppKit
import CoreGraphics

/// The real wallpaper and all Finder interactions remain under macOS control.
@MainActor
final class DesktopWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    let scene = SkygardenView(frame: .zero)

    static func make(on screen: NSScreen) -> DesktopWindow? {
        let background = Int(CGWindowLevelForKey(.desktopWindow))
        let icons = Int(CGWindowLevelForKey(.desktopIconWindow))
        guard background + 1 < icons else { return nil }

        let window = DesktopWindow(contentRect: screen.frame, styleMask: .borderless,
                                   backing: .buffered, defer: false)
        window.level = NSWindow.Level(rawValue: background + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.ignoresMouseEvents = true
        window.isExcludedFromWindowsMenu = true
        window.isReleasedWhenClosed = false
        window.hasShadow = false
        window.backgroundColor = .black
        window.scene.frame = NSRect(origin: .zero, size: screen.frame.size)
        window.scene.autoresizingMask = [.width, .height]
        window.contentView = window.scene
        return window
    }
}
