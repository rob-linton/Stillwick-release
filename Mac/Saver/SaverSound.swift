import AppKit
import ScreenSaver

/// The full saver has its own opt-in, independent of the desktop app.
@MainActor
final class SaverSound: NSObject {
    private static var defaults: ScreenSaverDefaults? {
        // The module owns the setting, even inside a shared macOS host.
        // An isolated test copy has its own identifier and preferences.
        guard let module = Bundle(for: SaverSound.self).bundleIdentifier else { return nil }
        return ScreenSaverDefaults(forModuleWithName: module)
    }
    static var enabled: Bool { defaults?.bool(forKey: "sound") ?? false }

    private let checkbox = NSButton(checkboxWithTitle: "Play screen saver sounds", target: nil, action: nil)
    private lazy var panel = makePanel()

    var sheet: NSWindow {
        if !panel.isVisible {
            checkbox.state = Self.enabled ? .on : .off
            checkbox.isEnabled = Self.defaults != nil
        }
        return panel
    }

    private func makePanel() -> NSPanel {
        let window = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 360, height: 146),
                             styleMask: .titled, backing: .buffered, defer: true)
        window.title = "Stillwick"
        window.isReleasedWhenClosed = false
        checkbox.frame = NSRect(x: 20, y: 104, width: 320, height: 22)
        let note = NSTextField(wrappingLabelWithString:
            "Hear birds, water and quiet machinery across all displays. The settings preview stays silent.")
        note.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        note.textColor = .secondaryLabelColor
        note.frame = NSRect(x: 39, y: 60, width: 301, height: 42)
        let cancel = NSButton(title: "Cancel", target: self, action: #selector(cancelSheet))
        cancel.frame = NSRect(x: 157, y: 14, width: 94, height: 32)
        cancel.keyEquivalent = "\u{1b}"
        let ok = NSButton(title: "OK", target: self, action: #selector(save))
        ok.frame = NSRect(x: 252, y: 14, width: 94, height: 32)
        ok.keyEquivalent = "\r"
        for view in [checkbox, note, cancel, ok] { window.contentView?.addSubview(view) }
        return window
    }

    @objc private func save() {
        if let defaults = Self.defaults {
            defaults.set(checkbox.state == .on, forKey: "sound")
            defaults.synchronize()
        }
        panel.sheetParent?.endSheet(panel, returnCode: .OK)
    }

    @objc private func cancelSheet() {
        panel.sheetParent?.endSheet(panel, returnCode: .cancel)
    }
}
