/// Those booked at a site examine one drawing. Only its first reader
/// arrives with the roll. The second arrives empty-handed and leaves with
/// it. A third resident pauses a step back to see over their shoulders.
extension FamilyMarch {
    func gatheringCue(_ track: FamilyTrack, at tick: Int) -> FamilyCue {
        let i = track.index
        let leader = i == 0
        let hesitant = scene.gathering?.dissenters.contains(track.person.id) == true
        let arrival = leader ? max(530, travel + 2) : (i == 1 ? 628 : 664)
        let departure = leader ? 1198 : (i == 1 ? 1165 : 1120)
        var start = scene.start
        var cue: FamilyCue?
        func until(_ offset: Int, _ clip: String, _ back: Bool, nod: Bool = false) {
            let end = scene.start + offset
            if start <= tick && tick < end {
                cue = FamilyCue(start: start, end: end, clip: clip, returning: back,
                                nod: nod, sharePlan: clip == "give")
            }
            start = end
        }
        func play(_ from: Int, _ through: Int, _ action: String, nod: Bool = false) {
            until(from, "stand", leader)
            until(through, action, leader, nod: nod)
        }
        // Standalone family pages include the shopkeeper's explanation.
        // On their outing page traders raise a hand to take the floor.
        let speak = track.page.name.hasPrefix("Family-story-") ? "wave" : "teach"
        until(arrival - travel, "outside", false)
        until(arrival, "walk", false)
        if leader { until(arrival + 34, "turn", false) }
        switch i {
        case 0:
            play(660, 728, "bow", nod: hesitant)
            play(750, 955, "give")
            play(984, hesitant ? 1122 : 1082, speak)
            if !hesitant { play(1105, 1155, "bow", nod: true) }
        case 1:
            play(652, hesitant ? 770 : 738, speak)
            if !hesitant { play(765, 834, "bow") }
            play(854, 1044, "give")
            play(1058, 1116, "bow", nod: !hesitant)
        default:
            if !hesitant { play(701, 748, "bow", nod: true) }
            play(799, 871, "bow")
            play(884, hesitant ? 1036 : 981, speak)
            if !hesitant { play(1018, 1067, "bow", nod: true) }
        }
        until(departure - 36, "stand", leader)
        until(departure, leader ? "stand" : "turn", leader)
        until(departure + travel, "walk", true)
        until(NeighbourShift.duration, "outside", true)
        return cue!
    }
}
