/// Both presenters use the count seen when the neighbour spoke. Reading
/// the project's current support here would revise an earlier decision.
extension CollectiveEvent {
    var headline: String {
        guard let tally else { return summary }
        return summary + " · " + tally
    }
}
