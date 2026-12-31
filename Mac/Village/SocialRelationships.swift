extension SocialLedger {
    // The existing life rules also apply to private interest. Only Lineage
    // can make a proposal, with its own two-sided consent and cooldown.
    static func eligible(_ a: Int, _ b: Int, in line: Lineage) -> Bool {
        guard let first = line.person(a), let second = line.person(b) else { return false }
        return line.eligible(first, second)
    }

    private mutating func revise(_ actor: Int, _ partner: Int, tick: Int, line: Lineage,
                                 change: (inout SocialTie) -> Void) {
        guard let a = line.person(actor), let b = line.person(partner) else { return }
        var tie: SocialTie
        if let index = relationships.firstIndex(where: { $0.actor == actor && $0.partner == partner }) {
            tie = relationships.remove(at: index)
        } else {
            tie = SocialTie(actor: actor, partner: partner, tick: tick)
            tie.compatibility = max(0, 100 - 8 * abs(a.sociability - b.sociability))
        }
        tie.tick = tick
        change(&tie)
        if !Self.eligible(actor, partner, in: line) { tie.attraction = 0 }
        if relationships.count == 144 { relationships.removeFirst() }
        relationships.append(tie)
    }

    mutating func contact(_ row: CognitionRecord, other: Int, line: Lineage) {
        revise(row.actor, other, tick: row.tick, line: line) { tie in
            tie.familiarity = min(100, tie.familiarity + 2)
            if row.evidence?.kind == .rivalry {
                tie.resentment = min(100, tie.resentment + 8)
                tie.trust = max(0, tie.trust - 5)
            }
            // A refusal never costs trust or creates an obligation.
            switch row.stance {
            case .welcome, .returnHelp:
                tie.respect = min(100, tie.respect + 3)
                tie.affection = min(100, tie.affection + 2)
            case .decline, .distance:
                tie.attraction = 0
            default: break
            }
        }
    }

    mutating func outcome(_ item: SocialCommitment, kept: Bool, tick: Int, line: Lineage) {
        if kept, let helper = item.helper {
            revise(item.actor, helper, tick: tick, line: line) { tie in
                tie.gratitude = min(100, tie.gratitude + (item.fee == 0 ? 9 : 4))
                tie.reliability = min(100, tie.reliability + 4)
            }
            revise(item.partner, item.actor, tick: tick, line: line) { tie in
                tie.reliability = min(100, tie.reliability + 3)
            }
            if item.fee > 0 {
                revise(helper, item.actor, tick: tick, line: line) { tie in
                    tie.trust = min(100, tie.trust + 3)
                }
            }
        }
        let pair = kept ? item.performers : item.cast
        for actor in pair {
            let other = actor == pair[0] ? item.partner : pair[0]
            revise(actor, other, tick: tick, line: line) { tie in
                guard kept else {
                    // Repeated timetable conflicts are weaker evidence than
                    // missing an actual appointment. No blame for the former.
                    tie.reliability = max(0, tie.reliability - (item.status == .scheduled ? 6 : 2))
                    if item.status == .scheduled {
                        tie.resentment = min(100, tie.resentment + 3)
                        tie.trust = max(0, tie.trust - 3)
                    }
                    return
                }
                let helped = item.kind == .share && actor == item.partner
                if helped { tie.gratitude = min(100, tie.gratitude + 12) }
                tie.familiarity = min(100, tie.familiarity + 8)
                tie.reliability = min(100, tie.reliability + 6)
                tie.affection = min(100, tie.affection + (helped ? 6 : 3))
                tie.respect = min(100, tie.respect + (helped ? 6 : 2))
                tie.trust = min(100, tie.trust + 4)
                tie.resentment = max(0, tie.resentment - 5)
                tie.loyalty = min(100, tie.loyalty + (helped ? 8 : 4))
                if tie.familiarity >= 20 && tie.affection > 55 {
                    tie.attraction = min(100, tie.attraction + tie.compatibility / 10)
                }
            }
        }
    }
}

extension SocialLedger {
    mutating func withdraw(_ actor: Int, from other: Int, at tick: Int, line: Lineage) {
        revise(other, actor, tick: tick, line: line) { feeling in
            feeling.reliability = max(0, feeling.reliability - 4)
            feeling.trust = max(0, feeling.trust - 2)
            feeling.resentment = min(100, feeling.resentment + 3)
        }
    }

    mutating func reconcile(_ actor: Int, with other: Int, at tick: Int, line: Lineage) {
        // Forgiveness is the listener's decision. Reliability must still be
        // earned by completing a later visit.
        revise(actor, other, tick: tick, line: line) { feeling in
            feeling.resentment = max(0, feeling.resentment - 3)
            feeling.trust = min(100, feeling.trust + 1)
        }
        revise(other, actor, tick: tick, line: line) { feeling in
            feeling.respect = min(100, feeling.respect + 2)
        }
    }

    /// Only a witnessed, finished job earns confidence. A legitimate veto,
    /// a short purse and a change of occupation carry no personal blame.
    mutating func cooperation(_ actor: Int, with other: Int, at tick: Int, line: Lineage) {
        guard actor != other else { return }
        revise(actor, other, tick: tick, line: line) { opinion in
            opinion.reliability = min(100, opinion.reliability + 3)
            opinion.trust = min(100, opinion.trust + 2)
        }
    }
}
