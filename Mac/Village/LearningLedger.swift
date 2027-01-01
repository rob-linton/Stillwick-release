/// One profile per living identity. Only actual changes to whole ratings
/// enter the journal. Profiles also retain evidence between those changes.
struct LearningLedger: Codable, Equatable {
    static let limit = 64
    private(set) var profiles = [PersonalityDevelopment]()
    var history = [LearningEvent]()
    private(set) var settled = 0

    func valid(in state: VillageState) -> Bool {
        let ids = 0..<state.lineage.nextID
        guard (0...state.elapsed).contains(settled), settled.isMultiple(of: SocialLedger.half),
              history.count <= Self.limit, profiles.count <= state.minds.residents.count,
              Set(profiles.map(\.actor)).count == profiles.count,
              profiles.allSatisfy({ profile in
                  guard let mind = state.minds.mind(profile.actor) else { return false }
                  return profile.valid(mind)
              }) else { return false }
        var previous = 0
        for event in history {
            guard ids.contains(event.actor), event.partner.map(ids.contains) != false,
                  event.actor != event.partner, (event.partner != nil) == event.reason.needsPartner,
                  event.tick >= previous, event.tick > 0, event.tick <= settled,
                  event.tick.isMultiple(of: SocialLedger.half), event.reason.quality == event.quality,
                  (0...100).contains(event.before), (0...100).contains(event.after),
                  abs(event.before - event.after) == 1,
                  event.reason == .loss || (event.reason == .plenty) == (event.after < event.before)
            else { return false }
            previous = event.tick
        }
        return true
    }

    mutating func begin(_ tick: Int, roster: Lineage) -> Bool {
        guard tick > settled, tick.isMultiple(of: SocialLedger.half) else { return false }
        settled = tick
        let date = VillageDate(ticks: tick)
        if date.hour == 0 && date.minute == 0 {
            profiles.removeAll { roster.person($0.actor) == nil }
        }
        return true
    }

    mutating func record(_ reason: LearningReason, for mind: ResidentMind, with partner: Int?,
                         growing: Bool) {
        guard (partner != nil) == reason.needsPartner, partner != mind.person else { return }
        let i = profiles.firstIndex { $0.actor == mind.person } ?? profiles.count
        if i == profiles.count { profiles.append(PersonalityDevelopment(mind.person)) }
        if let event = profiles[i].learn(reason, mind: mind, partner: partner, at: settled, growing: growing) {
            if history.count == Self.limit { history.removeFirst() }
            history.append(event)
        }
    }
}

extension SocialLedger {
    func adapted(_ mind: ResidentMind) -> MindTraits {
        guard adaptive, let profile = learning.profiles.first(where: { $0.actor == mind.person })
        else { return mind.traits }
        return profile.adapted(mind.traits)
    }

    /// Called only after actual half-hour settlements. The calendar may
    /// skip years overnight, but those years contribute no extra evidence.
    mutating func learnOutcomes(in state: VillageState, at tick: Int) {
        guard adaptive, learning.begin(tick, roster: state.lineage) else { return }
        let date = VillageDate(ticks: tick)
        let paid = state.homes.transfers.last { $0.tick == tick && $0.kind == .gift && $0.coins > 0 }
        for mind in state.minds.residents {
            guard let person = state.lineage.person(mind.person) else { continue }
            let stage = person.stage(on: state.lineage.day)
            guard stage != .infant else { continue }
            if date.hour == 6, date.minute == 30, let home = state.homes.account(for: mind.person),
               home.spare >= home.members.count, home.coins >= home.members.count {
                learning.record(.plenty, for: mind, with: nil, growing: !stage.grown)
            }
            for mark in mind.memories.reversed() {
                guard mark.tick == tick else { break }
                let reason: LearningReason
                switch mark.kind {
                case .gave:
                    if let paid, paid.from == mind.person, paid.to == mark.other { continue }
                    learning.record(.support, for: mind, with: mark.other, growing: !stage.grown)
                    reason = .give
                case .received:
                    if let paid, paid.to == mind.person, paid.from == mark.other { continue }
                    reason = .receive
                case .rivalry, .setback: reason = .disappointment
                case .lesson: reason = .mentor
                case .loss: reason = .loss
                case .shortage: reason = .shortage
                case .fulfilled where mark.purpose == .learn: reason = .mentor
                case .fulfilled where mark.purpose == .support: reason = .support
                default: continue
                }
                learning.record(reason, for: mind, with: mark.other, growing: !stage.grown)
            }
        }
        // A withdrawal and a reconciliation can arrive between settlements.
        // Collect those on the next tick, including decisions made exactly
        // at the preceding boundary. A booking or a refusal earns no credit.
        for event in events.reversed() {
            guard event.tick >= tick - Self.half else { break }
            let eligible = event.blocker == .withdrawal ? event.tick < tick : event.tick == tick
            guard eligible, event.status == .kept || event.status == .broken else { continue }
            let first = event.status == .kept ? event.helper ?? event.actor : event.actor
            learnTogether(event.status == .kept ? .cooperation : .disappointment,
                          first, event.partner, in: state)
        }
        for turn in turns.reversed() {
            guard turn.tick >= tick - Self.half else { break }
            if turn.tick < tick, turn.stance == .forgive {
                learnTogether(.repair, turn.actor, turn.partner, in: state)
            }
        }
    }

    private mutating func learnTogether(_ reason: LearningReason, _ first: Int,
                                        _ second: Int, in state: VillageState) {
        // Only adults can make or revise commitments.
        for (id, other) in [(first, second), (second, first)] {
            if let mind = state.minds.mind(id) {
                learning.record(reason, for: mind, with: other, growing: false)
            }
        }
    }
}
