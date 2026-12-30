import AppKit
import IOKit.ps

/// Independent blocks avoid waking on a display change while the session is locked.
@MainActor
final class DesktopEvents: NSObject {
    private enum Block { case computer, display, session, saver, lock }
    private var blocks = Set<Block>()
    var awake: Bool { blocks.isEmpty }
    private static let powerChanged = Notification.Name("StillwickPowerSourceChanged")
    private var powerSource: CFRunLoopSource?
    var observesPower: Bool { powerSource.map(CFRunLoopSourceIsValid) ?? false }

    // Distributed events are extra stop hints. A resume still needs visible
    // wallpaper, current foreground and input checks and healthy power.
    private static let saverOn = Notification.Name("com.apple.screensaver.didstart")
    private static let saverOff = Notification.Name("com.apple.screensaver.didstop")
    private static let locked = Notification.Name("com.apple.screenIsLocked")
    private static let unlocked = Notification.Name("com.apple.screenIsUnlocked")

    var changed: ((_ rebuild: Bool, _ resetIdle: Bool) -> Void)?
    var fullSaverChanged: ((Bool) -> Void)?

    override init() {
        super.init()
        let action = #selector(received(_:))
        for name in [
            // The saver can finish after the OS has already announced
            // dismissal. Recheck eligibility when the agent releases it.
            ScenePublisher.reservationChanged,
            NSApplication.didChangeScreenParametersNotification,
            NSWindow.didChangeOcclusionStateNotification,
            ProcessInfo.thermalStateDidChangeNotification,
            .NSProcessInfoPowerStateDidChange, Self.powerChanged, PowerPolicy.memoryChanged
        ] {
            NotificationCenter.default.addObserver(self, selector: action, name: name, object: nil)
        }
        for name in [
            NSWorkspace.willSleepNotification, NSWorkspace.didWakeNotification,
            NSWorkspace.screensDidSleepNotification, NSWorkspace.screensDidWakeNotification,
            NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.sessionDidBecomeActiveNotification,
            NSWorkspace.didActivateApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification,
            NSWorkspace.accessibilityDisplayOptionsDidChangeNotification
        ] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: action, name: name, object: nil)
        }
        for name in [Self.saverOn, Self.saverOff, Self.locked, Self.unlocked] {
            DistributedNotificationCenter.default().addObserver(
                self, selector: action, name: name, object: nil, suspensionBehavior: .deliverImmediately
            )
        }
        // Only AC ↔ battery/UPS transitions matter, not charge estimates.
        powerSource = IOPSCreateLimitedPowerNotification({ _ in
            NotificationCenter.default.post(name: DesktopEvents.powerChanged, object: nil)
        }, nil)?.takeRetainedValue()
        if let powerSource { CFRunLoopAddSource(CFRunLoopGetMain(), powerSource, .commonModes) }
    }

    func stop() {
        fullSaverChanged = nil
        changed = nil
        if let powerSource { CFRunLoopSourceInvalidate(powerSource) }
        powerSource = nil
        NotificationCenter.default.removeObserver(self)
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        DistributedNotificationCenter.default().removeObserver(self)
    }

    @objc private nonisolated func received(_ notification: Notification) {
        let name = notification.name
        // Thermal notifications can arrive off the main thread. Also avoid
        // re-entering AppKit in the middle of a window ordering notification.
        DispatchQueue.main.async { [weak self] in self?.update(name) }
    }

    func update(_ name: Notification.Name) {
        let wasAwake = awake
        switch name {
        case NSWorkspace.willSleepNotification: blocks.insert(.computer)
        case NSWorkspace.didWakeNotification: blocks.remove(.computer)
        case NSWorkspace.screensDidSleepNotification: blocks.insert(.display)
        case NSWorkspace.screensDidWakeNotification: blocks.remove(.display)
        case NSWorkspace.sessionDidResignActiveNotification: blocks.insert(.session)
        case NSWorkspace.sessionDidBecomeActiveNotification: blocks.remove(.session)
        case Self.saverOn:
            blocks.insert(.saver)
            fullSaverChanged?(true)
        case Self.saverOff:
            blocks.remove(.saver)
            fullSaverChanged?(false)
        case Self.locked: blocks.insert(.lock)
        case Self.unlocked:
            // Unlock can be the only dismissal delivered after a hot corner.
            blocks.subtract([.lock, .saver])
        default: break
        }
        if name == Self.unlocked || name == NSWorkspace.willSleepNotification ||
            name == NSWorkspace.screensDidSleepNotification || name == NSWorkspace.sessionDidResignActiveNotification {
            fullSaverChanged?(false)
        }
        let rebuild = name == NSApplication.didChangeScreenParametersNotification
        changed?(rebuild, rebuild || wasAwake != awake || name == ScenePublisher.reservationChanged)
    }
}
