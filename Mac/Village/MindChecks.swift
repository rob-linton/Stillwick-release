extension VillageMinds {
    /// Beliefs and plans can refer only to living neighbours. A retained
    /// memory or a dated change can still name a deceased birth ID.
    func valid(lineage line: Lineage, tick: Int, seed: UInt64) -> Bool {
        let score = 0...100
        func validMark(_ mark: Int) -> Bool {
            mark > 0 && mark <= tick && mark.isMultiple(of: NeighbourShift.midpoint)
        }
        func known(_ id: Int) -> Bool { id >= 0 && id < line.nextID }
        guard changes.count <= 8, residents.count == line.people.count else { return false }
        var previous = 0
        for change in changes {
            guard validMark(change.tick), change.tick > previous, known(change.person),
                  change.before != change.after, score.contains(change.before), score.contains(change.after)
            else { return false }
            previous = change.tick
            switch change.kind {
            case .trust, .need, .confidence:
                guard let other = change.other, other != change.person, known(other) else { return false }
            case .intention:
                guard change.other == nil, MindAim.allCases.indices.contains(change.before),
                      MindAim.allCases.indices.contains(change.after) else { return false }
            case .grief, .worry, .progress:
                guard change.other == nil else { return false }
            }
        }
        for (mind, resident) in zip(residents, line.people) {
            let e = mind.emotions, v = mind.values, aim = mind.intention
            guard mind.person == resident.id, mind.practice.valid, mind.traits == MindTraits(resident, seed: seed),
                  [e.joy, e.loneliness, e.worry, e.grief, e.frustration, e.satisfaction,
                   v.family, v.security, v.friendship, v.mastery, v.community].allSatisfy(score.contains),
                  aim.since >= max(0, resident.birth), aim.since <= line.day, score.contains(aim.progress),
                  aim.progress.isMultiple(of: 25), aim.stalled >= 0, aim.stalled <= mind.reflections,
                  mind.reflections >= 0, mind.reflections <= VillageDate(ticks: tick).day,
                  mind.memories.count <= ResidentMind.memoryLimit, mind.beliefs.count <= ResidentMind.beliefLimit
            else { return false }
            if let target = aim.target, target == mind.person || line.person(target) == nil { return false }
            previous = 0
            for memory in mind.memories {
                guard validMark(memory.tick), memory.tick >= previous,
                      memory.day >= max(0, resident.birth), memory.day <= line.day,
                      (1...100).contains(memory.strength), (1...100).contains(memory.confidence),
                      (1...999).contains(memory.count), (memory.kind == .place) == (memory.site != nil)
                else { return false }
                if (memory.kind == .place || memory.kind == .fulfilled) != (memory.purpose != nil) { return false }
                if let site = memory.site, !PlaceKind.allCases.indices.contains(site) { return false }
                if let other = memory.other, !known(other) || other == mind.person { return false }
                if memory.kind == .shortage && memory.other != nil { return false }
                if memory.kind != .place && memory.kind != .shortage && memory.other == nil { return false }
                previous = memory.tick
            }
            var seen = Set<Int>()
            for estimate in mind.beliefs {
                guard seen.insert(estimate.other).inserted, estimate.other != mind.person,
                      line.person(estimate.other) != nil, score.contains(estimate.trust), score.contains(estimate.need),
                      (1...100).contains(estimate.confidence), (-100...100).contains(estimate.error),
                      (1...999).contains(estimate.count), estimate.day >= max(0, resident.birth), estimate.day <= line.day
                else { return false }
            }
        }
        return true
    }
}
