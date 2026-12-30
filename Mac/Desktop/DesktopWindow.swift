import AppKit
import CoreGraphics

/// The real wallpaper and all Finder interactions remain under macOS control.
@MainActor
final class DesktopWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    let scene = SkygardenView(frame: .zero)
    private enum Playback { case poster, held, silent, audible, failed }
    private var playback = Playback.poster
    var isPlaying: Bool { playback == .silent || playback == .audible }

    /// Keep a still pose only on a visible, resting desktop. Hidden views
    /// could otherwise show the same traveller twice when uncovered later.
    static func apply(_ windows: [DesktopWindow], visible: [DesktopWindow],
                      active: Bool, sound: Bool, retry: Bool = false) {
        var holding = [SkygardenView](), removing = [SkygardenView]()
        var starting = [DesktopWindow]()
        for window in windows {
            let previous = window.playback
            if !visible.contains(window) {
                if previous != .poster { removing.append(window.scene) }
                window.playback = .poster
            } else if !active {
                if window.isPlaying {
                    holding.append(window.scene)
                    window.playback = .held
                } else if previous == .failed { window.playback = .poster }
            } else {
                let next: Playback = sound && window.scene.panel == .market ? .audible : .silent
                guard previous != next, previous != .failed || retry else { continue }
                window.playback = next
                starting.append(window)
            }
        }
        VillageSession.shared.settle(holding: holding, removing: removing)
        for window in starting { window.scene.play(sound: window.playback == .audible) }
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
        window.scene.autoresizingMask = [.width, .height]
        window.scene.show(StreetPanel.panel(for: screen))
        window.scene.playbackFailed = { [weak window] in window?.playback = .failed }
        window.contentView = window.scene
        return window
    }
}
