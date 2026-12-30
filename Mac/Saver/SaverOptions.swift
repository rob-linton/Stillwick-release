import AppKit
import ScreenSaver

/// Full saver preferences belong to the module, independently of the desktop.
@MainActor
final class SaverOptions: NSObject {
    private static var defaults: ScreenSaverDefaults? {
        // The module owns the setting, even inside a shared macOS host.
        // An isolated test copy has its own identifier and preferences.
        guard let module = Bundle(for: SaverOptions.self).bundleIdentifier else { return nil }
        return ScreenSaverDefaults(forModuleWithName: module)
    }
    static var playSounds: Bool { defaults?.bool(forKey: "sound") ?? false }
    static var showJournal: Bool { defaults?.object(forKey: "liveJournal") as? Bool ?? true }

    private let sound = NSButton(checkboxWithTitle: "Play screen saver sounds", target: nil, action: nil)
    private let journal = NSButton(checkboxWithTitle: "Show live journal entries", target: nil, action: nil)
    private lazy var panel = makePanel()

    var sheet: NSWindow {
        if !panel.isVisible {
            sound.state = Self.playSounds ? .on : .off
            journal.state = Self.showJournal ? .on : .off
            sound.isEnabled = Self.defaults != nil
            journal.isEnabled = sound.isEnabled
        }
        return panel
    }

    private func makePanel() -> NSPanel {
        let window = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 360, height: 220),
                             styleMask: .titled, backing: .buffered, defer: true)
        window.title = "Stillwick"
        window.isReleasedWhenClosed = false
        sound.frame = NSRect(x: 20, y: 178, width: 320, height: 22)
        let note = NSTextField(wrappingLabelWithString:
            "Hear birds, water and quiet machinery across all displays. The settings preview stays silent.")
        note.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        note.textColor = .secondaryLabelColor
        note.frame = NSRect(x: 39, y: 134, width: 301, height: 42)
        journal.frame = NSRect(x: 20, y: 104, width: 320, height: 22)
        let detail = NSTextField(wrappingLabelWithString:
            "A short entry appears on one display as village life unfolds, then fades away.")
        detail.font = note.font
        detail.textColor = note.textColor
        detail.frame = NSRect(x: 39, y: 60, width: 301, height: 42)
        let cancel = NSButton(title: "Cancel", target: self, action: #selector(cancelSheet))
        cancel.frame = NSRect(x: 157, y: 14, width: 94, height: 32)
        cancel.keyEquivalent = "\u{1b}"
        let ok = NSButton(title: "OK", target: self, action: #selector(save))
        ok.frame = NSRect(x: 252, y: 14, width: 94, height: 32)
        ok.keyEquivalent = "\r"
        for view in [sound, note, journal, detail, cancel, ok] { window.contentView?.addSubview(view) }
        return window
    }

    @objc private func save() {
        if let defaults = Self.defaults {
            defaults.set(sound.state == .on, forKey: "sound")
            defaults.set(journal.state == .on, forKey: "liveJournal")
            defaults.synchronize()
        }
        panel.sheetParent?.endSheet(panel, returnCode: .OK)
    }

    @objc private func cancelSheet() {
        panel.sheetParent?.endSheet(panel, returnCode: .cancel)
    }
}
