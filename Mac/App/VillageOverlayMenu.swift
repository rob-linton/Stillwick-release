import AppKit

/// The companion supplies these preferences when the next full saver starts.
/// Turning off the meter leaves local decisions and the Live page alone.
@MainActor
final class VillageOverlayMenu: NSObject {
    let item = NSMenuItem(title: "Screen Saver Overlays", action: nil, keyEquivalent: "")
    private let settings: UserDefaults
    private let publish: (SaverOverlays) -> Void
    private var choices = SaverOverlays()
    private let fields: [(title: String, key: String, path: WritableKeyPath<SaverOverlays, Bool>, hint: String)] = [
        ("Welcome Scroll", "saverWelcomeScroll", \.welcome, "Show the introduction on the leftmost street."),
        ("Live Journal Banners", "saverJournalBanners", \.journal, "Keep the latest journal entry beneath the AI meter."),
        ("Local AI Meter", "saverAIMeter", \.meter, "Show local AI performance without changing how villagers make decisions."),
        ("Banners on Every Display", "saverEveryDisplay", \.everyDisplay, "Repeat journal banners on other streets."),
        ("AI Meter on Every Display", "saverMeterEveryDisplay", \.meterEveryDisplay, "Show the same AI readings on each street without starting another model.")
    ]

    init(settings: UserDefaults = .standard, publish: @escaping (SaverOverlays) -> Void) {
        self.settings = settings
        self.publish = publish
        super.init()
        item.toolTip = "Choose what appears the next time the screen saver starts."
        let menu = NSMenu()
        menu.autoenablesItems = false
        for (index, field) in fields.enumerated() {
            if field.path == \.everyDisplay { menu.addItem(.separator()) }
            let row = menu.addItem(withTitle: field.title, action: #selector(toggle(_:)), keyEquivalent: "")
            row.target = self
            row.tag = index
            row.toolTip = field.hint
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Hide All Overlays", action: #selector(toggleAll), keyEquivalent: "").target = self
        item.submenu = menu
    }

    func restorePreferences() {
        choices = SaverOverlays()
        for field in fields {
            if let saved = settings.object(forKey: field.key) as? Bool {
                choices[keyPath: field.path] = saved
            }
        }
        refresh()
    }

    private var visible: Bool { choices.welcome || choices.journal || choices.meter }

    private func refresh() {
        for row in item.submenu?.items ?? [] where row.action == #selector(toggle(_:)) {
            row.state = choices[keyPath: fields[row.tag].path] ? .on : .off
        }
        item.submenu?.items.last?.title = visible ? "Hide All Overlays" : "Show All Overlays"
        publish(choices)
    }

    @objc private func toggle(_ sender: NSMenuItem) {
        let field = fields[sender.tag]
        choices[keyPath: field.path].toggle()
        settings.set(choices[keyPath: field.path], forKey: field.key)
        refresh()
    }

    @objc private func toggleAll() {
        let show = !visible
        for field in fields where field.path != \.everyDisplay && field.path != \.meterEveryDisplay {
            choices[keyPath: field.path] = show
            settings.set(show, forKey: field.key)
        }
        refresh()
    }
}
