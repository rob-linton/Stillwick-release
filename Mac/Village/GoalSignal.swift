extension GoalChoice {
    private static let base = 14_000_000_000
    var signal: Int { Self.base + revision * 4 + label }

    static func read(_ signal: Int) -> Self? {
        guard (base...18_444_444_447).contains(signal) else { return nil }
        let value = signal - base
        let revision = value / 4
        guard revision % 48 == 1 else { return nil }
        return Self(revision: revision, label: value % 4)
    }
}
