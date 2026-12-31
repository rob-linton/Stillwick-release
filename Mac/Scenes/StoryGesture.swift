/// Story appointments reuse the family gate and hour. The street clock
/// picks a finite span directly, even on resuming mid-embrace or mid-sip.
extension FamilyMarch {
    func storyCue(_ kind: StoryKind, _ track: FamilyTrack, at tick: Int) -> FamilyCue {
        let index = track.index, lead = index.isMultiple(of: 2)
        let actor = index == 0
        let offset = tick - scene.start
        var from = 0, found: FamilyCue?
        func until(_ end: Int, _ action: String, _ back: Bool) {
            guard found == nil, end > from else { return }
            if offset < end {
                // A full bow needs more room than two people have when
                // they arrive hand in hand or stand close for a hug.
                let nod = action == "bow" && [.comfort, .walk, .escort].contains(kind)
                found = FamilyCue(start: from + scene.start, end: end + scene.start,
                                  clip: track.page.clip(action), returning: back, nod: nod)
            }
            from = end
        }
        func play(_ action: String, _ start: Int, _ length: Int) {
            until(start, "stand", lead)
            until(start+length, action, lead)
        }

        if scene.commitment && actor {
            let greeting = CommitmentGreeting(travel: travel)
            until(greeting.arrival-travel, "outside", false)
            until(greeting.arrival, "walk", false)
            until(greeting.facing, "turn", false)
            until(greeting.wave, "stand", true)
            // The parcel is attached to this palm. A bow keeps a meal
            // below shoulder height while its carrier greets the visitor.
            until(676, kind == .share ? "bow" : "wave", true)
        } else {
            let arrival = scene.commitment ? 663 : 620
            until(arrival-travel, "outside", false)
            until(arrival, kind == .escort ? "linked" : "walk", false)
            if kind == .escort { until(644, "unlink", false) }
            until(676, lead ? "turn" : "stand", false)
        }
        if scene.cooperation != nil && index < 2 {
            cooperate(kind, lead: actor, until: until, play: play)
        } else if index >= 2 {
            play("wave", 697 + 25*(index-2), 76)
            play("bow", 804 + index*24, 80)
            play("wave", 1082 - index*23, 76)
        } else {
            switch kind {
            case .tea, .picnic, .feast, .fireside:
                // One settles first. One nods as the other sips. Hold both
                // bowls over the table until each stands up again.
                until(actor ? 685 : 711, "stand", lead)
                until(actor ? 775 : 801, "sit", lead)
                until(actor ? 881 : 930, actor ? "listen" : "sip", lead)
                until(actor ? 1013 : 1024, actor ? "sip" : "listen", lead)
                until(actor ? 1103 : 1114, "rise", lead)
            case .comfort:
                play("bow", actor ? 692 : 748, 54)
                play(actor ? "hug" : "lean", actor ? 816 : 828, actor ? 180 : 154)
                play("bow", actor ? 1052 : 1012, 54)
            case .share, .repay, .flowers:
                play(actor ? "bow" : "wave", actor ? 759 : 699, 72)
                play("give", 850, 100)
                play(actor ? "wave" : "bow", actor ? 1032 : 970, 76)
            case .walk, .escort:
                play(actor ? "bow" : "wave", actor ? 756 : 689, actor ? 54 : 82)
                play(actor ? "wave" : "bow", actor ? 896 : 992, actor ? 88 : 54)
            case .traveller:
                play(actor ? "wave" : "bow", actor ? 712 : 791, 86)
                play("bow", actor ? 921 : 981, 86)
            case .wave, .lanterns:
                play("wave", actor ? 684 : 735, 84)
                play("bow", actor ? 889 : 854, 74)
                play("wave", actor ? 1027 : 983, 86)
            case .rivalry:
                // The visitor bows. The other reluctantly acknowledges
                // them and turns away well before the visitor leaves.
                play("bow", actor ? 706 : 882, actor ? 84 : 54)
                if !actor { until(977, "turn", false) }
            }
        }
        let turned = !actor && kind == .rivalry
        let exit = scene.cooperation == .rearranged && kind == .wave ? 972 : 1160
        until(exit-40, "stand", lead || turned)
        until(exit, lead || turned ? "stand" : "turn", lead || turned)
        until(exit+travel, "walk", true)
        until(NeighbourShift.duration, "outside", true)
        return found!
    }
}
