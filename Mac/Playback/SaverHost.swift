import AppKit

/// WallpaperAgent can order fresh remote views while displaying the lock
/// screen, after the full saver has exited. A callback alone isn't demand.
/// Pin the original engine, or the original companion for an owner-verified
/// request. The latter must obtain an active lease before it can draw.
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
            if let engine = Self.engine { return { !engine.isTerminated } }
            guard let owner = NSRunningApplication.runningApplications(withBundleIdentifier: VillageRuntime.appID)
                .first(where: { !$0.isTerminated }) else { return nil }
            return { !owner.isTerminated }
        }
    }

    /// Retain the original application handle. Rechecking it adds no new
    /// timer or repeated process search to the host's frame callbacks.
    mutating func admitRemote(_ lookup: () -> (() -> Bool)?) -> Bool {
        if running == nil { running = lookup() }
        return running?() == true
    }
}
