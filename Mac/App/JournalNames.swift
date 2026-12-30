import Foundation

extension LifeTrade {
    var journalName: String {
        switch self {
        case .fruit: return "fruit seller"
        case .post: return "post carrier"
        case .tea: return "tea keeper"
        case .smith: return "blacksmith"
        default: return rawValue
        }
    }
}

extension JournalBook {
    static func date(_ day: Int) -> String {
        "\(VillageSeason(day: day).title) \(day % 90 + 1), Year \(day / 360 + 1)"
    }

    func name(_ id: Int) -> String {
        people[id]?.name ?? "Resident \(id+1)"
    }

    func history(of id: Int) -> [LifeEvent] {
        entries.filter { $0.subject == id || $0.other == id || $0.witnesses.contains(id) }
    }

    func children(of id: Int) -> [Villager] {
        people.values.filter { $0.parents.contains(id) }.sorted { $0.birth < $1.birth }
    }

    /// Only show surviving ties. A meeting and a favour on the same date
    /// count once, even if both residents remember the exchange.
    func encounters(of id: Int) -> [(id: Int, dates: Int)] {
        let others: [(id: Int, dates: Int)] = state.lineage.bonds.compactMap { tie in
            guard tie.a == id || tie.b == id else { return nil }
            return (tie.a == id ? tie.b : tie.a, tie.dates)
        }
        return others.sorted { $0.dates == $1.dates ? $0.id < $1.id : $0.dates > $1.dates }
    }

    func role(of person: Villager) -> String {
        if state.lineage.person(person.id) == nil {
            let last = entries.first { $0.subject == person.id && ($0.kind == .death || $0.kind == .departure) }
            return last.map { ($0.kind == .death ? "Died" : "Left") + " in Year \($0.day/360+1)" } ?? "Archive"
        }
        let day = state.lineage.day
        let occupation = person.trade.flatMap { $0.isWork ? $0.journalName : nil } ?? person.stage(on: day).rawValue
        return "\(occupation.capitalized)  ·  \(person.age(on: day))"
    }

    func links(_ person: Villager) -> [(label: String, id: Int)] {
        var result: [(String,Int)] = []
        let current = state.lineage.person(person.id)
        if let partner = current?.partner { result.append(("Partner", partner)) }
        for wedding in entries where wedding.kind == .wedding && (wedding.subject == person.id || wedding.other == person.id) {
            let spouse = wedding.subject == person.id ? wedding.other : wedding.subject
            if let spouse, spouse != current?.partner { result.append(("Former partner", spouse)) }
        }
        if let guardian = current?.guardian, !person.parents.contains(guardian) {
            result.append(("Guardian", guardian))
        }
        result += person.parents.map { ("Parent",$0) }
        result += person.grandparents.map { ("Grandparent",$0) }
        result += person.greatGrandparents.map { ("Great-grandparent",$0) }
        result += children(of: person.id).map { ("Child",$0.id) }
        let younger = people.values.filter { $0.grandparents.contains(person.id) }.sorted { $0.id < $1.id }
        result += younger.map { ("Grandchild", $0.id) }
        let mentor = current?.mentor
        if let mentor { result.append(("Mentor",mentor)) }
        var teachers = Set<Int>()
        for event in entries where event.kind == .lesson && event.subject == person.id {
            if let teacher = event.other, teacher != mentor, teachers.insert(teacher).inserted {
                result.append(("Taught by", teacher))
            }
        }
        return result.filter { people[$0.1] != nil }
    }

    func story(_ event: LifeEvent) -> String {
        let a = name(event.subject), b = event.other.map(name) ?? "the village"
        let parents = ([b] + event.witnesses.map(name)).joined(separator: " and ")
        let craft = event.trade?.journalName ?? "shopkeeper"
        switch event.kind {
        case .birth: return "\(parents) welcomed baby \(a)."
        case .adoption: return "\(parents) adopted \(a)."
        case .courtship: return "\(a) and \(b) began courting."
        case .wedding: return "\(a) and \(b) married."
        case .lesson: return event.amount == 1
            ? "\(a) took a first lesson with \(b)."
            : "\(a) completed \(event.amount) lessons with \(b)."
        case .retirement: return "\(a) retired from work as the village \(craft)."
        case .succession: return "\(a) took over from \(b) as the village \(craft)."
        case .arrival: return "\(a) moved to Stillwick."
        case .departure: return "\(a) left Stillwick to travel."
        case .death: return "\(a) died."
        case .funeral: return "Neighbours gathered to remember \(a)."
        case .inheritance:
            return event.amount == 1 ? "\(b) inherited a keepsake from \(a)." :
                "\(b) inherited \(event.amount) keepsakes from \(a)."
        }
    }
}
