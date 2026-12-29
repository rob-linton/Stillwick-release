import AppKit
import IOKit.ps

/// The first animation trial runs on external power. Still artwork remains
/// available on battery, under thermal pressure and with Reduce Motion.
@MainActor
enum PowerPolicy {
    static var permitsMotion: Bool { reason == nil }

    static var reason: String? {
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            return "Still • Reduce Motion"
        }
        let system = ProcessInfo.processInfo
        if system.isLowPowerModeEnabled { return "Still • Low Power Mode" }
        switch system.thermalState {
        case .nominal, .fair: break
        default: return "Still • Cooling down"
        }
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let source = IOPSGetProvidingPowerSourceType(snapshot)?.takeUnretainedValue()
        else { return "Still • Checking power" }
        return (source as String) == kIOPSACPowerValue ? nil : "Still • Connect power for motion"
    }
}
