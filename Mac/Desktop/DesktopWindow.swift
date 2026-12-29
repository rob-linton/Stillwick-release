import AppKit
import CoreGraphics

/// The real wallpaper and all Finder interactions remain under macOS control.
@MainActor
final class DesktopWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    let scene = SkygardenView(frame: .zero)
    private enum Playback { case paused, silent, audible }
    private var playback = Playback.paused
    var isPlaying: Bool { playback != .paused }

    func setPlayback(active: Bool, sound: Bool) {
        let audible = sound && scene.panel == .market
        let requested: Playback = active ? (audible ? .audible : .silent) : .paused
        guard playback != requested else { return }
        playback = requested
        if active { scene.play(sound: audible) } else { scene.pause() }
    }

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
        if Bundle.main.bundleIdentifier == "com.rob-linton.stillwick.desktop" {
            window.scene.walkDefaults = .standard
        }
        window.scene.autoresizingMask = [.width, .height]
        window.scene.show(StreetPanel.panel(for: screen))
        window.contentView = window.scene
        return window
    }
}
