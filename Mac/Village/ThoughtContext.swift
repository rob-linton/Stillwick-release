/// A single viewpoint. Never read a candidate's private profile or use
/// the simulation's eligibility tests as knowledge of another household.
struct ThoughtContext {
    private(set) var lines = [String]()
    let evidence: [[Int]]

    init?(mind: ResidentMind, actions: [MindChoice.Opportunity], names: [Int: String],
         state: VillageState, previous: [ThoughtRecord]) {
        let actor = mind.person
        guard let who = names[actor], let resident = state.lineage.person(actor),
              actions.allSatisfy({ $0.actor == actor }) else { return nil }
        let traits = state.social.adapted(mind), mood = mind.emotions, values = mind.values
        let purpose = mind.intention
        let target = purpose.target.flatMap { names[$0] }.map { " (\($0))" } ?? ""
        let job = resident.trade.map { " (\($0.rawValue))" } ?? ""
        lines.append("Decide as \(who)\(job). Personal ratings run from 0 to 100.")
        lines.append("Generosity \(traits.generosity), curiosity \(traits.curiosity), sociability \(traits.sociability), caution \(traits.caution).")
        if state.social.adaptive {
            lines.append("Your values. " + state.social.values(mind).summary)
        } else {
            lines.append("Values family \(values.family), security \(values.security), friendship \(values.friendship), community \(values.community), mastery \(values.mastery).")
        }
        lines.append("Joy \(mood.joy), loneliness \(mood.loneliness), worry \(mood.worry), grief \(mood.grief), frustration \(mood.frustration), satisfaction \(mood.satisfaction).")
        lines.append("Goal: \(purpose.kind.title)\(target). Progress \(purpose.progress)%, stalled \(purpose.stalled) nights.")
        if let plan = ThoughtRecord.latest(for: actor, previous: previous, in: state) {
            // Reconstruct a reminder from typed data. Do not inject display
            // text from a saved record, or name a person outside this menu.
            let same = plan.partner.flatMap { names[$0] }.map { " (last choice involved \($0))" } ?? ""
            lines.append("Your earlier follow-up: \(plan.aim.title)\(same). Continue if it still fits.")
        }
        if let reminder = ReflectionReminder.line(for: mind, names: names, in: state) {
            lines.append(reminder)
        }
        if actions.contains(where: { $0.price > 0 || $0.portion || $0.aim == .provide }),
           let home = state.homes.account(for: actor) {
            lines.append("Your household has \(home.coins) coins, \(home.spare) spare portions, meal shortfall \(home.need).")
        }

        var seen = Set<Int>(), tried = Set<AmbitionKind>()
        for action in actions {
            if let project = action.project, tried.insert(project).inserted,
               let key = AmbitionKind.allCases.firstIndex(of: project),
               let result = mind.practice.crafts.first(where: { $0.key == key }) {
                lines.append("Your estimated success for \(project.rawValue) plans is \(Int(result.estimate * 100))%.")
            }
            if let site = action.site, let place = state.places.sites.first(where: { $0.id == site }),
               let result = mind.practice.sites.first(where: { $0.key == site }) {
                lines.append("Your estimated chance of company at the \(place.kind.title) is \(Int(result.estimate * 100))%.")
            }
            guard let id = action.other, seen.insert(id).inserted, let name = names[id] else { continue }
            let liking = state.lineage.affinity(actor, toward: id)
            if let person = state.lineage.person(id), resident.partner == id || resident.related(to: person) {
                lines.append("\(name) is \(resident.partner == id ? "your partner" : "family").")
            }
            if let belief = mind.belief(about: id) {
                lines.append("Your view of \(name): liking \(liking), trust \(belief.trust), estimated need \(belief.need), confidence \(belief.confidence).")
            } else if liking > 0 {
                lines.append("Your liking for \(name): \(liking).")
            }
        }
        if let index = state.outlook.contacts.firstIndex(where: { $0.person == actor }),
           let other = state.outlook.contacts[index].other, let name = names[other],
           state.outlook.bonus(for: actor, meeting: other, lineage: state.lineage) > 0 {
            lines.append("You may miss the chance to see \(name) today.")
        }

        let recall = ThoughtRecall(mind: mind, actions: actions, state: state)
        evidence = recall.evidence
        for memory in recall.selected {
            let other = memory.other.flatMap { names[$0] }.map { " (\($0))" } ?? ""
            let repetition = memory.count > 1 ? ", \(memory.count) times" : ""
            let aim = memory.purpose.map { " to \($0.rawValue)" } ?? ""
            let event: String
            if let site = memory.site, let place = state.places.sites.first(where: { $0.id == site }) {
                event = (memory.purpose == .create ? "Worked on " : "Visited ") + place.kind.title
            } else {
                event = memory.kind.title + other + aim
            }
            lines.append("Memory at tick \(memory.tick): \(event)\(repetition), confidence \(memory.confidence).")
        }
    }
}
