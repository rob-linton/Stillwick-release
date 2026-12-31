/// Build a private viewpoint from typed, settled facts. Another person's
/// private thoughts and any model-generated sentences are excluded.
enum ResidentContext {
    static func describe(_ person: Villager, mind: ResidentMind, issue: CognitionIssue,
                         in state: VillageState) -> String {
        let role = person.trade?.rawValue ?? person.stage(on: state.lineage.day).rawValue
        let aim = mind.intention, mood = mind.emotions, traits = state.social.adapted(mind)
        var lines = [
            "Think as \(person.name), \(role). \(issue.kind.title). Choose a preference for future opportunities.",
            "Ratings 0–100. Generosity \(traits.generosity), caution \(traits.caution), curiosity \(traits.curiosity).",
            "Loneliness \(mood.loneliness), grief \(mood.grief), worry \(mood.worry), frustration \(mood.frustration).",
            "Your current goal is to \(aim.kind.title.lowercased()), \(aim.progress)% complete, stalled \(aim.stalled) nights."
        ]
        if state.social.adaptive {
            lines.append("Your values, 0–100. " + state.social.values(mind).summary)
            if let event = state.social.learning.history.last(where: { $0.actor == mind.person }) {
                lines.append("Your last change. \(event.reason.title). \(event.quality.title) \(event.before) to \(event.after).")
            }
            if let motion = issue.council {
                lines.append(motion.briefing(in: state.council))
                lines.append("Decide independently. Consider who bears the cost, other views and what earlier trials showed. You can disagree or wait.")
            }
            if let project = issue.civic { lines.append(project.brief(in: state)) }
            if let negotiation = issue.negotiation { lines.append(negotiation.context) }
        }
        if let home = state.homes.account(for: mind.person) {
            lines.append("Your household has \(home.coins) coins, \(home.spare) spare portions and a meal shortfall of \(home.need).")
        }
        if let id = issue.partner, let other = state.lineage.person(id) {
            lines.append("The other person is \(other.name).")
            if state.social.adaptive {
                let estimate = state.social.inference(mind.person, about: id, at: state.elapsed)
                lines.append("Your present affinity \(estimate.affinity), caution \(estimate.caution), willingness to reconcile \(estimate.repair).")
            }
            if let belief = mind.belief(about: id) {
                lines.append("You estimate trust \(belief.trust), need \(belief.need), confidence \(belief.confidence).")
            }
            if let signal = issue.signal {
                lines.append("Their preference is to \(signal.phrase). Decide your own response.")
            }
        }
        if let mark = issue.evidence, let memory = mind.memories.first(where: {
            CognitionEvidence($0) == mark && (issue.partner == nil || issue.partner == $0.other)
        }) {
            lines.append("You recall “\(memory.kind.title)”, seen \(memory.count) time(s), confidence \(memory.confidence).")
        }
        if let last = state.reflections.last(where: {
            $0.actor == person.id && ($0.partner == nil || $0.partner == issue.partner)
        }), state.neighbourhood.revision - last.tick / NeighbourShift.midpoint <
            CognitionRecord.horizon / NeighbourShift.midpoint {
            lines.append("You previously chose to \(last.stance.phrase) and then \(last.aim.title.lowercased()).")
        }
        lines += state.social.context(for: mind.person, partner: issue.partner, in: state)
        if let plan = ThoughtRecord.latest(for: person.id, previous: state.thoughts, in: state) {
            lines.append("You wanted to \(plan.aim.title.lowercased()) after a booked plan.")
        }
        return lines.joined(separator: "\n")
    }
}
