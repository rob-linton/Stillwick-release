import AppKit

/// Built only when the user opens the companion menu. No clock, polling
/// observer or access to the writer's database from AppKit.
@MainActor
final class VillageCalendarMenu: NSObject {
    let item = NSMenuItem(title: "Village Calendar", action: nil, keyEquivalent: "")
    private let key = "familyCalendar"
    private var runtime: VillageRuntime { VillageSession.shared.runtime }

    func restorePreference() {
        guard let value = UserDefaults.standard.string(forKey: key),
              let pace = VillagePace(rawValue: value) else { return }
        runtime.setPace(pace)
    }

    @objc private func choose(_ sender: NSMenuItem) {
        guard let pace = sender.representedObject as? VillagePace, runtime.setPace(pace) else { return }
        UserDefaults.standard.set(pace.rawValue, forKey: key)
    }

    func refresh() {
        let menu = NSMenu()
        menu.autoenablesItems = false
        let life = runtime.state.life, village = life.lineage, day = village.day
        let season = ["Spring", "Summer", "Autumn", "Winter"][(day / 90) % 4]
        item.title = "\(season) \(day % 90 + 1), Year \(day / 360 + 1)  ·  \(village.people.count) residents"
        for pace in VillagePace.allCases {
            let duration = pace == .villageLife ? "12 min per day" : "12 min per season, plus milestone days"
            let row = menu.addItem(withTitle: "\(pace.rawValue)  ·  \(duration)",
                                   action: #selector(choose(_:)), keyEquivalent: "")
            row.representedObject = pace
            row.target = self
            row.state = pace == life.pace ? .on : .off
            row.isEnabled = !runtime.reserved
        }
        menu.addItem(.separator())
        let residents = NSMenu()
        for person in village.people {
            let trade = person.trade?.rawValue.capitalized ?? (person.age(on: day) < 18 ? "Child" : "Resident")
            let label = "\(person.name)  ·  \(person.age(on: day))  ·  \(trade)"
            let row = residents.addItem(withTitle: label, action: nil, keyEquivalent: "")
            let details = NSMenu()
            func detail(_ title: String) { details.addItem(withTitle: title, action: nil, keyEquivalent: "") }
            detail("Resident \(person.id + 1)  ·  Household \(person.home + 1)")
            if let id = person.partner { detail("Partner  ·  \(life.name(id))") }
            if let id = person.guardian { detail("In the care of \(life.name(id))") }
            for id in person.parents { detail("Parent  ·  \(life.name(id))") }
            for child in village.people where child.parents.contains(person.id) { detail("Child  ·  \(child.name)") }
            if let trade = person.studying {
                detail("Learning from the \(trade.rawValue)  ·  \(person.lessons) lessons")
            }
            if person.grievingUntil > day { detail("In mourning") }
            row.submenu = details
        }
        menu.addItem(withTitle: "Residents and Families", action: nil, keyEquivalent: "").submenu = residents
        if !life.recent.isEmpty {
            menu.addItem(.separator())
            for event in life.recent.suffix(8).reversed() {
                let text = "Year \(event.day / 360 + 1)  ·  \(life.summary(event))"
                menu.addItem(withTitle: text, action: nil, keyEquivalent: "").isEnabled = false
            }
        }
        item.submenu = menu
    }
}

private extension VillageLife {
    func name(_ id: Int) -> String {
        if let resident = lineage.person(id) { return resident.name }
        if let event = recent.last(where: { $0.subject == id }) {
            return Villager.name(id: id, appearance: event.appearance)
        }
        return "Resident \(id + 1)"
    }

    func summary(_ event: LifeEvent) -> String {
        let a = name(event.subject), b = event.other.map(name) ?? "the village"
        switch event.kind {
        case .birth: return "\(b) welcomed baby \(a)"
        case .adoption: return "\(b) adopted \(a)"
        case .wedding: return "\(a) and \(b) married"
        case .courtship: return "\(a) and \(b) began courting"
        case .lesson: return "\(a) studied with \(b)"
        case .retirement: return "\(a) retired"
        case .succession: return "\(a) became the new \(event.trade?.rawValue ?? "shopkeeper")"
        case .departure: return "\(a) left to travel"
        case .arrival: return "\(a) moved to Stillwick"
        case .death: return "\(a) died"
        case .funeral: return "The village remembered \(a)"
        case .inheritance: return "\(b) inherited \(a)’s keepsakes"
        }
    }
}
