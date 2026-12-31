import AppKit

@main
enum OverlayMenuTests {
    @MainActor
    static func main() {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let suite = "Stillwick.OverlayTests." + UUID().uuidString
        let settings = UserDefaults(suiteName: suite)!
        defer { settings.removePersistentDomain(forName: suite) }
        var results = [SaverOverlays]()
        let controls = VillageOverlayMenu(settings: settings) { results.append($0) }
        let menu = controls.item.submenu!
        let titles = ["Welcome Scroll", "Live Journal Banners", "Local AI Meter", "Banners on Every Display", "AI Meter on Every Display"]
        func verify(_ menu: NSMenu, _ expected: SaverOverlays) {
            precondition(results.last == expected)
            let values = [expected.welcome, expected.journal, expected.meter, expected.everyDisplay, expected.meterEveryDisplay]
            for (title, on) in zip(titles, values) {
                precondition(menu.item(withTitle: title)?.state == (on ? .on : .off))
            }
        }
        func click(_ title: String, _ expected: SaverOverlays) {
            let count = results.count
            menu.performActionForItem(at: menu.indexOfItem(withTitle: title))
            precondition(results.count == count + 1)
            verify(menu, expected)
        }
        controls.restorePreferences()
        precondition(results.count == 1)
        verify(menu, SaverOverlays())
        click(titles[3], SaverOverlays(everyDisplay: true))
        click(titles[0], SaverOverlays(welcome: false, everyDisplay: true))
        click(titles[2], SaverOverlays(welcome: false, meter: false, everyDisplay: true))
        click(titles[2], SaverOverlays(welcome: false, everyDisplay: true))
        click(titles[1], SaverOverlays(welcome: false, journal: false, everyDisplay: true))
        click(titles[4], SaverOverlays(welcome: false, journal: false, everyDisplay: true, meterEveryDisplay: true))
        let hidden = SaverOverlays(welcome: false, journal: false, meter: false, everyDisplay: true, meterEveryDisplay: true)
        click("Hide All Overlays", hidden)
        results.removeAll()
        let reopened = VillageOverlayMenu(settings: settings) { results.append($0) }
        reopened.restorePreferences()
        verify(reopened.item.submenu!, hidden)
        click("Show All Overlays", SaverOverlays(everyDisplay: true, meterEveryDisplay: true))
        click(titles[3], SaverOverlays(meterEveryDisplay: true))
        click(titles[2], SaverOverlays(meter: false, meterEveryDisplay: true))
        print("Saver menu checkmarks, independent toggles, display scope and preference restoration passed")
    }
}
