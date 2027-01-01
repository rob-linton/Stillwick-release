/// Just a view of the current appointment. Renderers never choose or
/// advance a relationship, even when two hosts draw the same interval.
enum FamilyOccasion: String, Codable, CaseIterable {
    case work, visit, lesson, courtship, wedding, birth, adoption, funeral
    case inheritance, retirement, succession, stroll, help, arrival
}

struct FamilyAppearance: Equatable {
    let panel: StreetPanel
    let start, end: Int
    let occasion: FamilyOccasion
    let people: [Villager]
    var story: StoryKind? = nil
    var place: PlaceCall? = nil
    var post: PostAction? = nil
    var ambition: AmbitionKind? = nil
    var commitment = false
    var cooperation: Cooperation?
    var gathering: CollectiveCall?
    var assembly: AssemblyCall?
    var cartAtMeeting = false

    enum Cooperation { case rearranged, delivery }
}

extension VillageState {
    var lineage: Lineage { life.lineage }

    func onDuty(_ trade: LifeTrade, at tick: Int? = nil) -> Villager? {
        if trade == .smith || trade == .apprentice {
            let instant = tick ?? elapsed
            guard instant >= elapsed - phase + (job.overnight ?? 0),
                  (6...21).contains(VillageDate(ticks: instant).hour) else { return nil }
        }
        guard let owner = lineage.holder(trade), life.appointment?.cast.contains(owner.id) != true else { return nil }
        return owner
    }

    var familyScene: [FamilyAppearance] {
        guard let call = life.appointment else { return [] }
        let start = elapsed / NeighbourShift.duration * NeighbourShift.duration
        let meeting = social.appointment(at: start + NeighbourShift.midpoint).flatMap {
            $0.performers == call.cast && $0.activity == stories.current?.kind ? $0 : nil
        }
        var cooperation: FamilyAppearance.Cooperation?
        if let meeting {
            if meeting.helper != nil {
                cooperation = .delivery
            } else if meeting.terms != nil {
                cooperation = .rearranged
            }
        }
        return [FamilyAppearance(panel: call.street.panel, start: start, end: start + NeighbourShift.duration,
                                 occasion: call.occasion, people: call.cast.compactMap(lineage.person),
                                 story: stories.current?.kind, place: places.call, post: post.call?.action,
                                 ambition: post.call?.goal.flatMap { target in post.goals.first { $0.id == target }?.kind },
                                 commitment: meeting != nil, cooperation: cooperation, gathering: collective.call,
                                 assembly: council.assembly,
                                 cartAtMeeting: council.assembly != nil && neighbourhood.cartRun?.street == call.street)]
    }
}
