import CoreGraphics
import Foundation

/// Ask Quartz for a duration only. No event tap, key data or pointer locations.
@MainActor
enum InputAge {
    /// Sampled after elapsed was read. A click that launched the saver is
    /// already older than the session. Even input during startup dismisses it.
    static func permitsSaver(elapsed: TimeInterval, idle: TimeInterval) -> Bool {
        elapsed.isFinite && elapsed >= 0 && idle.isFinite && idle >= elapsed
    }

    private static let individualEvents: [CGEventType] = [
        .keyDown, .keyUp, .flagsChanged, .scrollWheel, .mouseMoved,
        .leftMouseDown, .leftMouseUp, .leftMouseDragged,
        .rightMouseDown, .rightMouseUp, .rightMouseDragged,
        .otherMouseDown, .otherMouseUp, .otherMouseDragged
    ]

    static var seconds: TimeInterval {
        // kCGAnyInputEventType is the all-bits-set Quartz event token.
        if let anyInput = CGEventType(rawValue: UInt32.max) {
            let age = elapsed(since: anyInput)
            if age.isFinite && age >= 0 { return age }
        }

        // Some SDKs may omit the special token from the imported enum.
        var youngest = TimeInterval.infinity
        for event in individualEvents {
            let age = elapsed(since: event)
            guard age.isFinite && age >= 0 else { return 0 }
            youngest = min(youngest, age)
        }
        return youngest.isFinite ? youngest : 0
    }

    private static func elapsed(since event: CGEventType) -> TimeInterval {
        CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: event)
    }
}
