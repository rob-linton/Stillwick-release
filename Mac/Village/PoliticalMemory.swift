/// A disposition is individual. Family and occupation confer neither a
/// party nor a vote. The ordering of these nine axes is part of save 16.
enum PoliticalValue: Int, CaseIterable, Codable {
    case fairness, prosperity, security, community, tradition
    case innovation, independence, responsibility, stewardship
    var title: String {
        ["Fairness", "Prosperity", "Security", "Community", "Tradition",
         "Innovation", "Independence", "Responsibility", "Stewardship"][rawValue]
    }
}

struct CivicProfile: Codable, Equatable {
    let resident: PlacePerson
    var values: [Int]
    func score(_ value: PoliticalValue) -> Int {
        values.indices.contains(value.rawValue) ? values[value.rawValue] : 50
    }

    init(_ person: Villager, seed: UInt64) {
        let t = MindTraits(person, seed: seed)
        resident = PlacePerson(person)
        values = [(t.generosity + t.loyalty) / 2, t.ambition, t.caution,
                  t.sociability, t.loyalty, t.curiosity, 100 - t.sociability,
                  (t.loyalty + t.caution) / 2, (t.curiosity + t.generosity) / 2]
            .map { min(88, max(12, $0)) }
    }
}

enum BeliefSource: String, Codable { case personal, social, institutional }

struct BeliefChange: Equatable, Codable {
    let tick: Int
    let resident: PlacePerson
    let teacher: PlacePerson?
    let policy: CouncilPolicy?
    let source: BeliefSource
    let value: PoliticalValue
    let before, after: Int
    let reason: String
    var text: String {
        let direction = after > before ? "more" : "less"
        return "\(resident.name) values \(value.title.lowercased()) \(direction) \(reason)."
    }
}

/// Compact institutional history outlives a representative, a term and the
/// eight detailed reviews. No household identities or private drafts here.
struct PublicLesson: Equatable, Codable {
    let tick: Int
    let policy: CouncilPolicy
    let sponsor: PlacePerson
    let success: Bool
    let outcome: String
    let error: Int?
}

struct PoliticalMemory: Codable, Equatable {
    var profiles = [CivicProfile]()
    var changes = [BeliefChange]()
    var forecasts = [ForecastReview]()
    var archive = [PublicLesson]()

    func profile(_ id: Int) -> CivicProfile? { profiles.first { $0.resident.id == id } }

    mutating func shift(_ id: Int, at tick: Int, value: PoliticalValue, by change: Int,
                        reason: String, policy: CouncilPolicy? = nil, teacher: PlacePerson? = nil,
                        source: BeliefSource = .personal) {
        guard let i = profiles.firstIndex(where: { $0.resident.id == id }) else { return }
        let before = profiles[i].score(value), after = min(100, max(0, before + change))
        guard after != before else { return }
        profiles[i].values[value.rawValue] = after
        if changes.count == 40 { changes.removeFirst() }
        changes.append(BeliefChange(tick: tick, resident: profiles[i].resident, teacher: teacher,
                                    policy: policy, source: source, value: value,
                                    before: before, after: after, reason: reason))
    }

    func valid(in state: VillageState) -> Bool {
        func known(_ p: PlacePerson) -> Bool {
            (0..<state.lineage.nextID).contains(p.id) && (0..<256).contains(p.look) &&
                state.lineage.person(p.id).map { $0.appearance == p.look } != false
        }
        guard forecasts.count <= (state.council.mode.usesResearch ? 16 : 8), forecasts.isEmpty || state.council.mode.usesHistory,
              zip(forecasts, forecasts.dropFirst()).allSatisfy({ $0.tick < $1.tick }),
              forecasts.allSatisfy({ $0.valid(through: state.elapsed) }) else { return false }
        return state.council.mode.usesBeliefs && profiles.count == state.lineage.people.count &&
            Set(profiles.map { $0.resident.id }).count == profiles.count && profiles.allSatisfy {
                known($0.resident) && state.lineage.person($0.resident.id) != nil &&
                $0.values.count == PoliticalValue.allCases.count && $0.values.allSatisfy((0...100).contains)
            } && changes.count <= 40 && zip(changes, changes.dropFirst()).allSatisfy { $0.tick < $1.tick } &&
            changes.allSatisfy {
                known($0.resident) && ($0.teacher == nil) == ($0.source != .social) &&
                $0.teacher.map(known) != false && $0.teacher != $0.resident &&
                $0.tick > 0 && $0.tick <= state.elapsed && (0...100).contains($0.before) &&
                (0...100).contains($0.after) && (1...6).contains(abs($0.before - $0.after)) &&
                !$0.reason.isEmpty && $0.reason.utf8.count <= 240
            } && archive.count <= 32 && zip(archive, archive.dropFirst()).allSatisfy { $0.tick < $1.tick } &&
            archive.allSatisfy {
                known($0.sponsor) && $0.tick > 0 && $0.tick <= state.elapsed &&
                $0.outcome.utf8.count <= 512 && (0...1152).contains($0.error ?? 0)
            }
    }
}
