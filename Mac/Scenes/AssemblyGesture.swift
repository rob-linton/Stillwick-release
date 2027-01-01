extension FamilyMarch {
    /// Separate the approach, turn, response and return. The officer
    /// facing the first arrival takes the floor after the first speaker.
    func assemblyCue(_ track: FamilyTrack, meeting: AssemblyCall, at tick: Int) -> FamilyCue {
        let i = track.index, faceBack = i.isMultiple(of: 2)
        let arrival = [601, 634, 575, 657][i], departure = 1800 - arrival
        let against = meeting.dissenters.contains(track.person.id)
        // The trade lesson may show a work tool. Use the resident's
        // empty hand so a speaker never demonstrates a remedy at the vote.
        var start = scene.start
        var result: FamilyCue?
        func until(_ offset: Int, _ clip: String, _ back: Bool, nod: Bool = false) {
            let end = scene.start + offset
            if start <= tick && tick < end {
                result = FamilyCue(start: start, end: end, clip: clip, returning: back,
                                   nod: nod, sharePlan: clip == "give")
            }
            start = end
        }
        func gesture(_ from: Int, _ to: Int, _ clip: String, nod: Bool = false) {
            until(from, "stand", faceBack)
            until(to, clip, faceBack, nod: nod)
        }

        until(arrival - travel, "outside", false)
        until(arrival, "walk", false)
        if faceBack { until(arrival + 30, "turn", false) }
        switch (meeting.fieldwork, meeting.encounter, meeting.occasion) {
        case (let detail?, _, _):
            detail.gestures(i, play: gesture)
        case (_, let detail?, _):
            detail.gestures(i, against: against, play: gesture)
        case (_, _, .council):
            // A cautionary hand or a small nod in answer to each speaker.
            let turn = [688, 805, 978, 905][i]
            if i > 0 { gesture(691 + 10*i, 742 + 10*i, "bow", nod: true) }
            if i == 2 { gesture(808, 888, "bow") }
            gesture(turn, turn + (against ? 117 : 89), "wave")
            if i < 2 { gesture(945 + 41*i, 1028 + 41*i, against ? "wave" : "bow", nod: !against) }
            if i == 0 { gesture(1060, 1133, "bow") }
        case (_, _, .notice):
            if i == 0 {
                gesture(676, 760, "bow", nod: true)
                gesture(797, 939, "give")
                gesture(984, 1088, "wave")
            } else {
                gesture(719, 811, "bow", nod: true)
                gesture(923, 1027, "bow")
                gesture(1047, 1118, "bow", nod: true)
            }
        case (_, _, .petition), (_, _, .handover):
            let formal = meeting.occasion == .handover
            if i == 0 {
                gesture(670, 772, formal ? "bow" : "wave")
                gesture(802, 961, "give")
                gesture(1012, 1100, "bow", nod: !formal && !against)
            } else {
                gesture(714, 808, "bow", nod: !formal)
                gesture(841, 987, "give")
                gesture(1038, 1129, formal || against ? "bow" : "wave")
            }
        }
        until(departure - 32, "stand", faceBack)
        until(departure, faceBack ? "stand" : "turn", faceBack)
        until(departure + travel, "walk", true)
        until(NeighbourShift.duration, "outside", true)
        return result!
    }
}
