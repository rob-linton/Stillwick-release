/// Accumulate transitions before the production ledger evicts older rows.
/// No names, private beliefs or generated lines appear in the report.
struct SocietyMeasures: Codable, Equatable {
    var transitions = [String: Int]()
    var messages = 0, relayedMessages = 0
    var totalConfidence = 0, totalDelayTicks = 0
    var links = 0, totalTrust = 0, totalReliability = 0
    var activeGoals = [String: Int](), completedGoals = [String: Int]()
    var statusAtEnd = [String: Int]()

    mutating func observe(_ state: VillageState) throws {
        for event in state.social.events.reversed() {
            guard event.tick == state.elapsed else { break }
            transitions[event.status.rawValue, default: 0] += 1
            if event.status == .kept {
                guard let story = state.stories.history.last, story.tick == event.tick, story.kind == event.kind,
                      story.cast == [event.actor, event.partner] else {
                    throw StudyFailure("No matching story for the kept commitment at tick \(event.tick).")
                }
            }
        }
        for plan in state.social.plans where plan.progress == 100 && plan.last == state.elapsed {
            completedGoals[plan.horizon.rawValue, default: 0] += 1
        }
        for fact in state.social.knowledge where fact.tick == state.elapsed {
            messages += 1
            if fact.source != fact.witness { relayedMessages += 1 }
            totalConfidence += fact.confidence
            totalDelayTicks += fact.tick - fact.origin
        }
    }

    mutating func finish(_ state: VillageState) throws {
        for link in state.social.relationships {
            links += 1
            totalTrust += link.trust
            totalReliability += link.reliability
        }
        for plan in state.social.plans where plan.progress < 100 {
            activeGoals[plan.horizon.rawValue, default: 0] += 1
        }
        for agreement in state.social.commitments {
            statusAtEnd[agreement.status.rawValue, default: 0] += 1
        }
        let terminal = CommitmentStatus.allCases.filter { !$0.open }
        let closed = terminal.reduce(0) { $0 + transitions[$1.rawValue, default: 0] }
        let open = state.social.commitments.filter { $0.status.open }.count
        guard closed + open == transitions["proposed", default: 0] else {
            throw StudyFailure("Commitments did not balance at tick \(state.elapsed) for seed \(state.seed).")
        }
    }
}
