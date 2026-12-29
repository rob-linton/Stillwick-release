import AppKit

/// WallpaperAgent can order fresh remote views while displaying the lock
/// screen, after the full saver has exited. A callback alone isn't demand.
/// Bind to the first full saver for this start, never to its replacement.
@MainActor
struct SaverHost {
    static let remote = Bundle.main.bundleIdentifier == "com.apple.ScreenSaver.Engine.legacyScreenSaver"
    static let identifier = "com.apple.ScreenSaver.Engine"

    static var engine: NSRunningApplication? {
        NSRunningApplication.runningApplications(withBundleIdentifier: identifier).first {
            !$0.isTerminated && $0.bundleURL?.path == "/System/Library/CoreServices/ScreenSaverEngine.app"
        }
    }

    private var running: (() -> Bool)?

    mutating func admit() -> Bool {
        guard Self.remote else { return true }
        return admitRemote {
            guard let engine = Self.engine else { return nil }
            return { !engine.isTerminated }
        }
    }

    /// Retain the original application handle. Rechecking it adds no new
    /// timer or repeated process search to the host's frame callbacks.
    mutating func admitRemote(_ lookup: () -> (() -> Bool)?) -> Bool {
        if running == nil { running = lookup() }
        return running?() == true
    }
}
