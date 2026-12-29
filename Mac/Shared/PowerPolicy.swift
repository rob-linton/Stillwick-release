import AppKit
import IOKit.ps

/// The first animation trial runs on external power. Still artwork remains
/// available on battery, under thermal pressure and with Reduce Motion.
@MainActor
enum PowerPolicy {
    enum Limit: String, CaseIterable {
        case reduceMotion = "Still • Reduce Motion"
        case lowPower = "Still • Low Power Mode"
        case thermal = "Still • Cooling down"
        case unknown = "Still • Checking power"
        case battery = "Still • Connect power for motion"
    }

    static var permitsMotion: Bool { limit == nil }
    static var reason: String? { limit?.rawValue }

    static var limit: Limit? {
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            return .reduceMotion
        }
        let system = ProcessInfo.processInfo
        if system.isLowPowerModeEnabled { return .lowPower }
        switch system.thermalState {
        case .nominal, .fair: break
        default: return .thermal
        }
        guard let snapshot = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let source = IOPSGetProvidingPowerSourceType(snapshot)?.takeUnretainedValue()
        else { return .unknown }
        return (source as String) == kIOPSACPowerValue ? nil : .battery
    }
}
