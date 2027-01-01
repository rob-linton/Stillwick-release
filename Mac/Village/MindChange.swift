enum MindChangeKind: String, Codable {
    case trust, need, worry, grief, confidence, intention, progress
}

/// A measured difference at settlement. Keep the same birth IDs in both
/// processes and resolve display names only if still in the living register.
struct MindChange: Equatable, Codable {
    let tick, person: Int
    let other: Int?
    let kind: MindChangeKind
    let before, after: Int

    func text(in lineage: Lineage) -> String? {
        guard let name = lineage.person(person)?.name else { return nil }
        let neighbour = other.flatMap { lineage.person($0)?.name }
        let delta = before < after ? "rose from \(before) to \(after)" : "fell from \(before) to \(after)"
        switch kind {
        case .trust:
            guard let neighbour else { return nil }
            return "\(name)’s trust in \(neighbour) \(delta)."
        case .need:
            guard let neighbour else { return nil }
            return "\(name)’s estimate of \(neighbour)’s need for help \(delta)."
        case .worry: return "\(name)’s worry about household supplies \(delta)."
        case .grief: return "\(name)’s grief \(delta)."
        case .confidence:
            guard let neighbour else { return nil }
            return "\(name)’s confidence in reading \(neighbour) \(delta)."
        case .intention:
            guard MindAim.allCases.indices.contains(after) else { return nil }
            let aim = MindAim.allCases[after].title.lowercased()
            return "After reflecting, \(name) now plans to \(aim)."
        case .progress:
            return "\(name)’s progress toward a personal goal rose from \(before)% to \(after)%."
        }
    }

    private enum CodingKeys: String, CodingKey {
        case tick = "t", person = "p", other = "o", kind = "k", before = "b", after = "a"
    }
}
