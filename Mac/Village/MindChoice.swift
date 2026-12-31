/// Each appointment can have a different decision maker. Only their own
/// experience, household and wishes enter the personal part of the score.
enum MindChoice {
    struct Evaluation: Equatable {
        let actor: Int
        let other: Int?
        let aim: MindAim
        let trust, need, confidence: Double
        let motivation, experience, strategy, knowledgeCorrection, development: Double
        var total: Double { motivation + experience + strategy + knowledgeCorrection + development }
    }

    static func adjustment(_ menu: VillageDecision, _ choice: ForecastChoice, in state: VillageState) -> Double {
        assess(menu, choice, in: state).reduce(0) { $0 + $1.total }
    }

    /// Diagnostics preserve the distinction between a tea invitation and
    /// the independent evening call that may travel on the same reply.
    static func assess(_ menu: VillageDecision, _ choice: ForecastChoice,
                       in state: VillageState) -> [Evaluation] {
        opportunities(menu, choice, in: state).compactMap { action in
            guard let mind = state.minds.mind(action.actor),
                  let home = state.homes.account(for: action.actor) else { return nil }
            let reminder = state.outlook.bonus(for: action.actor, meeting: action.other, lineage: state.lineage)
            return evaluate(action, mind: mind, home: home, day: state.lineage.day,
                            reminder: reminder + MemoryConsolidation.adjustment(action, in: state)
                                + state.social.adjustment(action, in: state),
                            development: state.social.adaptive ? state.social.values(mind).preference(action) : 0)
        }
    }

    static func evaluate(_ action: Opportunity, mind: ResidentMind, home: HouseAccount,
                         day: Int, reminder: Double, development: Double = 0) -> Evaluation {
        let belief = action.other.flatMap { mind.belief(about: $0) }
        let view = Estimate(belief)
        let aim = action.aim
        let motivation = mind.motive(for: action, confidence: view.confidence)
        let practice = mind.practice.value(action, loneliness: mind.emotions.loneliness)
        let experience = practice + mind.recall(for: action) + view.preference(for: action) + reminder
        let strategy = mind.consider(action, home: home, day: day, view: view)

        // Replace only the private need term of these two linear models.
        // Eligibility, reserved food and collective outcome scoring continue
        // to use the real ledger. A need estimate is never a spending permit.
        var correction = 0.0
        if let observed = action.privateNeed {
            let weight = action.portion ? StoryWeights.coefficients[3] : GoalWeights.coefficients[2]
            correction = (view.need - observed) * weight
        }
        return Evaluation(actor: action.actor, other: action.other, aim: aim, trust: view.trust,
                          need: view.need, confidence: view.confidence, motivation: motivation,
                          experience: experience, strategy: strategy, knowledgeCorrection: correction,
                          development: development)
    }

    /// A surprising last encounter reduces certainty. With no evidence the
    /// resident expects even odds of cooperation and modest need for help.
    struct Estimate {
        let confidence, trust, need: Double

        init(_ belief: MindBelief?) {
            let error = Double(abs(belief?.error ?? 0)) / 100
            confidence = Double(belief?.confidence ?? 0) / 100 * (1 - 0.5 * error)
            trust = 0.5 + confidence * (Double(belief?.trust ?? 50) / 100 - 0.5)
            // The belief starts at 50. Merely meeting a neighbour can raise
            // confidence without supplying evidence that they lack food.
            let evidence = (Double(belief?.need ?? 50) - 50) / 100
            need = max(0, 0.25 + confidence * evidence)
        }

        func preference(for action: Opportunity) -> Double {
            guard action.other != nil else { return 0 }
            // Reliable partners matter most to joint projects. Rivalry
            // and unmet needs are different reasons to seek someone out.
            if action.rivalry { return 0.6 * (0.5 - trust) }
            if action.aim != .support { return 1.3 * (trust - 0.5) }
            let concern = action.privateNeed == nil ? 0.8 * (need - 0.25) : 0
            return 0.4 * (trust - 0.5) + concern
        }
    }
}
