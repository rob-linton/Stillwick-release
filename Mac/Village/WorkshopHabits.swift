/// Choose once per new round. Keep all active stroke and foot contacts
/// intact. Each person remembers their own side of the handover.
struct WorkshopHabits {
    let expectingDelivery, detour: Bool

    init(_ memories: Recollections, date: VillageDate, seed: UInt64) {
        let smith = Person.smith.character, apprentice = Person.apprentice.character
        var draw = VillageRandom(seed: seed &+ UInt64(date.day))
        let received = memories.known(to: .smith).contains {
            $0.other == .apprentice && $0.kind == .received && $0.day == date.day
        }
        expectingDelivery = received && draw.choose(10) < smith.routine
        let finished = memories.known(to: .apprentice).contains {
            $0.other == .smith && $0.kind == .helped && $0.day == date.day
        }
        detour = finished && expectingDelivery && (7..<18).contains(date.hour)
            && apprentice.place == .bridge && draw.choose(20) < apprentice.curiosity
    }
}
