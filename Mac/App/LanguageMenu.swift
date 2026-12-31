import AppKit

/// The planner switch remains the master control. Selecting a model never
/// initiates a download and never changes the system's power preferences.
@MainActor
final class LanguageMenu: NSObject {
    private let key = "languageMode"
    let item = NSMenuItem()
    private let choices = NSMenu()
    private var selection: LanguageMode {
        LanguageMode(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .automatic
    }

    override init() {
        super.init()
        choices.autoenablesItems = false
        item.title = "Local Language Model"
        item.submenu = choices
        for option in LanguageMode.allCases {
            let row = NSMenuItem(title: option.title, action: #selector(selectMode), keyEquivalent: "")
            row.target = self
            row.representedObject = option.rawValue
            choices.addItem(row)
        }
    }

    func restore() { VillageSession.shared.runtime.languageMode = selection }

    func refresh() {
        let selected = selection
        item.isEnabled = VillageSession.shared.runtime.localInvitations
        for (row, option) in zip(choices.items, LanguageMode.allCases) {
            row.state = selected == option ? .on : .off
            let model = LanguageModel.installed(option)
            row.title = option.title
            if option == .automatic { row.title += "   ·   " + (model?.name ?? "No compatible model") }
            row.isEnabled = model != nil || option == .automatic || option == .off
            row.toolTip = row.isEnabled ? nil : "Needs local MLX files and enough unified memory."
        }
    }

    @objc private func selectMode(_ sender: NSMenuItem) {
        guard let keyValue = sender.representedObject as? String,
              let mode = LanguageMode(rawValue: keyValue) else { return }
        UserDefaults.standard.set(mode.rawValue, forKey: key)
        restore()
        refresh()
    }
}
