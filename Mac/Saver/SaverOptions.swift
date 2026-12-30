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
    static var everyDisplay: Bool { defaults?.object(forKey: "journalEveryDisplay") as? Bool ?? false }

    private let sound = NSButton(checkboxWithTitle: "Play screen saver sounds", target: nil, action: nil)
    private let journal = NSButton(checkboxWithTitle: "Show journal when the companion is closed", target: nil, action: nil)
    private let every = NSButton(checkboxWithTitle: "Banners on every display", target: nil, action: nil)
    private lazy var panel = makePanel()

    var sheet: NSWindow {
        if !panel.isVisible {
            sound.state = Self.playSounds ? .on : .off
            journal.state = Self.showJournal ? .on : .off
            every.state = Self.everyDisplay ? .on : .off
            sound.isEnabled = Self.defaults != nil
            journal.isEnabled = sound.isEnabled
            updateAvailability()
        }
        return panel
    }

    private func makePanel() -> NSPanel {
        let window = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 360, height: 248),
                             styleMask: .titled, backing: .buffered, defer: true)
        window.title = "Stillwick"
        window.isReleasedWhenClosed = false
        sound.frame = NSRect(x: 20, y: 206, width: 320, height: 22)
        let note = NSTextField(wrappingLabelWithString:
            "Hear birds, water and quiet machinery across all displays. The settings preview stays silent.")
        note.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        note.textColor = .secondaryLabelColor
        note.frame = NSRect(x: 39, y: 162, width: 301, height: 42)
        journal.frame = NSRect(x: 20, y: 132, width: 320, height: 22)
        journal.target = self
        journal.action = #selector(updateAvailability)
        every.frame = NSRect(x: 39, y: 60, width: 301, height: 22)
        let detail = NSTextField(wrappingLabelWithString:
            "When Stillwick is open, use the leaf menu’s Screen Saver Overlays controls instead.")
        detail.font = note.font
        detail.textColor = note.textColor
        detail.frame = NSRect(x: 39, y: 88, width: 301, height: 42)
        let cancel = NSButton(title: "Cancel", target: self, action: #selector(cancelSheet))
        cancel.frame = NSRect(x: 157, y: 14, width: 94, height: 32)
        cancel.keyEquivalent = "\u{1b}"
        let ok = NSButton(title: "OK", target: self, action: #selector(save))
        ok.frame = NSRect(x: 252, y: 14, width: 94, height: 32)
        ok.keyEquivalent = "\r"
        for view in [sound, note, journal, detail, every, cancel, ok] { window.contentView?.addSubview(view) }
        return window
    }

    @objc private func updateAvailability() {
        every.isEnabled = journal.isEnabled && journal.state == .on
    }

    @objc private func save() {
        if let defaults = Self.defaults {
            defaults.set(sound.state == .on, forKey: "sound")
            defaults.set(journal.state == .on, forKey: "liveJournal")
            defaults.set(every.state == .on, forKey: "journalEveryDisplay")
            defaults.synchronize()
        }
        panel.sheetParent?.endSheet(panel, returnCode: .OK)
    }

    @objc private func cancelSheet() {
        panel.sheetParent?.endSheet(panel, returnCode: .cancel)
    }
}
