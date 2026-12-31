/// The proposer takes the lead through the gate. Shift an entire walk
/// earlier without stretching any step. Even the longest route has room
/// for the turn and greeting before the visitor settles.
struct CommitmentGreeting {
    let arrival: Int
    let facing: Int
    let wave: Int

    init(travel: Int) {
        arrival = max(512, travel + 2)
        facing = arrival + 30
        wave = max(590, facing + 3)
    }
}
