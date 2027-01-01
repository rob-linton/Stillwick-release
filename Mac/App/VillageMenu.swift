import AppKit

/// A menu bar control keeps the drawing free of controls and mouse handling.
@MainActor
final class VillageMenu: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let desktop = DesktopController()
    private let settings = UserDefaults.standard
    private var status: NSStatusItem?
    private let menu = NSMenu()
    private let state = NSMenuItem()
    private let background = NSMenuItem()
    private let continuous = NSMenuItem()
    private let sound = NSMenuItem()
    private let language = LanguageMenu()
    private let calendar = VillageCalendarMenu()
    private let overlays = VillageOverlayMenu { VillageSession.shared.runtime.saverOverlays = $0 }
    private let journal = JournalWindow()
    private let invitations = NSMenuItem()
    private let trial = NSMenuItem()

    func applicationDidFinishLaunching(_ notification: Notification) {
        settings.register(defaults: ["localInvitations": true])
        VillageSession.shared.runtime.localInvitations = settings.bool(forKey: "localInvitations")
        language.restore()
        overlays.restorePreferences()
        VillageSession.shared.runtime.activate()
        journal.connect = { receive in
            let owner = VillageSession.shared.runtime
            owner.liveJournal = receive?.entries
            owner.performanceChanged = nil
            if let receive, owner.failure == nil {
                receive.entries(owner.state.bulletins, owner.state.lineage.day)
                receive.performance(owner.performance)
                receive.reflections(JournalLiveLine.reflections(owner.state))
                var last = owner.state.reflections.last?.tick
                var commitment = owner.state.social.events.last
                var proposal = owner.state.collective.events.last
                var council = owner.state.council.events.last
                var inquiry = owner.state.council.inquiries?.events.last
                var study = owner.state.council.research?.events.last
                var views = owner.state.council.outlook?.changes.last?.tick
                var learning = owner.state.social.learning.history.last
                owner.performanceChanged = { [weak owner] sample in
                    receive.performance(sample)
                    guard let owner, last != owner.state.reflections.last?.tick ||
                            commitment != owner.state.social.events.last ||
                            proposal != owner.state.collective.events.last ||
                            council != owner.state.council.events.last ||
                            inquiry != owner.state.council.inquiries?.events.last ||
                            study != owner.state.council.research?.events.last ||
                            views != owner.state.council.outlook?.changes.last?.tick ||
                            learning != owner.state.social.learning.history.last else { return }
                    last = owner.state.reflections.last?.tick
                    commitment = owner.state.social.events.last
                    proposal = owner.state.collective.events.last
                    council = owner.state.council.events.last
                    inquiry = owner.state.council.inquiries?.events.last
                    study = owner.state.council.research?.events.last
                    views = owner.state.council.outlook?.changes.last?.tick
                    learning = owner.state.social.learning.history.last
                    receive.reflections(JournalLiveLine.reflections(owner.state))
                }
            }
        }
        calendar.restorePreference()
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        status = item
        item.button?.image = NSImage(systemSymbolName: "leaf.fill", accessibilityDescription: "Stillwick")
        item.button?.toolTip = "Stillwick • Skygarden"
        configureMenu()
        item.menu = menu
        desktop.soundEnabled = settings.bool(forKey: "sound")
        desktop.animateWhileWorking = settings.bool(forKey: "animateWhileWorking")
        desktop.enabled = settings.bool(forKey: "desktop")
        if !desktop.enabled { showMenu() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMenu()
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        desktop.stop()
        VillageSession.shared.runtime.close()
    }

    private func showMenu() {
        DispatchQueue.main.async { [weak self] in self?.status?.button?.performClick(nil) }
    }

    private func configureMenu() {
        menu.delegate = self
        menu.autoenablesItems = false
        let heading = NSMenuItem()
        heading.title = "Stillwick   /   Skygarden"
        heading.isEnabled = false
        state.isEnabled = false
        menu.addItem(heading)
        menu.addItem(state)
        menu.addItem(.separator())
        add(background, "Show Desktop Background", #selector(toggleDesktop))
        add(continuous, "Animate While I Work", #selector(toggleContinuous))
        continuous.toolTip = "Play on visible desktops while plugged in. Turn off to wait for 60 idle seconds in Finder."
        add(trial, "Try Motion for 30 Seconds", #selector(preview))
        add(sound, "Desktop Sounds", #selector(toggleSound))
        menu.addItem(calendar.item)
        add(NSMenuItem(), "Village Journal…", #selector(showJournal))
        add(invitations, "On-Device AI for Plans, Visits and Mutual Aid", #selector(toggleInvitations))
        menu.addItem(language.item)
        invitations.toolTip = "Use memories to guide plans, gifts, tea invitations and visits when the Mac is idle. Turn off to use village rules."
        menu.addItem(.separator())
        menu.addItem(overlays.item)
        add(NSMenuItem(), "Install Screen Saver…", #selector(openSaver))
        menu.addItem(.separator())
        add(NSMenuItem(), "Quit Stillwick", #selector(quit), key: "q")
    }

    private func add(_ item: NSMenuItem, _ label: String, _ action: Selector, key: String = "") {
        item.title = label
        item.target = self
        item.action = action
        item.keyEquivalent = key
        menu.addItem(item)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        let restriction = VillageSession.shared.runtime.failure ?? PowerPolicy.reason
        language.refresh()
        calendar.refresh()
        state.title = restriction ?? desktop.summary
        background.state = desktop.enabled ? .on : .off
        continuous.state = desktop.animateWhileWorking ? .on : .off
        sound.state = desktop.soundEnabled ? .on : .off
        invitations.state = VillageSession.shared.runtime.localInvitations ? .on : .off
        trial.isEnabled = restriction == nil
    }

    @objc private func toggleInvitations() {
        let runtime = VillageSession.shared.runtime
        runtime.localInvitations.toggle()
        settings.set(runtime.localInvitations, forKey: "localInvitations")
    }

    @objc private func showJournal() {
        journal.show {
            let runtime = VillageSession.shared.runtime
            guard runtime.failure == nil else { return nil }
            return .init(state: runtime.state, archive: runtime.archive, aiEnabled: runtime.localInvitations,
                         performance: runtime.performance)
        }
    }

    @objc private func toggleDesktop() {
        desktop.enabled.toggle()
        settings.set(desktop.enabled, forKey: "desktop")
    }

    @objc private func toggleContinuous() {
        desktop.animateWhileWorking.toggle()
        settings.set(desktop.animateWhileWorking, forKey: "animateWhileWorking")
        if desktop.animateWhileWorking && !desktop.enabled { toggleDesktop() }
    }

    @objc private func preview() {
        desktop.preview()
        settings.set(desktop.enabled, forKey: "desktop")
    }

    @objc private func toggleSound() {
        desktop.soundEnabled.toggle()
        settings.set(desktop.soundEnabled, forKey: "sound")
    }

    @objc private func openSaver() {
        // macOS owns installation, selection and authentication.
        let saver = Bundle.main.bundleURL.deletingLastPathComponent()
            .appendingPathComponent("Stillwick.saver")
        if FileManager.default.fileExists(atPath: saver.path), NSWorkspace.shared.open(saver) {
            return
        }
        let alert = NSAlert()
        alert.messageText = "Open Stillwick.saver from the build folder"
        alert.informativeText = "The screen saver and desktop can run separately. Double-click Stillwick.saver in Finder to open the macOS installer."
        alert.runModal()
    }

    @objc private func quit() { NSApplication.shared.terminate(nil) }
}
