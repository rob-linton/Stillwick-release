/// The last model ballot with an actual policy comparison supplies the
/// reference date. Predictions assume the rule starts immediately. The
/// observed path includes any wait before adoption and later choices.
struct CouncilProjection: Equatable, Codable {
    let tick: Int
    let current, proposed: PolicyEvidence.Row
    var alternatives: [PolicyEvidence.Row]?
    var samples = 0, closed = 0, finished = 0

    init?(tick: Int, evidence: PolicyEvidence, policy: CouncilPolicy, condition: CouncilCondition? = nil) {
        guard evidence.valid, let first = evidence.rows.first, first.policy == nil, first.condition == nil,
              let choice = evidence.rows.first(where: { $0.policy == policy && $0.condition == condition }) else { return nil }
        self.tick = tick
        current = first
        proposed = choice
        // current is stored separately. Preserve independent alternatives on approval.
        if choice.horizons?.count == 4 { alternatives = evidence.rows.dropFirst().filter { $0 != choice } }
    }

    var summary: String {
        let estimates = "Projected over 144 half-hours · \(current.closed) closed site half-hours and \(current.finished) jobs under ordinary rules, \(proposed.closed) and \(proposed.finished) with the proposal."
        return estimates + " Observed from the vote, including any wait · \(closed) and \(finished) in \(samples) half-hours."
    }

    /// Read the settled boundary, one slot later. The first resulting
    /// observation is the first complete boundary after the original vote.
    mutating func observe(_ boundary: Int, in state: VillageState) {
        let half = NeighbourShift.midpoint
        guard samples < 144, boundary / half == tick / half + samples + 2 else { return }
        samples += 1
        closed += state.places.sites.filter { $0.built && $0.wear == 3 }.count
        finished += state.collective.projects.filter { $0.status == .completed && $0.updated == boundary - half }.count
    }

    func valid(rule: CouncilPolicy?, condition: CouncilCondition? = nil, through at: Int) -> Bool {
        tick > 0 && tick <= at && current.valid && current.policy == nil &&
            (alternatives != nil) == (proposed.horizons?.count == 4) &&
            PolicyEvidence(rows: [current, proposed] + (alternatives ?? [])).valid &&
            proposed.valid && proposed.policy != nil && proposed.policy == rule && proposed.condition == condition && current.condition == nil &&
            (0...144).contains(samples) && samples <= (at - tick) / NeighbourShift.midpoint &&
            (0...8 * samples).contains(closed) && (0...samples).contains(finished)
    }
}
